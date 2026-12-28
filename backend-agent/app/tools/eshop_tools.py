"""
电商平台 API 与技术诊断工具集（支持 LangChain Function Calling 与本地规则调度）
"""
from typing import Any, Dict, Optional
import httpx
from pydantic import BaseModel, Field

from app.config import settings
from app.core.rag_engine import rag_engine
from app.core.tool_registry import ToolDefinition, tool_registry


# ==================== 工具入参 Pydantic Schema ====================


class SearchProductsArgs(BaseModel):
    query: Optional[str] = Field(None, description="商品名称或品类搜索关键词，例如 行车记录仪、流媒体、降压线、S3")
    category_id: Optional[int] = Field(None, description="商品分类 ID")
    min_price: Optional[float] = Field(None, description="最低价格（元）")
    max_price: Optional[float] = Field(None, description="最高价格（元）")
    limit: int = Field(6, ge=1, le=20, description="最多返回商品条数")


class GetProductDetailArgs(BaseModel):
    product_id: int = Field(..., ge=1, description="商品 ID")


class QueryOrdersArgs(BaseModel):
    order_no: Optional[str] = Field(None, description="精确订单号，例如 ORD202401010001")
    status: Optional[str] = Field(None, description="订单状态筛选：pending_payment/paid/shipped/delivered/completed/cancelled")
    limit: int = Field(10, ge=1, le=50, description="最多返回订单条数")


class GetOrderDetailArgs(BaseModel):
    order_id: int = Field(..., ge=1, description="订单 ID")


class QueryLogisticsArgs(BaseModel):
    order_id: Optional[int] = Field(None, ge=1, description="订单 ID（与 order_no 二选一）")
    order_no: Optional[str] = Field(None, description="订单号（与 order_id 二选一）")


class ApplyAfterSaleArgs(BaseModel):
    order_id: Optional[int] = Field(None, ge=1, description="订单 ID（与 order_no 二选一）")
    order_no: Optional[str] = Field(None, description="订单号（与 order_id 二选一）")
    order_item_id: Optional[int] = Field(None, ge=1, description="指定商品订单项 ID（可选，留空为整单售后）")
    after_sale_type: str = Field("return_refund", description="售后类型：return_refund（退货退款）或 exchange（换货）")
    reason: str = Field("用户申请退换货", description="退换货原因")
    description: Optional[str] = Field(None, description="补充问题描述")
    refund_amount: Optional[float] = Field(None, gt=0, description="退款金额（留空由后端按可退上限自动计算）")


class GetAfterSalesArgs(BaseModel):
    status_filter: Optional[str] = Field(None, description="售后状态筛选")
    limit: int = Field(10, ge=1, le=50, description="最多返回条数")


class DiagnoseFaultArgs(BaseModel):
    symptom: str = Field(..., description="设备症状描述或完整报错信息")
    error_code: Optional[str] = Field(None, description="错误码编号，例如 123")


# ==================== 电商平台 HTTP 客户端封装 ====================


async def _eshop_request(
    method: str,
    path: str,
    token: Optional[str] = None,
    params: Optional[Dict[str, Any]] = None,
    json_body: Optional[Dict[str, Any]] = None,
) -> Any:
    url = f"{settings.ESHOP_API_BASE_URL.rstrip('/')}{path}"
    headers: Dict[str, str] = {}
    if token:
        headers["Authorization"] = f"Bearer {token}"

    async with httpx.AsyncClient(timeout=10.0) as client:
        resp = await client.request(method, url, params=params, json=json_body, headers=headers)

    if resp.status_code == 401:
        raise RuntimeError("电商平台接口鉴权失败，请确认用户已登录")
    if resp.status_code >= 400:
        detail = _extract_error_detail(resp)
        raise RuntimeError(f"电商平台接口返回 {resp.status_code}: {detail}")

    body = resp.json()
    if isinstance(body, dict) and "data" in body:
        if body.get("code", 200) != 200:
            raise RuntimeError(body.get("message", "电商平台业务调用失败"))
        return body["data"]
    return body


