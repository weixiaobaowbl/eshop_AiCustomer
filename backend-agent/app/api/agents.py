"""
Agent 多轮对话、SSE 流式输出、配置管理与单 Agent 测试 API（端口 8001）
"""
import json
import logging
import time
from typing import Any, Dict, List, Optional
from fastapi import APIRouter, Depends, Header, HTTPException
from fastapi.responses import StreamingResponse
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session

from app.agents.router import router_agent
from app.config import settings
from app.core import memory_manager, monitor
from app.core.aem_telemetry import _build_chat_spans, aem_reporter
from app.core.agent_config import DEFAULT_AGENT_CONFIGS, agent_config_store
from app.core.rag_engine import rag_engine
from app.core.tool_registry import tool_registry
from app.database import get_db
from app.utils.auth import get_current_admin_user, get_current_user
from app.utils.response import success_response

logger = logging.getLogger(__name__)
router = APIRouter()


class AgentChatRequest(BaseModel):
    message: str = Field(..., min_length=1, max_length=2000)
    conversation_id: Optional[int] = None
    agent_type: Optional[str] = Field(None, pattern="^(presales|aftersales|techsupport)$")


class IntentRequest(BaseModel):
    message: str = Field(..., min_length=1, max_length=2000)
    previous_agent: Optional[str] = None


class AgentConfigUpdateRequest(BaseModel):
    name: Optional[str] = Field(None, min_length=1, max_length=60)
    description: Optional[str] = Field(None, max_length=300)
    system_prompt: Optional[str] = Field(None, min_length=1, max_length=2000)
    knowledge_base_id: Optional[str] = None
    tools: Optional[List[str]] = None
    temperature: Optional[float] = Field(None, ge=0.0, le=1.5)
    max_tokens: Optional[int] = Field(None, ge=128, le=4096)
    top_k: Optional[int] = Field(None, ge=1, le=20)
    threshold: Optional[float] = Field(None, ge=0.0, le=1.0)
    enabled: Optional[bool] = None


class AgentTestRequest(BaseModel):
    message: str = Field(..., min_length=1, max_length=2000)


class AEMInvokeRequest(BaseModel):
    user_input: str = Field(..., min_length=1, max_length=2000)
    history: Optional[List[Dict[str, Any]]] = None
    agent_type: Optional[str] = Field(None, pattern="^(presales|aftersales|techsupport)$")


def _format_sse(event: str, data: object) -> str:
    payload = json.dumps(data, ensure_ascii=False)
    return f"event: {event}\ndata: {payload}\n\n"


def _resolve_conversation(db: Session, payload: AgentChatRequest, user_id: int):
    if payload.conversation_id is not None:
        conversation = memory_manager.get_user_conversation(db, payload.conversation_id, user_id)
        if not conversation:
            raise HTTPException(status_code=404, detail="会话不存在")
        return conversation
    return memory_manager.create_conversation(
        db, user_id=user_id, agent_type=payload.agent_type or "presales"
    )


