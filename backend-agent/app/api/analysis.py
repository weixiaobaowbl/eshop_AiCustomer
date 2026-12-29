"""
电商数据分析 Agent API（端口 8001，仅管理员可访问）
提供同步查询、SSE 流式分析、快捷问题与 Schema 概览接口
"""
import json
import logging
import time
from typing import Dict, List, Optional
from fastapi import APIRouter, Depends, HTTPException
from fastapi.responses import StreamingResponse
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session

from app.agents.analysis_agent import analysis_agent
from app.core import monitor
from app.core.aem_telemetry import aem_reporter
from app.core.schema_descriptions import ANALYSIS_PRESETS, SCHEMA_SUMMARY
from app.database import get_db
from app.utils.auth import get_current_admin_user
from app.utils.response import success_response

logger = logging.getLogger(__name__)
router = APIRouter(dependencies=[Depends(get_current_admin_user)])


class AnalysisQueryRequest(BaseModel):
    question: str = Field(..., min_length=1, max_length=1000, description="自然语言数据分析问题")
    history: Optional[List[Dict[str, str]]] = Field(default=None, description="多轮追问历史")


def _format_sse(event: str, data: object) -> str:
    return f"event: {event}\ndata: {json.dumps(data, ensure_ascii=False)}\n\n"


@router.get("/presets", summary="获取数据分析快捷问题")
async def get_presets():
    return success_response(data=ANALYSIS_PRESETS)


@router.get("/schema", summary="获取支持分析的数据表概览")
async def get_schema_summary():
    return success_response(data=SCHEMA_SUMMARY)


@router.post("/query", summary="执行自然语言数据分析（同步）")
async def query_analysis(
    payload: AnalysisQueryRequest,
    current_user: dict = Depends(get_current_admin_user),
    db: Session = Depends(get_db),
):
    started = time.perf_counter()
    try:
        result = await analysis_agent.analyze(db, payload.question, payload.history)
    except Exception as exc:
        logger.exception("数据分析执行异常")
        elapsed = int((time.perf_counter() - started) * 1000)
        monitor.record_call_log(
            db, log_type="analysis", endpoint="/api/analysis/query", latency_ms=elapsed,
            agent_type="analysis", user_id=current_user["user_id"], status="error",
            query_preview=payload.question, error_message=str(exc),
        )
        aem_reporter.report_analysis(
            question=payload.question, latency_ms=elapsed, status="ERROR", error_message=str(exc),
        )
        raise HTTPException(status_code=500, detail="数据分析失败，请稍后重试")

    elapsed = int((time.perf_counter() - started) * 1000)
    if not result.get("success"):
        monitor.record_call_log(
            db, log_type="analysis", endpoint="/api/analysis/query", latency_ms=elapsed,
            agent_type="analysis", user_id=current_user["user_id"], status="error",
            mode=result.get("mode", "local"), query_preview=payload.question,
            error_message=result.get("error"),
        )
        aem_reporter.report_analysis(
            question=payload.question,
            latency_ms=elapsed,
            sql=result.get("sql", ""),
            mode=result.get("mode", "local"),
            status="ERROR",
            error_message=result.get("error"),
        )
        raise HTTPException(status_code=400, detail=result.get("error", "分析失败"))

    monitor.record_call_log(
        db, log_type="analysis", endpoint="/api/analysis/query", latency_ms=elapsed,
        agent_type="analysis", user_id=current_user["user_id"], status="success",
        mode=result.get("mode", "local"), query_preview=payload.question,
    )
    aem_reporter.report_analysis(
        question=payload.question,
        latency_ms=elapsed,
        sql=result.get("sql", ""),
        row_count=int(result.get("row_count", 0)),
        answer=result.get("answer", ""),
        report=result.get("report", ""),
        mode=result.get("mode", "local"),
    )
    return success_response(data={**result, "latency_ms": elapsed})


@router.post("/stream", summary="执行自然语言数据分析（SSE 流式进度与报告）")
async def stream_analysis(
    payload: AnalysisQueryRequest,
    current_user: dict = Depends(get_current_admin_user),
    db: Session = Depends(get_db),
):
    started = time.perf_counter()

    async def event_generator():
        final_result = None
        try:
            async for evt in analysis_agent.analyze_stream(db, payload.question, payload.history):
                if evt["event"] == "result":
                    final_result = evt["data"]
                else:
                    yield _format_sse(evt["event"], evt["data"])

            elapsed = int((time.perf_counter() - started) * 1000)
            if final_result is not None:
                monitor.record_call_log(
                    db, log_type="analysis", endpoint="/api/analysis/stream", latency_ms=elapsed,
                    agent_type="analysis", user_id=current_user["user_id"], status="success",
                    mode=final_result.get("mode", "local"), query_preview=payload.question,
                )
                aem_reporter.report_analysis(
                    question=payload.question,
                    latency_ms=elapsed,
                    sql=final_result.get("sql", ""),
                    row_count=int(final_result.get("row_count", 0)),
                    answer=final_result.get("answer", ""),
                    report=final_result.get("report", ""),
                    mode=final_result.get("mode", "local"),
                )
                yield _format_sse("done", {"mode": final_result.get("mode", "local"), "latency_ms": elapsed})
        except Exception as exc:
            logger.exception("流式数据分析异常")
            elapsed = int((time.perf_counter() - started) * 1000)
            monitor.record_call_log(
                db, log_type="analysis", endpoint="/api/analysis/stream", latency_ms=elapsed,
                agent_type="analysis", user_id=current_user["user_id"], status="error",
                query_preview=payload.question, error_message=str(exc),
            )
            aem_reporter.report_analysis(
                question=payload.question, latency_ms=elapsed, status="ERROR", error_message=str(exc),
            )
            yield _format_sse("error", {"message": "数据分析失败，请稍后重试"})

    return StreamingResponse(
        event_generator(),
        media_type="text/event-stream",
        headers={"Cache-Control": "no-cache", "X-Accel-Buffering": "no"},
    )