def _extract_error_detail(resp: httpx.Response) -> str:
    try:
        payload = resp.json()
        return payload.get("detail") or payload.get("message") or resp.text
    except Exception:
        return resp.text


# ==================== 工具实现 ====================


async def search_products(
    token: Optional[str] = None,
    query: Optional[str] = None,
    category_id: Optional[int] = None,
    min_price: Optional[float] = None,
    max_price: Optional[float] = None,
    limit: int = 6,
) -> dict:
    params: Dict[str, Any] = {"page": 1, "pageSize": 30}
    if query:
        params["search"] = query
    if category_id is not None:
        params["category_id"] = category_id

    data = await _eshop_request("GET", "/api/products/list", token=token, params=params)
    items = data.get("list", []) if isinstance(data, dict) else []

    filtered = []
    for item in items:
        price = float(item.get("price", 0))
        if min_price is not None and price < min_price:
            continue
        if max_price is not None and price > max_price:
            continue
        filtered.append(item)

    return {"items": filtered[:limit], "total": len(filtered)}


async def get_product_detail(token: Optional[str] = None, product_id: int = 0) -> dict:
    return await _eshop_request("GET", f"/api/products/{product_id}", token=token)


async def query_orders(
    token: Optional[str] = None,
    order_no: Optional[str] = None,
    status: Optional[str] = None,
    limit: int = 10,
) -> dict:
    params: Dict[str, Any] = {"page": 1, "pageSize": 50}
    if status:
        params["status"] = status

    data = await _eshop_request("GET", "/api/orders/orders/list", token=token, params=params)
    orders = data.get("list", []) if isinstance(data, dict) else []

    if order_no:
        target = order_no.strip().upper()
        matched = [o for o in orders if str(o.get("order_no", "")).upper() == target]
        return {"items": matched, "total": len(matched), "matched_order_no": target}

    return {"items": orders[:limit], "total": data.get("total", len(orders))}


async def get_order_detail(token: Optional[str] = None, order_id: int = 0) -> dict:
    return await _eshop_request("GET", f"/api/orders/orders/{order_id}", token=token)


async def query_logistics(
    token: Optional[str] = None,
    order_id: Optional[int] = None,
    order_no: Optional[str] = None,
) -> dict:
    resolved_id = order_id
    if resolved_id is None and order_no:
        found = await query_orders(token=token, order_no=order_no)
        if not found["items"]:
            raise RuntimeError(f"未找到订单号 {order_no} 的物流信息")
        resolved_id = found["items"][0]["id"]
    if resolved_id is None:
        raise RuntimeError("请提供订单 ID 或订单号以查询物流轨迹")
    return await _eshop_request("GET", f"/api/logistics/order/{resolved_id}", token=token)


async def apply_after_sale(
    token: Optional[str] = None,
    order_id: Optional[int] = None,
    order_no: Optional[str] = None,
    order_item_id: Optional[int] = None,
    after_sale_type: str = "return_refund",
    reason: str = "用户申请退换货",
    description: Optional[str] = None,
    refund_amount: Optional[float] = None,
) -> dict:
    resolved_order_id = order_id
    order_total: Optional[float] = None

    if resolved_order_id is None and order_no:
        found = await query_orders(token=token, order_no=order_no)
        if not found["items"]:
            raise RuntimeError(f"未找到订单号 {order_no}")
        order_obj = found["items"][0]
        resolved_order_id = order_obj["id"]
        order_total = float(order_obj.get("total_amount", 0))

    if resolved_order_id is None:
        raise RuntimeError("请提供有效的订单 ID 或订单号")

    # 限制 LLM 传入金额不得超过订单总额；留空时由后端按实付金额自动计算
    if refund_amount is not None:
        if order_total is None:
            detail = await get_order_detail(token=token, order_id=resolved_order_id)
            order_total = float(detail.get("total_amount", 0))
        if refund_amount <= 0 or refund_amount > order_total:
            raise RuntimeError(f"退款金额必须在 (0, {order_total:.2f}] 范围内")

    payload: Dict[str, Any] = {
        "order_id": resolved_order_id,
        "type": after_sale_type,
        "reason": reason,
        "description": description or reason,
    }
    if order_item_id is not None:
        payload["order_item_id"] = order_item_id
    if after_sale_type == "return_refund" and refund_amount is not None:
        payload["refund_amount"] = refund_amount

    return await _eshop_request("POST", "/api/after-sales/apply", token=token, json_body=payload)


