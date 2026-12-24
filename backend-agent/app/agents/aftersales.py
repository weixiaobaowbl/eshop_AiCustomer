"""
售后服务 Agent：处理订单查询、发货/物流询问、退换货申请与售后政策答疑
"""
import re
from typing import Dict, List, Optional
from app.agents.base import BaseAgent
from app.core.tool_registry import tool_registry

_ORDER_NO_RE = re.compile(r"\bORD[A-Z0-9]{4,}\b", re.IGNORECASE)
_ORDER_ID_RE = re.compile(r"订单\s*(?:id|ID|编号)?\s*[#：:]?\s*(\d{1,8})\b")

STATUS_LABELS = {
    "pending_payment": "待支付",
    "paid": "已支付（仓库备货中，预计 24 小时内发货）",
    "shipped": "已发货（运输中）",
    "delivered": "已送达",
    "completed": "已完成",
    "cancelled": "已取消",
    "refunded": "已退款",
}


class AftersalesAgent(BaseAgent):
    agent_type = "aftersales"

    async def run_local_tools(
        self,
        message: str,
        history: List[Dict[str, str]],
        token: Optional[str],
        enabled_tools: set[str],
    ) -> List[dict]:
        calls: List[dict] = []
        order_no = self._find_order_no(message, history)
        order_id = self._find_order_id(message)

        if self._is_submit_return_intent(message) and (order_no or order_id) and "apply_after_sale" in enabled_tools:
            after_type = "exchange" if "换货" in message else "return_refund"
            args: Dict[str, object] = {
                "after_sale_type": after_type,
                "reason": self._extract_return_reason(message),
            }
            if order_no:
                args["order_no"] = order_no
            else:
                args["order_id"] = order_id
            calls.append(await tool_registry.execute("apply_after_sale", args, token=token))
            return calls

        if self._is_logistics_intent(message) and (order_no or order_id) and "query_logistics" in enabled_tools:
            log_args = {"order_no": order_no} if order_no else {"order_id": order_id}
            calls.append(await tool_registry.execute("query_logistics", log_args, token=token))

        if order_no and "query_orders" in enabled_tools:
            calls.append(await tool_registry.execute("query_orders", {"order_no": order_no}, token=token))
        elif order_id and "get_order_detail" in enabled_tools:
            calls.append(await tool_registry.execute("get_order_detail", {"order_id": order_id}, token=token))
        elif self._is_order_query_intent(message) and token and "query_orders" in enabled_tools:
            calls.append(await tool_registry.execute("query_orders", {"limit": 5}, token=token))

        if any(k in message for k in ("售后进度", "退款进度", "我的售后", "售后单")) and token and "get_after_sales" in enabled_tools:
            calls.append(await tool_registry.execute("get_after_sales", {"limit": 5}, token=token))

        return calls

    def _find_order_no(self, message: str, history: List[Dict[str, str]]) -> Optional[str]:
        match = _ORDER_NO_RE.search(message)
        if match:
            return match.group(0).upper()
        for item in reversed(history[-6:]):
            match = _ORDER_NO_RE.search(item.get("content", ""))
            if match:
                return match.group(0).upper()
        return None

    def _find_order_id(self, message: str) -> Optional[int]:
        match = _ORDER_ID_RE.search(message)
        return int(match.group(1)) if match else None

    def _is_submit_return_intent(self, text: str) -> bool:
        action_words = ("申请退货", "我要退货", "帮我退货", "办理退货", "申请退款", "申请换货", "我要换货")
        return any(w in text for w in action_words)

    def _is_logistics_intent(self, text: str) -> bool:
        return any(w in text for w in ("物流", "快递", "运单", "到哪了", "配送进度"))

    def _is_order_query_intent(self, text: str) -> bool:
        return any(w in text for w in ("我的订单", "查订单", "什么时候发货", "物流", "发货了吗", "订单状态"))

    def _extract_return_reason(self, text: str) -> str:
        match = re.search(r"(?:原因|因为)[是：:\s]*([^，。！？]{2,40})", text)
        return match.group(1).strip() if match else "用户通过智能客服申请退换货"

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
                sections.append(f"⚠️ 查询/办理未完成：{call.get('error')}")
                continue
            name = call["tool_name"]
            if name == "query_orders":
                sections.append(self._format_orders(call["data"]))
            elif name == "get_order_detail":
                sections.append(self._format_single_order(call["data"]))
            elif name == "query_logistics":
                sections.append(self._format_logistics(call["data"]))
            elif name == "apply_after_sale":
                data = call["data"]
                sections.append(
                    f"✅ 售后申请已提交！\n"
                    f"- 售后单号：**{data.get('after_sale_no')}**\n"
                    f"- 类型：{data.get('type')}\n"
                    f"- 退款金额：¥{data.get('refund_amount')}\n"
                    f"- 当前状态：{data.get('status')}（1-3 个工作日内完成审核）"
                )
            elif name == "get_after_sales":
                sections.append(self._format_after_sales(call["data"]))

        if self._is_submit_return_intent(message) and not tool_calls:
            sections.append("我可以帮您直接提交退换货申请，请提供您的 **订单号**（例如 `ORD...`）以及退换货原因。")

        if sources:
            top = sources[0]
            sections.append(f"📘 售后政策参考（《{top['document_name']}》）：\n{top['content'].strip()[:420]}")

        if not sections:
            return "您好，我是售后专员！请提供您的订单号，我可以为您查询发货进度、物流轨迹或直接发起退换货申请。"
        return "\n\n".join(sections)

    def _format_orders(self, data: dict) -> str:
        items = data.get("items", [])
        if not items:
            target = data.get("matched_order_no")
            if target:
                return f"未查到订单号 **{target}** 的记录，请核对订单号是否正确或确认当前登录账号。"
            return "您当前账号下暂无订单记录。如需查询指定订单，请直接发送订单号（如 `ORD...`）。"

        lines = [f"为您查到以下 {len(items)} 笔订单信息："]
        for order in items:
            status_text = STATUS_LABELS.get(order.get("status", ""), order.get("status", ""))
            lines.append(
                f"- 订单号 **{order['order_no']}**（ID: {order['id']}）｜金额：¥{order['total_amount']}｜状态：{status_text}"
            )
        return "\n".join(lines)

    def _format_single_order(self, order: dict) -> str:
        status_text = STATUS_LABELS.get(order.get("status", ""), order.get("status", ""))
        item_names = "、".join(f"{it['product_name']}×{it['quantity']}" for it in order.get("items", []))
        return (
            f"📋 订单详情：**{order.get('order_no')}**\n"
            f"- 状态：{status_text}\n"
            f"- 总金额：¥{order.get('total_amount')}\n"
            f"- 商品：{item_names or '无'}\n"
            f"- 收货信息：{order.get('shipping_address') or '-'}"
        )

    def _format_logistics(self, data: dict) -> str:
        info = data.get("logistics") or {}
        nodes = data.get("nodes") or []
        lines = [
            f"🚚 物流信息：**{info.get('logistics_company', '-')}**（运单号：`{info.get('tracking_number', '-')}`）",
            f"- 当前状态：{info.get('status', '-')}",
            f"- 预计送达：{info.get('estimated_delivery') or '待更新'}",
        ]
        if nodes:
            latest = nodes[-1]
            lines.append(f"- 最新节点：{latest.get('node_time')} {latest.get('location')} {latest.get('description')}")
        return "\n".join(lines)

    def _format_after_sales(self, data: dict) -> str:
        items = data.get("list", []) if isinstance(data, dict) else []
        if not items:
            return "您目前暂无售后申请记录。"
        lines = [f"您最近的 {len(items)} 条售后申请："]
        for item in items:
            lines.append(
                f"- 售后单 **{item['after_sale_no']}**（订单 {item.get('order_no', '-')}）｜{item.get('type_label')}｜状态：{item.get('status_label')}｜退款：¥{item.get('refund_amount')}"
            )
        return "\n".join(lines)
