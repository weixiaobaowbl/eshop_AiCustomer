"""
售前咨询 Agent：处理商品推荐、参数对比、价格与库存查询
"""
import re
from typing import Dict, List, Optional
from app.agents.base import BaseAgent
from app.core.tool_registry import tool_registry

_PRODUCT_ID_RE = re.compile(r"(?:商品|产品|id|ID)\s*[#：:]?\s*(\d+)")
_PRICE_MAX_RE = re.compile(r"(\d+(?:\.\d+)?)\s*(?:元|块)?(?:以内|以下|左右)")
_PRICE_MIN_RE = re.compile(r"(\d+(?:\.\d+)?)\s*(?:元|块)?以上")
_KNOWN_KEYWORDS = [
    "iPhone", "Samsung", "Galaxy", "Huawei", "Mate", "MacBook", "Dell", "XPS",
    "iPad", "Sony", "AirPods", "Watch", "Switch", "手机", "笔记本", "电脑", "平板",
    "耳机", "手表", "手环", "扫地机器人", "空气净化器", "咖啡机", "风扇", "牙刷",
    "连衣裙", "西装", "夹克", "T恤", "跑步鞋", "瑜伽垫", "背包", "牛奶", "坚果", "牛排", "三文鱼", "面膜", "精华",
]


class PresalesAgent(BaseAgent):
    agent_type = "presales"

    async def run_local_tools(
        self,
        message: str,
        history: List[Dict[str, str]],
        token: Optional[str],
        enabled_tools: set[str],
    ) -> List[dict]:
        calls: List[dict] = []

        product_id = self._extract_product_id(message)
        if product_id and "get_product_detail" in enabled_tools:
            calls.append(await tool_registry.execute("get_product_detail", {"product_id": product_id}, token=token))
            return calls

        keyword = self._extract_keyword(message)
        min_price, max_price = self._extract_price_range(message)
        should_search = keyword or min_price is not None or max_price is not None or self._is_browse_intent(message)
        if should_search and "search_products" in enabled_tools:
            args: Dict[str, object] = {}
            if keyword:
                args["query"] = keyword
            if min_price is not None:
                args["min_price"] = min_price
            if max_price is not None:
                args["max_price"] = max_price
            calls.append(await tool_registry.execute("search_products", args, token=token))

        return calls

    def _extract_product_id(self, text: str) -> Optional[int]:
        match = _PRODUCT_ID_RE.search(text)
        return int(match.group(1)) if match else None

    def _extract_keyword(self, text: str) -> Optional[str]:
        lowered = text.lower()
        for kw in _KNOWN_KEYWORDS:
            if kw.lower() in lowered:
                return kw
        return None

    def _extract_price_range(self, text: str) -> tuple[Optional[float], Optional[float]]:
        max_match = _PRICE_MAX_RE.search(text)
        min_match = _PRICE_MIN_RE.search(text)
        min_price = float(min_match.group(1)) if min_match else None
        max_price = float(max_match.group(1)) if max_match else None
        return min_price, max_price

    def _is_browse_intent(self, text: str) -> bool:
        return any(word in text for word in ("推荐", "有什么", "热销", "买什么", "多少钱", "价格", "库存", "现货"))

    def build_local_reply(
        self,
        message: str,
        history: List[Dict[str, str]],
        sources: List[dict],
        tool_calls: List[dict],
    ) -> str:
        sections: List[str] = []

        for call in tool_calls:
            if not call.get("success"):
                sections.append(f"（实时商品库暂不可用：{call.get('error')}，以下结合产品知识库为您解答）")
                continue
            if call["tool_name"] == "get_product_detail":
                sections.append(self._format_product_detail(call["data"]))
            elif call["tool_name"] == "search_products":
                sections.append(self._format_product_list(call["data"], call["args"]))

        if sources:
            top = sources[0]
            snippet = top["content"].strip()[:420]
            sections.append(f"📘 产品知识库参考（《{top['document_name']}》）：\n{snippet}")

        if not sections:
            return "您好，我是售前顾问！您可以告诉我预算、品类或具体商品名称（如“推荐一款适合学生的笔记本”或“iPhone 15 Pro 多少钱”），我帮您实时查价并推荐。"
        return "\n\n".join(sections)

    def _format_product_detail(self, product: dict) -> str:
        return (
            f"📦 **{product.get('name')}**（ID: {product.get('id')}）\n"
            f"- 价格：¥{product.get('price')}\n"
            f"- 库存：{product.get('stock')} 件\n"
            f"- 状态：{product.get('status')}\n"
            f"- 简介：{product.get('description') or '暂无详细描述'}"
        )

    def _format_product_list(self, data: dict, args: dict) -> str:
        items = data.get("items", [])
        if not items:
            kw = args.get("query") or "当前条件"
            return f"在商城实时商品库中暂未找到与“{kw}”完全匹配的商品。您可以尝试换个品类关键词（如手机、笔记本、耳机、平板）。"

        lines = [f"为您在商城实时检索到 {len(items)} 款相关商品："]
        for item in items:
            lines.append(
                f"- **{item['name']}**（ID: {item['id']}）｜¥{item['price']}｜库存 {item['stock']} 件｜{item.get('description') or ''}"
            )
        return "\n".join(lines)