async def get_after_sales(
    token: Optional[str] = None,
    status_filter: Optional[str] = None,
    limit: int = 10,
) -> dict:
    params: Dict[str, Any] = {"page": 1, "pageSize": limit}
    if status_filter:
        params["status_filter"] = status_filter
    return await _eshop_request("GET", "/api/after-sales/list", token=token, params=params)


async def diagnose_fault(
    token: Optional[str] = None,
    symptom: str = "",
    error_code: Optional[str] = None,
) -> dict:
    query = f"错误码 {error_code} {symptom}".strip() if error_code else symptom
    hits = rag_engine.search(
        query=query,
        knowledge_base_id="technical",
        top_k=3,
        threshold=0.2,
    )
    return {
        "error_code": error_code,
        "symptom": symptom,
        "matched_count": len(hits),
        "solutions": [
            {
                "document": h["document_name"],
                "score": h["score"],
                "content": h["content"][:500],
            }
            for h in hits
        ],
    }


def register_eshop_tools():
    tools = [
        ToolDefinition(
            name="search_products",
            description="搜索商城在售商品，支持关键词、分类和价格区间筛选",
            parameters={
                "query": "搜索关键词（可选）",
                "category_id": "分类 ID（可选）",
                "min_price": "最低价格（可选）",
                "max_price": "最高价格（可选）",
            },
            handler=search_products,
            args_schema=SearchProductsArgs,
            agents=["presales"],
        ),
        ToolDefinition(
            name="get_product_detail",
            description="根据商品 ID 获取商品价格、库存和规格详情",
            parameters={"product_id": "商品 ID（必填）"},
            handler=get_product_detail,
            args_schema=GetProductDetailArgs,
            agents=["presales"],
        ),
        ToolDefinition(
            name="query_orders",
            description="查询当前用户的订单列表，或按订单号/状态精确查找订单",
            parameters={"order_no": "订单号（可选）", "status": "订单状态（可选）"},
            handler=query_orders,
            args_schema=QueryOrdersArgs,
            agents=["aftersales"],
        ),
        ToolDefinition(
            name="get_order_detail",
            description="根据订单 ID 查询订单商品明细与收货信息",
            parameters={"order_id": "订单 ID（必填）"},
            handler=get_order_detail,
            args_schema=GetOrderDetailArgs,
            agents=["aftersales"],
        ),
        ToolDefinition(
            name="query_logistics",
            description="根据订单 ID 或订单号查询快递公司、运单号及实时物流节点轨迹",
            parameters={"order_id": "订单 ID（可选）", "order_no": "订单号（可选）"},
            handler=query_logistics,
            args_schema=QueryLogisticsArgs,
            agents=["aftersales"],
        ),
        ToolDefinition(
            name="apply_after_sale",
            description="为用户提交退货退款或换货售后申请",
            parameters={
                "order_id": "订单 ID（与 order_no 二选一）",
                "order_no": "订单号（与 order_id 二选一）",
                "after_sale_type": "return_refund 或 exchange",
                "reason": "售后原因",
            },
            handler=apply_after_sale,
            args_schema=ApplyAfterSaleArgs,
            agents=["aftersales"],
        ),
        ToolDefinition(
            name="get_after_sales",
            description="查询当前用户的售后申请进度列表",
            parameters={"status_filter": "售后状态筛选（可选）"},
            handler=get_after_sales,
            args_schema=GetAfterSalesArgs,
            agents=["aftersales"],
        ),
        ToolDefinition(
            name="diagnose_fault",
            description="根据设备错误码或故障症状在技术故障库中进行精准诊断并返回排查方案",
            parameters={"symptom": "故障描述（必填）", "error_code": "错误码编号（可选）"},
            handler=diagnose_fault,
            args_schema=DiagnoseFaultArgs,
            agents=["techsupport"],
        ),
    ]
    for item in tools:
        tool_registry.register(item)


register_eshop_tools()
