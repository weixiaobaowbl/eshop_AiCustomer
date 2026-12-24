"""
Agent 工具注册与调度器（兼容 LangChain StructuredTool 原生 Function Calling）
"""
import json
from dataclasses import dataclass, field
from typing import Any, Awaitable, Callable, Dict, List, Optional, Type
from langchain_core.tools import StructuredTool
from pydantic import BaseModel


@dataclass
class ToolDefinition:
    name: str
    description: str
    parameters: Dict[str, Any]
    handler: Callable[..., Awaitable[dict]]
    args_schema: Optional[Type[BaseModel]] = None
    agents: List[str] = field(default_factory=list)


class ToolRegistry:
    def __init__(self):
        self._tools: Dict[str, ToolDefinition] = {}

    def register(self, tool: ToolDefinition):
        self._tools[tool.name] = tool

    def get(self, name: str) -> ToolDefinition | None:
        return self._tools.get(name)

    def list_tools(self, agent_type: str | None = None) -> List[dict]:
        items = []
        for tool in self._tools.values():
            if agent_type and agent_type not in tool.agents:
                continue
            items.append({
                "name": tool.name,
                "description": tool.description,
                "parameters": tool.parameters,
                "agents": tool.agents,
            })
        return items

    async def execute(self, name: str, args: Dict[str, Any], token: str | None = None) -> dict:
        tool = self._tools.get(name)
        if not tool:
            return {"tool_name": name, "args": args, "success": False, "error": f"工具 '{name}' 未注册"}
        try:
            data = await tool.handler(token=token, **args)
            return {"tool_name": name, "args": args, "success": True, "data": data}
        except Exception as exc:
            return {"tool_name": name, "args": args, "success": False, "error": str(exc)}

    def build_langchain_tools(
        self,
        tool_names: List[str],
        token: Optional[str],
        recorder: Optional[List[dict]] = None,
    ) -> List[StructuredTool]:
        """构建绑定了当前用户鉴权令牌的 LangChain 工具列表，供 LLM 原生 Function Calling 使用"""
        lc_tools: List[StructuredTool] = []
        for name in tool_names:
            tool_def = self._tools.get(name)
            if not tool_def:
                continue
            lc_tools.append(self._wrap_langchain_tool(tool_def, token, recorder))
        return lc_tools

    def _wrap_langchain_tool(
        self,
        tool_def: ToolDefinition,
        token: Optional[str],
        recorder: Optional[List[dict]],
    ) -> StructuredTool:
        async def _runner(**kwargs: Any) -> str:
            cleaned_args = {k: v for k, v in kwargs.items() if v is not None}
            record = await self.execute(tool_def.name, cleaned_args, token=token)
            if recorder is not None:
                recorder.append(record)
            payload = record["data"] if record["success"] else {"error": record["error"]}
            return json.dumps(payload, ensure_ascii=False)

        return StructuredTool.from_function(
            coroutine=_runner,
            name=tool_def.name,
            description=tool_def.description,
            args_schema=tool_def.args_schema,
        )


tool_registry = ToolRegistry()