@router.post("/chat", summary="智能客服多轮对话（非流式）")
async def agent_chat(
    payload: AgentChatRequest,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    started = time.perf_counter()
    user_id = current_user["user_id"]
    username = current_user["username"]
    token = current_user["token"]

    conversation = _resolve_conversation(db, payload, user_id)
    history = memory_manager.load_history_for_llm(db, conversation.id)
    previous_agent = conversation.agent_type if history else None

    try:
        result = await router_agent.route_and_handle(
            message=payload.message,
            history=history,
            token=token,
            preferred_agent=payload.agent_type,
            previous_agent=previous_agent,
        )
    except Exception as exc:
        logger.exception("Agent 对话处理异常")
        elapsed = int((time.perf_counter() - started) * 1000)
        monitor.record_call_log(
            db, log_type="chat", endpoint="/api/agents/chat", latency_ms=elapsed,
            agent_type=payload.agent_type, user_id=user_id, status="error",
            query_preview=payload.message, error_message=str(exc),
        )
        aem_reporter.report_chat(
            message=payload.message,
            reply="",
            agent_type=payload.agent_type or "router",
            mode="error",
            latency_ms=elapsed,
            conversation_id=conversation.id,
            conversation_no=conversation.conversation_no,
            status="ERROR",
            error_message=str(exc),
        )
        raise HTTPException(status_code=500, detail="Agent 处理失败，请稍后重试")

    user_msg, agent_msg = memory_manager.append_turn(
        db=db,
        conversation=conversation,
        user_name=username,
        user_message=payload.message,
        agent_result=result,
    )
    elapsed = int((time.perf_counter() - started) * 1000)
    monitor.record_call_log(
        db,
        log_type="chat",
        endpoint="/api/agents/chat",
        latency_ms=elapsed,
        agent_type=result["agent_type"],
        user_id=user_id,
        mode=result["mode"],
        status="success",
        tool_calls_count=len(result["tool_calls"]),
        sources_count=len(result["sources"]),
        query_preview=payload.message,
    )
    aem_reporter.report_chat(
        message=payload.message,
        reply=result["reply"],
        agent_type=result["agent_type"],
        mode=result["mode"],
        latency_ms=elapsed,
        conversation_id=conversation.id,
        conversation_no=conversation.conversation_no,
        routing=result.get("routing"),
        sources=result.get("sources"),
        tool_calls=result.get("tool_calls"),
    )

    return success_response(data={
        "conversation_id": conversation.id,
        "conversation_no": conversation.conversation_no,
        "topic": conversation.topic,
        "status": conversation.status,
        "user_message_id": user_msg.id,
        "agent_message_id": agent_msg.id,
        "reply": result["reply"],
        "agent_type": result["agent_type"],
        "agent_name": result["agent_name"],
        "routing": result["routing"],
        "sources": result["sources"],
        "tool_calls": result["tool_calls"],
        "mode": result["mode"],
        "latency_ms": elapsed,
    })


@router.post("/chat/stream", summary="智能客服多轮对话（SSE 流式输出）")
async def agent_chat_stream(
    payload: AgentChatRequest,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    started = time.perf_counter()
    user_id = current_user["user_id"]
    username = current_user["username"]
    token = current_user["token"]

    conversation = _resolve_conversation(db, payload, user_id)
    history = memory_manager.load_history_for_llm(db, conversation.id)
    previous_agent = conversation.agent_type if history else None

    async def event_generator():
        final_result = None
        try:
            async for evt in router_agent.route_and_stream(
                message=payload.message,
                history=history,
                token=token,
                preferred_agent=payload.agent_type,
                previous_agent=previous_agent,
            ):
                evt_type = evt["event"]
                if evt_type == "meta":
                    meta = {
                        **evt["data"],
                        "conversation_id": conversation.id,
                        "conversation_no": conversation.conversation_no,
                    }
                    yield _format_sse("meta", meta)
                elif evt_type in ("sources", "tool_calls"):
                    yield _format_sse(evt_type, evt["data"])
                elif evt_type == "delta":
                    yield _format_sse("delta", {"text": evt["data"]})
                elif evt_type == "result":
                    final_result = evt["data"]

            if final_result is not None:
                user_msg, agent_msg = memory_manager.append_turn(
                    db=db,
                    conversation=conversation,
                    user_name=username,
                    user_message=payload.message,
                    agent_result=final_result,
                )
                elapsed = int((time.perf_counter() - started) * 1000)
                monitor.record_call_log(
                    db,
                    log_type="chat",
                    endpoint="/api/agents/chat/stream",
                    latency_ms=elapsed,
                    agent_type=final_result["agent_type"],
                    user_id=user_id,
                    mode=final_result["mode"],
                    status="success",
                    tool_calls_count=len(final_result["tool_calls"]),
                    sources_count=len(final_result["sources"]),
                    query_preview=payload.message,
                )
                aem_reporter.report_chat(
                    message=payload.message,
                    reply=final_result["reply"],
                    agent_type=final_result["agent_type"],
                    mode=final_result["mode"],
                    latency_ms=elapsed,
                    conversation_id=conversation.id,
                    conversation_no=conversation.conversation_no,
                    routing=final_result.get("routing"),
                    sources=final_result.get("sources"),
                    tool_calls=final_result.get("tool_calls"),
                )
                yield _format_sse("done", {
                    "conversation_id": conversation.id,
                    "conversation_no": conversation.conversation_no,
                    "topic": conversation.topic,
                    "status": conversation.status,
                    "user_message_id": user_msg.id,
                    "agent_message_id": agent_msg.id,
                    "agent_type": final_result["agent_type"],
                    "agent_name": final_result["agent_name"],
                    "mode": final_result["mode"],
                    "latency_ms": elapsed,
                })
        except Exception as exc:
            logger.exception("Agent 流式对话处理异常")
            elapsed = int((time.perf_counter() - started) * 1000)
            monitor.record_call_log(
                db, log_type="chat", endpoint="/api/agents/chat/stream", latency_ms=elapsed,
                agent_type=payload.agent_type, user_id=user_id, status="error",
                query_preview=payload.message, error_message=str(exc),
            )
            aem_reporter.report_chat(
                message=payload.message,
                reply="",
                agent_type=payload.agent_type or "router",
                mode="error",
                latency_ms=elapsed,
                conversation_id=conversation.id,
                conversation_no=conversation.conversation_no,
                status="ERROR",
                error_message=str(exc),
            )
            yield _format_sse("error", {"message": "Agent 处理失败，请稍后重试"})

    return StreamingResponse(
        event_generator(),
        media_type="text/event-stream",
        headers={"Cache-Control": "no-cache", "X-Accel-Buffering": "no"},
    )


@router.post("/intent", summary="意图识别测试")
async def detect_intent(
    payload: IntentRequest,
    _admin: dict = Depends(get_current_admin_user),
    db: Session = Depends(get_db),
):
    started = time.perf_counter()
    result = await router_agent.classify_intent(
        message=payload.message,
        previous_agent=payload.previous_agent,
    )
    elapsed = int((time.perf_counter() - started) * 1000)
    monitor.record_call_log(
        db,
        log_type="intent",
        endpoint="/api/agents/intent",
        latency_ms=elapsed,
        agent_type=result["intent"],
        mode=result["mode"],
        query_preview=payload.message,
    )
    return success_response(data={**result, "latency_ms": elapsed})


@router.get("/list", summary="获取 Agent 列表及动态配置")
async def list_agents(_admin: dict = Depends(get_current_admin_user)):
    return success_response(data=router_agent.list_agents())


_ANALYSIS_BUILTIN_TOOLS = {"sql_executor", "trend_analyzer", "correlation_analyzer", "chart_generator"}


@router.put("/{agent_type}", summary="更新指定 Agent 的配置并实时生效")
async def update_agent_config(
    agent_type: str,
    payload: AgentConfigUpdateRequest,
    _admin: dict = Depends(get_current_admin_user),
):
    if agent_type not in DEFAULT_AGENT_CONFIGS:
        raise HTTPException(status_code=404, detail=f"未知 Agent 类型: {agent_type}")

    updates = payload.model_dump(exclude_unset=True)
    if "knowledge_base_id" in updates and updates["knowledge_base_id"]:
        if updates["knowledge_base_id"] not in rag_engine.knowledge_bases:
            raise HTTPException(status_code=400, detail="指定的知识库不存在")

    if "tools" in updates and updates["tools"] is not None:
        registered = {t["name"] for t in tool_registry.list_tools()} | _ANALYSIS_BUILTIN_TOOLS
        invalid = [t for t in updates["tools"] if t not in registered]
        if invalid:
            raise HTTPException(status_code=400, detail=f"包含未注册的工具: {', '.join(invalid)}")

    updated = agent_config_store.update(agent_type, updates)
    return success_response(data=updated, message="Agent 配置已更新并实时生效")


@router.post("/{agent_type}/reset", summary="恢复指定 Agent 的默认配置")
async def reset_agent_config(
    agent_type: str,
    _admin: dict = Depends(get_current_admin_user),
):
    if agent_type not in DEFAULT_AGENT_CONFIGS:
        raise HTTPException(status_code=404, detail=f"未知 Agent 类型: {agent_type}")
    restored = agent_config_store.reset(agent_type)
    return success_response(data=restored, message="已恢复默认配置")


@router.post("/aem/invoke", summary="AEM 自动化评测中台 HTTP 协议评测入口")
async def aem_invoke_agent(
    payload: AEMInvokeRequest,
    x_aem_api_key: Optional[str] = Header(default=None, alias="X-AEM-API-Key"),
    db: Session = Depends(get_db),
):
    """供 AEM (adapter_type=http) 主动发起多维自动化评测与打分调用"""
    if not settings.AEM_API_KEY or x_aem_api_key != settings.AEM_API_KEY:
        raise HTTPException(status_code=401, detail="无效的 AEM API Key")

    normalized_history = []
    for item in (payload.history or [])[-12:]:
        role = item.get("role", "user")
        normalized_history.append({
            "role": "user" if role in ("user", "human") else "assistant",
            "content": str(item.get("content", "")),
        })

    started = time.perf_counter()
    result = await router_agent.route_and_handle(
        message=payload.user_input,
        history=normalized_history,
        token=None,
        preferred_agent=payload.agent_type,
    )
    elapsed = int((time.perf_counter() - started) * 1000)
    spans = _build_chat_spans(
        message=payload.user_input,
        agent_type=result["agent_type"],
        mode=result["mode"],
        latency_ms=elapsed,
        routing=result.get("routing"),
        sources=result.get("sources") or [],
        tool_calls=result.get("tool_calls") or [],
        reply=result["reply"],
        status="OK",
        error_message=None,
    )
    monitor.record_call_log(
        db,
        log_type="eval",
        endpoint="/api/agents/aem/invoke",
        latency_ms=elapsed,
        agent_type=result["agent_type"],
        mode=result["mode"],
        status="success",
        tool_calls_count=len(result.get("tool_calls") or []),
        sources_count=len(result.get("sources") or []),
        query_preview=payload.user_input,
    )
    return {
        "final_output": result["reply"],
        "agent_type": result["agent_type"],
        "agent_name": result["agent_name"],
        "sources": result.get("sources") or [],
        "tool_calls": result.get("tool_calls") or [],
        "spans": spans,
        "total_cost": 0.0,
    }


@router.post("/{agent_type}/test", summary="单独测试指定 Agent")
async def test_single_agent(
    agent_type: str,
    payload: AgentTestRequest,
    current_user: dict = Depends(get_current_admin_user),
    db: Session = Depends(get_db),
):
    if agent_type not in router_agent.agents:
        raise HTTPException(status_code=404, detail=f"未知 Agent 类型: {agent_type}")

    started = time.perf_counter()
    token = current_user["token"]
    user_id = current_user["user_id"]

    result = await router_agent.agents[agent_type].handle(
        message=payload.message,
        history=[],
        token=token,
    )
    elapsed = int((time.perf_counter() - started) * 1000)
    monitor.record_call_log(
        db,
        log_type="test",
        endpoint=f"/api/agents/{agent_type}/test",
        latency_ms=elapsed,
        agent_type=agent_type,
        user_id=user_id,
        mode=result["mode"],
        tool_calls_count=len(result["tool_calls"]),
        sources_count=len(result["sources"]),
        query_preview=payload.message,
    )
    aem_reporter.report_chat(
        message=payload.message,
        reply=result["reply"],
        agent_type=agent_type,
        mode=result["mode"],
        latency_ms=elapsed,
        sources=result.get("sources"),
        tool_calls=result.get("tool_calls"),
    )
    return success_response(data={**result, "latency_ms": elapsed})


@router.get("/tools", summary="获取已注册的 Agent 工具列表")
async def list_tools(
    agent_type: Optional[str] = None,
    _admin: dict = Depends(get_current_admin_user),
):
    return success_response(data=tool_registry.list_tools(agent_type))
