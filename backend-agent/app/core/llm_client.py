"""
LLM 客户端（基于 LangChain ChatOpenAI，兼容 DeepSeek / OpenAI API）
支持普通对话、原生 Function Calling（bind_tools）与异步流式输出（astream）；
未配置真实 API Key 时自动标记为离线模式，由上层走规则/知识库模板降级。
"""
from typing import AsyncIterator, Dict, List, Optional
from langchain_core.messages import AIMessage, BaseMessage, HumanMessage, SystemMessage
from langchain_openai import ChatOpenAI
from app.config import settings


def _is_real_key(key: Optional[str]) -> bool:
    if not key:
        return False
    lowered = key.strip().lower()
    return bool(lowered) and not lowered.startswith("your-")


def to_lc_messages(messages: List[Dict[str, str]]) -> List[BaseMessage]:
    converted: List[BaseMessage] = []
    for item in messages:
        role = item.get("role", "user")
        content = item.get("content", "")
        if role == "system":
            converted.append(SystemMessage(content=content))
        elif role == "assistant":
            converted.append(AIMessage(content=content))
        else:
            converted.append(HumanMessage(content=content))
    return converted


class LLMClient:
    def __init__(self):
        self.api_key = settings.DEEPSEEK_API_KEY
        self.model = settings.DEEPSEEK_MODEL
        self.base_url = settings.DEEPSEEK_BASE_URL.rstrip("/")

    @property
    def is_configured(self) -> bool:
        return _is_real_key(self.api_key)

    def create_chat_model(
        self,
        temperature: float = 0.3,
        max_tokens: int = 1024,
        streaming: bool = False,
    ) -> ChatOpenAI:
        base = self.base_url if self.base_url.endswith("/v1") else f"{self.base_url}/v1"
        return ChatOpenAI(
            model=self.model,
            api_key=self.api_key,
            base_url=base,
            temperature=temperature,
            max_tokens=max_tokens,
            streaming=streaming,
            timeout=30.0,
        )

    async def chat(
        self,
        messages: List[Dict[str, str]],
        temperature: float = 0.3,
        max_tokens: int = 1024,
    ) -> Optional[str]:
        if not self.is_configured:
            return None
        try:
            llm = self.create_chat_model(temperature=temperature, max_tokens=max_tokens)
            resp = await llm.ainvoke(to_lc_messages(messages))
            return str(resp.content).strip() if resp.content else None
        except Exception as exc:
            print(f"[WARN] LangChain LLM call failed ({exc}), falling back to local synthesizer")
            return None

    async def stream_chat(
        self,
        messages: List[Dict[str, str]],
        temperature: float = 0.3,
        max_tokens: int = 1024,
    ) -> AsyncIterator[str]:
        if not self.is_configured:
            return
        llm = self.create_chat_model(
            temperature=temperature, max_tokens=max_tokens, streaming=True
        )
        async for chunk in llm.astream(to_lc_messages(messages)):
            if chunk.content:
                yield str(chunk.content)


llm_client = LLMClient()
