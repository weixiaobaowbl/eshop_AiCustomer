"""
技术支持 Agent：处理设备故障报错、错误码排查、安装配置与使用指导
"""
import re
from typing import Dict, List, Optional
from app.agents.base import BaseAgent
from app.core.tool_registry import tool_registry

_ERROR_CODE_RE = re.compile(r"(?:code|错误码|报错)\s*[:：#]?\s*(\d{2,5})", re.IGNORECASE)


class TechSupportAgent(BaseAgent):
    agent_type = "techsupport"

    async def run_local_tools(
        self,
        message: str,
        history: List[Dict[str, str]],
        token: Optional[str],
        enabled_tools: set[str],
    ) -> List[dict]:
        if "diagnose_fault" not in enabled_tools:
            return []
        code_match = _ERROR_CODE_RE.search(message)
        if code_match or any(k in message for k in ("故障", "报错", "无法开机", "连不上", "配网", "排查")):
            args: Dict[str, object] = {"symptom": message}
            if code_match:
                args["error_code"] = code_match.group(1)
            return [await tool_registry.execute("diagnose_fault", args, token=token)]
        return []

    def build_local_reply(
        self,
        message: str,
        history: List[Dict[str, str]],
        sources: List[dict],
        tool_calls: List[dict],
    ) -> str:
        code_match = _ERROR_CODE_RE.search(message)
        header = (
            f"检测到您反馈的错误码 **Code {code_match.group(1)}**，为您检索到对应排查方案：\n\n"
            if code_match
            else "为您检索到以下技术支持与排查指南：\n\n"
        )

        effective_sources = sources
        if not effective_sources and tool_calls and tool_calls[0].get("success"):
            solutions = tool_calls[0]["data"].get("solutions") or []
            effective_sources = [
                {"document_name": s["document"], "content": s["content"]}
                for s in solutions
            ]

        if not effective_sources:
            return (
                "暂未在技术知识库中找到完全匹配的故障记录。请您补充设备型号、完整报错信息及出现前的操作步骤，"
                "或回复“转人工”由工程师远程协助。"
            )

        snippets = []
        refs = []
        for src in effective_sources[:2]:
            snippets.append(src["content"].strip()[:500])
            if src["document_name"] not in refs:
                refs.append(src["document_name"])

        body = "\n\n---\n\n".join(snippets)
        ref_line = "、".join(f"《{r}》" for r in refs)
        return f"{header}{body}\n\n参考文档：{ref_line}\n\n请按上述步骤尝试，如仍未解决，请告诉我具体卡在哪一步，我们继续排查！"
