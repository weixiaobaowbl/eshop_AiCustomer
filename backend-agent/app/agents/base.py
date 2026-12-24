"""
Agent 基类：基于 LangChain 实现原生 Function Calling、RAG 检索、动态配置与 SSE 流式输出
"""
import asyncio
from typing import Any, AsyncIterator, Dict, List, Optional
from langchain_core.messages import AIMessage, BaseMessage, HumanMessage, SystemMessage, ToolMessage

from app.core.agent_config import agent_config_store
from app.core.llm_client import llm_client
from app.core.rag_engine import rag_engine
from app.core.tool_registry import tool_registry

MAX_TOOL_ROUNDS = 3


class BaseAgent:
    agent_type: str = "base"

    def get_config(self) -> dict:
        return agent_config_store.get(self.agent_type)

    async def handle(
        self,
        message: str,
        history: List[Dict[str, str]],
        token: Optional[str] = None,
    ) -> dict:
        cfg = self.get_config()
        if not cfg.get("enabled", True):
            return {
                "reply": f"当前 {cfg['name']} 暂时维护中，请稍后重试或回复“转人工”联系人工客服。",
                "agent_type": self.agent_type,
                "agent_name": cfg["name"],
                "sources": [],
                "tool_calls": [],
                "mode": "disabled",
            }

        sources = self._retrieve_knowledge(message, cfg)
        if llm_client.is_configured:
            reply, tool_calls = await self._run_llm_with_tools(message, history, sources, cfg, token)
            if reply is not None:
                return {
                    "reply": reply,
                    "agent_type": self.agent_type,
                    "agent_name": cfg["name"],
                    "sources": sources,
                    "tool_calls": tool_calls,
                    "mode": "llm",
                }

        tool_calls = await self.run_local_tools(message, history, token, set(cfg.get("tools", [])))
        reply = self.build_local_reply(message, history, sources, tool_calls)
        return {
            "reply": reply,
            "agent_type": self.agent_type,
            "agent_name": cfg["name"],
            "sources": sources,
            "tool_calls": tool_calls,
            "mode": "local",
        }

    async def handle_stream(
        self,
        message: str,
        history: List[Dict[str, str]],
        token: Optional[str] = None,
    ) -> AsyncIterator[dict]:
        """流式处理：依次推送 sources、tool_calls、delta 文本块，以及最终 result 汇总"""
        cfg = self.get_config()
        if not cfg.get("enabled", True):
            disabled_text = f"当前 {cfg['name']} 暂时维护中，请稍后重试或回复“转人工”联系人工客服。"
            yield {"event": "delta", "data": disabled_text}
            yield {
                "event": "result",
                "data": {
                    "reply": disabled_text,
                    "agent_type": self.agent_type,
                    "agent_name": cfg["name"],
                    "sources": [],
                    "tool_calls": [],
                    "mode": "disabled",
                },
            }
            return

        sources = self._retrieve_knowledge(message, cfg)
        if sources:
            yield {"event": "sources", "data": sources}

        if llm_client.is_configured:
            streamed = await self._try_stream_llm(message, history, sources, cfg, token)
            if streamed is not None:
                tool_calls, lc_messages, preset_reply = streamed
                if tool_calls:
                    yield {"event": "tool_calls", "data": tool_calls}

                full_reply = ""
                if preset_reply is not None:
                    full_reply = preset_reply
                    for piece in _chunk_for_stream(preset_reply):
                        yield {"event": "delta", "data": piece}
                        await asyncio.sleep(0.01)
                else:
                    llm = llm_client.create_chat_model(
                        temperature=cfg["temperature"],
                        max_tokens=cfg["max_tokens"],
                        streaming=True,
                    )
                    async for chunk in llm.astream(lc_messages):
                        if chunk.content:
                            text_piece = str(chunk.content)
                            full_reply += text_piece
                            yield {"event": "delta", "data": text_piece}

                if full_reply:
                    yield {
                        "event": "result",
                        "data": {
                            "reply": full_reply.strip(),
                            "agent_type": self.agent_type,
                            "agent_name": cfg["name"],
                            "sources": sources,
                            "tool_calls": tool_calls,
                            "mode": "llm",
                        },
                    }
                    return

        tool_calls = await self.run_local_tools(message, history, token, set(cfg.get("tools", [])))
        if tool_calls:
            yield {"event": "tool_calls", "data": tool_calls}

        reply = self.build_local_reply(message, history, sources, tool_calls)
        for piece in _chunk_for_stream(reply):
            yield {"event": "delta", "data": piece}
            await asyncio.sleep(0.015)

        yield {
            "event": "result",
            "data": {
                "reply": reply,
                "agent_type": self.agent_type,
                "agent_name": cfg["name"],
                "sources": sources,
                "tool_calls": tool_calls,
                "mode": "local",
            },
        }

    def _retrieve_knowledge(self, message: str, cfg: dict) -> List[dict]:
        kb_id = cfg.get("knowledge_base_id")
        if not kb_id or kb_id not in rag_engine.knowledge_bases:
            return []
        return rag_engine.search(
            query=message,
            knowledge_base_id=kb_id,
            top_k=int(cfg.get("top_k", 3)),
            threshold=float(cfg.get("threshold", 0.28)),
        )

    async def _run_llm_with_tools(
        self,
        message: str,
        history: List[Dict[str, str]],
        sources: List[dict],
        cfg: dict,
        token: Optional[str],
    ) -> tuple[Optional[str], List[dict]]:
        """执行原生 Function Calling 工具循环并返回最终回复"""
        tool_calls_log: List[dict] = []
        lc_tools = tool_registry.build_langchain_tools(cfg.get("tools", []), token=token, recorder=tool_calls_log)
        tool_map = {t.name: t for t in lc_tools}
        lc_messages = self._build_lc_messages(message, history, sources, cfg["system_prompt"])

        try:
            llm = llm_client.create_chat_model(
                temperature=cfg["temperature"],
                max_tokens=cfg["max_tokens"],
            )
            bound_llm = llm.bind_tools(lc_tools) if lc_tools else llm

            for _ in range(MAX_TOOL_ROUNDS):
                ai_msg = await bound_llm.ainvoke(lc_messages)
                lc_messages.append(ai_msg)
                if not ai_msg.tool_calls:
                    return str(ai_msg.content).strip(), tool_calls_log
                await self._append_tool_results(lc_messages, ai_msg.tool_calls, tool_map)

            final_msg = await llm.ainvoke(lc_messages)
            return str(final_msg.content).strip(), tool_calls_log
        except Exception as exc:
            print(f"[WARN] Function calling failed for {self.agent_type}: {exc}")
            return None, tool_calls_log

    async def _try_stream_llm(
        self,
        message: str,
        history: List[Dict[str, str]],
        sources: List[dict],
        cfg: dict,
        token: Optional[str],
    ) -> Optional[tuple[List[dict], List[BaseMessage], Optional[str]]]:
        """流式前先执行工具规划循环；返回 (tool_calls, 待流式消息列表, 或已直接生成的回复)"""
        tool_calls_log: List[dict] = []
        lc_tools = tool_registry.build_langchain_tools(cfg.get("tools", []), token=token, recorder=tool_calls_log)
        lc_messages = self._build_lc_messages(message, history, sources, cfg["system_prompt"])
        if not lc_tools:
            return tool_calls_log, lc_messages, None

        tool_map = {t.name: t for t in lc_tools}
        try:
            llm = llm_client.create_chat_model(
                temperature=cfg["temperature"],
                max_tokens=cfg["max_tokens"],
            )
            bound_llm = llm.bind_tools(lc_tools)
            for _ in range(MAX_TOOL_ROUNDS):
                ai_msg = await bound_llm.ainvoke(lc_messages)
                lc_messages.append(ai_msg)
                if not ai_msg.tool_calls:
                    # 无需工具或已拿到最终文本：若有工具调用则直接流式输出最终轮，否则返回该文本分块流式输出
                    return tool_calls_log, lc_messages, str(ai_msg.content).strip()
                await self._append_tool_results(lc_messages, ai_msg.tool_calls, tool_map)
            return tool_calls_log, lc_messages, None
        except Exception as exc:
            print(f"[WARN] Stream tool-loop failed for {self.agent_type}: {exc}")
            return None

    async def _append_tool_results(
        self,
        lc_messages: List[BaseMessage],
        raw_tool_calls: List[dict],
        tool_map: Dict[str, Any],
    ):
        for call in raw_tool_calls:
            name = call.get("name", "")
            args = call.get("args") or {}
            call_id = call.get("id") or name
            tool_obj = tool_map.get(name)
            if not tool_obj:
                lc_messages.append(ToolMessage(content=f"工具 {name} 不可用", tool_call_id=call_id))
                continue
            output = await tool_obj.ainvoke(args)
            lc_messages.append(ToolMessage(content=str(output), tool_call_id=call_id))

    def _build_lc_messages(
        self,
        message: str,
        history: List[Dict[str, str]],
        sources: List[dict],
        system_prompt: str,
    ) -> List[BaseMessage]:
        messages: List[BaseMessage] = [SystemMessage(content=system_prompt)]
        for item in history[-10:]:
            role = item.get("role")
            content = item.get("content", "")
            messages.append(HumanMessage(content=content) if role == "user" else AIMessage(content=content))

        user_prompt = message
        if sources:
            kb_lines = [f"- [{s['document_name']}] {s['content'][:500]}" for s in sources]
            user_prompt = "【知识库参考资料】\n" + "\n".join(kb_lines) + f"\n\n【用户当前问题】\n{message}"
        messages.append(HumanMessage(content=user_prompt))
        return messages

    async def run_local_tools(
        self,
        message: str,
        history: List[Dict[str, str]],
        token: Optional[str],
        enabled_tools: set[str],
    ) -> List[dict]:
        return []

    def build_local_reply(
        self,
        message: str,
        history: List[Dict[str, str]],
        sources: List[dict],
        tool_calls: List[dict],
    ) -> str:
        cfg = self.get_config()
        if sources:
            top = sources[0]
            return f"根据《{top['document_name']}》，为您整理如下信息：\n\n{top['content'][:500]}"
        return f"您好，我是{cfg['name']}。已收到您的问题“{message}”，请补充更多细节以便为您进一步处理。"

    def get_metadata(self) -> dict:
        return self.get_config()


def _chunk_for_stream(text: str, size: int = 16) -> List[str]:
    if not text:
        return []
    return [text[i : i + size] for i in range(0, len(text), size)]
