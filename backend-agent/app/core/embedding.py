"""
文本向量化服务
优先调用 DashScope / OpenAI Embedding API；未配置真实 Key 时自动降级为本地中英文语义哈希向量
"""
import hashlib
import math
import re
from typing import List, Set
import httpx
import numpy as np
from app.config import settings

LOCAL_DIM = 512
_TOKEN_RE = re.compile(r"[a-z0-9]+|[\u4e00-\u9fff]+")
_ZH_STOP_PHRASES = (
    "请问一下", "请问", "帮我查一下", "帮我", "能不能", "可以吗", "有没有", "为什么",
    "是不是", "怎么样", "怎么", "如何", "什么", "多少", "哪些", "一下", "一下吗",
    "我的", "你的", "这个", "那个", "吗", "呢", "啊", "吧", "的", "了", "是", "在", "有", "和",
)
_ZH_STOP_RE = re.compile("|".join(_ZH_STOP_PHRASES))
_ZH_STOPWORDS = {"的", "了", "吗", "呢", "啊", "吧", "是", "在", "有", "和", "我", "你", "他", "这", "那"}


def _is_real_key(key: str | None) -> bool:
    if not key:
        return False
    lowered = key.strip().lower()
    return bool(lowered) and not lowered.startswith("your-")


def extract_terms(text: str) -> List[str]:
    """提取英文/数字词元及中文单字、双字、三字 n-gram"""
    lowered = text.lower()
    terms: List[str] = []
    for seg in _TOKEN_RE.findall(lowered):
        if seg[0].isascii():
            terms.append(seg)
            continue
        length = len(seg)
        for ch in seg:
            if ch not in _ZH_STOPWORDS:
                terms.append(ch)
        for i in range(length - 1):
            terms.append(seg[i : i + 2])
        for i in range(length - 2):
            terms.append(seg[i : i + 3])
    return terms


def extract_key_tokens(text: str) -> Set[str]:
    """用于本地检索覆盖率加权的关键词集合（先过滤疑问虚词，再提取双字中文词与英文/数字词）"""
    cleaned = _ZH_STOP_RE.sub(" ", text.lower())
    tokens: Set[str] = set()
    for seg in _TOKEN_RE.findall(cleaned):
        if seg[0].isascii():
            tokens.add(seg)
            continue
        if len(seg) == 1:
            if seg not in _ZH_STOPWORDS:
                tokens.add(seg)
            continue
        for i in range(len(seg) - 1):
            tokens.add(seg[i : i + 2])
    return tokens


def _local_embed_one(text: str) -> np.ndarray:
    vec = np.zeros(LOCAL_DIM, dtype=np.float32)
    terms = extract_terms(text)
    if not terms:
        return vec

    counts: dict[str, int] = {}
    for term in terms:
        counts[term] = counts.get(term, 0) + 1

    for term, count in counts.items():
        digest = hashlib.md5(term.encode("utf-8")).digest()
        idx = int.from_bytes(digest[:4], "little") % LOCAL_DIM
        sign = 1.0 if digest[4] % 2 == 0 else -1.0
        # 英文/数字及多字词权重高于单字
        weight = 2.0 if (term[0].isascii() or len(term) >= 2) else 0.7
        vec[idx] += sign * weight * (1.0 + math.log(count))

    norm = float(np.linalg.norm(vec))
    if norm > 0:
        vec /= norm
    return vec


class EmbeddingService:
    def __init__(self):
        self.mode = self._detect_mode()
        self.degraded = False

    def _detect_mode(self) -> str:
        if _is_real_key(settings.DASHSCOPE_API_KEY):
            return "dashscope"
        if _is_real_key(settings.OPENAI_API_KEY):
            return "openai"
        return "local"

    def embed(self, texts: List[str]) -> np.ndarray:
        if not texts:
            return np.zeros((0, LOCAL_DIM), dtype=np.float32)

        if self.mode == "dashscope":
            return self._call_openai_compat(
                base_url=settings.DASHSCOPE_BASE_URL.rstrip("/"),
                api_key=settings.DASHSCOPE_API_KEY,
                model=settings.EMBEDDING_MODEL,
                texts=texts,
            )

        if self.mode == "openai":
            return self._call_openai_compat(
                base_url=settings.OPENAI_API_BASE.rstrip("/"),
                api_key=settings.OPENAI_API_KEY,
                model="text-embedding-ada-002",
                texts=texts,
            )

        return np.stack([_local_embed_one(t) for t in texts], axis=0)

    def _call_openai_compat(
        self, base_url: str, api_key: str, model: str, texts: List[str], batch_size: int = 10
    ) -> np.ndarray:
        """远程调用失败时抛出异常而不永久降级 self.mode，避免与持久化向量维度冲突"""
        try:
            all_embeddings: List[List[float]] = []
            with httpx.Client(timeout=30.0) as client:
                for start in range(0, len(texts), batch_size):
                    batch = texts[start : start + batch_size]
                    resp = client.post(
                        f"{base_url}/embeddings",
                        headers={"Authorization": f"Bearer {api_key}"},
                        json={"model": model, "input": batch},
                    )
                    resp.raise_for_status()
                    data = sorted(resp.json()["data"], key=lambda item: item.get("index", 0))
                    all_embeddings.extend(item["embedding"] for item in data)

            arr = np.array(all_embeddings, dtype=np.float32)
            norms = np.linalg.norm(arr, axis=1, keepdims=True)
            norms[norms == 0] = 1.0
            self.degraded = False
            return arr / norms
        except Exception as exc:
            self.degraded = True
            print(f"[WARN] Remote embedding failed ({exc}); keeping mode={self.mode} for retry")
            raise RuntimeError(f"远程 Embedding 服务调用失败，请稍后重试: {exc}") from exc


embedding_service = EmbeddingService()
