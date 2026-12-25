"""
售后管理 API
"""
from decimal import Decimal
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import func
from sqlalchemy.orm import Session
from datetime import datetime
from app.database import get_db
from app.models.after_sale import AfterSale
from app.models.order import Order, OrderItem
from app.models.payment import Payment
from app.api.auth import get_current_user, get_current_admin_user
from app.utils.response import success_response
from pydantic import BaseModel, Field
from typing import Optional, List
import uuid
import time

router = APIRouter()

ACTIVE_AFTER_SALE_EXCLUDED = ("rejected", "cancelled")


def _get_paid_cap(db: Session, order: Order) -> Decimal:
    payment = db.query(Payment).filter(
        Payment.order_id == order.id,
        Payment.status.in_(["success", "refunded"]),
    ).order_by(Payment.created_at.desc()).first()
    return Decimal(str(payment.amount)) if payment else Decimal(str(order.total_amount))


def _get_committed_refund(db: Session, order_id: int) -> Decimal:
    total = db.query(func.coalesce(func.sum(AfterSale.refund_amount), 0)).filter(
        AfterSale.order_id == order_id,
        AfterSale.type == "return_refund",
        AfterSale.status.notin_(ACTIVE_AFTER_SALE_EXCLUDED),
    ).scalar()
    return Decimal(str(total or 0))


def _validate_after_sale_duplicate(db: Session, order_id: int, order_item_id: Optional[int]):
    if order_item_id is None:
        existing = db.query(AfterSale).filter(
            AfterSale.order_id == order_id,
            AfterSale.status.notin_(ACTIVE_AFTER_SALE_EXCLUDED),
        ).first()
        if existing:
            raise HTTPException(status_code=400, detail="该订单已有进行中或已完成的售后申请")
        return

    existing_whole = db.query(AfterSale).filter(
        AfterSale.order_id == order_id,
        AfterSale.order_item_id.is_(None),
        AfterSale.status.notin_(ACTIVE_AFTER_SALE_EXCLUDED),
    ).first()
    if existing_whole:
        raise HTTPException(status_code=400, detail="该订单已存在整单售后申请")

    existing_item = db.query(AfterSale).filter(
        AfterSale.order_item_id == order_item_id,
        AfterSale.status.notin_(ACTIVE_AFTER_SALE_EXCLUDED),
    ).first()
    if existing_item:
        raise HTTPException(status_code=400, detail="该商品已有售后申请")


def _resolve_refund_amount(
    db: Session,
    order: Order,
    order_item: Optional[OrderItem],
    requested_amount: Optional[float],
) -> Decimal:
    paid_cap = _get_paid_cap(db, order)
    remaining_order = max(Decimal("0"), paid_cap - _get_committed_refund(db, order.id))
    max_refundable = (
        min(Decimal(str(order_item.subtotal)), remaining_order)
        if order_item is not None
        else remaining_order
    )
    if max_refundable <= 0:
        raise HTTPException(status_code=400, detail="该订单已无可退金额")

    amount = max_refundable if requested_amount is None else Decimal(str(requested_amount))
    if amount <= 0:
        raise HTTPException(status_code=400, detail="退款金额必须大于 0")
    if amount > max_refundable:
        raise HTTPException(
            status_code=400,
            detail=f"退款金额不能超过可退上限 ¥{max_refundable:.2f}",
        )
    return amount


def generate_after_sale_no():
    """生成售后单号"""
    timestamp = int(time.time() * 1000)
    random_str = uuid.uuid4().hex[:6].upper()
    return f"AS{timestamp}{random_str}"


# 请求模型
class AfterSaleApply(BaseModel):
    order_id: int
    order_item_id: Optional[int] = None
    type: str = Field(..., pattern="^(return_refund|exchange)$")
    reason: str = Field(..., min_length=1, max_length=200)
    description: Optional[str] = None
    images: Optional[List[str]] = None
    refund_amount: Optional[float] = Field(None, ge=0)


class AfterSaleProcess(BaseModel):
    action: str = Field(..., pattern="^(approve|reject)$")
    admin_remark: Optional[str] = None


# ==================== 用户 API ====================

@router.post("/apply")
def apply_after_sale(
    request: AfterSaleApply,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """申请售后（校验归属、防重复申请、限制退款上限）"""
    order = db.query(Order).filter(Order.id == request.order_id).with_for_update().first()
    if not order:
        raise HTTPException(status_code=404, detail="订单不存在")

    if order.user_id != current_user["user_id"]:
        raise HTTPException(status_code=403, detail="无权操作此订单")

    allowed_statuses = ["paid", "shipped", "delivered", "completed"]
    if order.status not in allowed_statuses:
        raise HTTPException(
            status_code=400,
            detail=f"订单状态为{order.status}，不允许申请售后"
        )

    order_item = None
    if request.order_item_id:
        order_item = db.query(OrderItem).filter(
            OrderItem.id == request.order_item_id,
            OrderItem.order_id == request.order_id
        ).first()
        if not order_item:
            raise HTTPException(status_code=404, detail="订单项不存在")

    _validate_after_sale_duplicate(db, order.id, request.order_item_id)

    refund_amount = Decimal("0")
    if request.type == "return_refund":
        refund_amount = _resolve_refund_amount(db, order, order_item, request.refund_amount)

    after_sale = AfterSale(
        after_sale_no=generate_after_sale_no(),
        order_id=request.order_id,
        order_item_id=request.order_item_id,
        user_id=current_user["user_id"],
        type=request.type,
        reason=request.reason,
        description=request.description,
        images=request.images,
        refund_amount=refund_amount,
        status="pending"
    )

    db.add(after_sale)
    db.commit()
    db.refresh(after_sale)

    return success_response(data={
        "id": after_sale.id,
        "after_sale_no": after_sale.after_sale_no,
        "type": after_sale.type,
        "status": after_sale.status,
        "refund_amount": float(after_sale.refund_amount)
    }, message="售后申请提交成功")


@router.get("/list")
def get_after_sales(
    page: int = 1,
    pageSize: int = 10,
    type: Optional[str] = None,
    status_filter: Optional[str] = None,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    获取售后列表（用户看自己的，管理员看所有）
    """
    query = db.query(AfterSale)

    # 普通用户只能看自己的
    if current_user["role"] != "admin":
        query = query.filter(AfterSale.user_id == current_user["user_id"])

    if type:
        query = query.filter(AfterSale.type == type)

    if status_filter:
        query = query.filter(AfterSale.status == status_filter)

    total = query.count()
    offset = (page - 1) * pageSize
    after_sales = query.order_by(AfterSale.created_at.desc()).offset(offset).limit(pageSize).all()

    type_labels = {"return_refund": "退货退款", "exchange": "换货"}
    status_labels = {
        "pending": "待处理",
        "processing": "处理中",
        "approved": "已通过",
        "rejected": "已拒绝",
        "completed": "已完成",
        "cancelled": "已取消"
    }

    result_list = []
    for a in after_sales:
        order = db.query(Order).filter(Order.id == a.order_id).first()
        result_list.append({
            "id": a.id,
            "after_sale_no": a.after_sale_no,
            "order_id": a.order_id,
            "order_no": order.order_no if order else "",
            "order_item_id": a.order_item_id,
            "user_id": a.user_id,
            "type": a.type,
            "type_label": type_labels.get(a.type, a.type),
            "reason": a.reason,
            "description": a.description,
            "images": a.images,
            "refund_amount": float(a.refund_amount),
            "status": a.status,
            "status_label": status_labels.get(a.status, a.status),
            "admin_remark": a.admin_remark,
            "applied_at": str(a.applied_at) if a.applied_at else None,
            "processed_at": str(a.processed_at) if a.processed_at else None,
            "completed_at": str(a.completed_at) if a.completed_at else None,
            "created_at": str(a.created_at)
        })

    return success_response(data={
        "list": result_list,
        "total": total,
        "page": page,
        "pageSize": pageSize
    })


@router.get("/{after_sale_id}")
def get_after_sale_detail(
    after_sale_id: int,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    获取售后详情
    """
    after_sale = db.query(AfterSale).filter(AfterSale.id == after_sale_id).first()
    if not after_sale:
        raise HTTPException(status_code=404, detail="售后记录不存在")

    # 普通用户只能看自己的
    if current_user["role"] != "admin" and after_sale.user_id != current_user["user_id"]:
        raise HTTPException(status_code=403, detail="无权查看此售后记录")

    # 获取订单信息
    order = db.query(Order).filter(Order.id == after_sale.order_id).first()

    # 获取订单项信息
    order_item = None
    if after_sale.order_item_id:
        order_item = db.query(OrderItem).filter(OrderItem.id == after_sale.order_item_id).first()

    type_labels = {"return_refund": "退货退款", "exchange": "换货"}
    status_labels = {
        "pending": "待处理",
        "processing": "处理中",
        "approved": "已通过",
        "rejected": "已拒绝",
        "completed": "已完成",
        "cancelled": "已取消"
    }

    return success_response(data={
        "id": after_sale.id,
        "after_sale_no": after_sale.after_sale_no,
        "order_id": after_sale.order_id,
        "order_no": order.order_no if order else "",
        "order_item_id": after_sale.order_item_id,
        "order_item": {
            "product_name": order_item.product_name,
            "price": float(order_item.price),
            "quantity": order_item.quantity,
            "subtotal": float(order_item.subtotal)
        } if order_item else None,
        "user_id": after_sale.user_id,
        "type": after_sale.type,
        "type_label": type_labels.get(after_sale.type, after_sale.type),
        "reason": after_sale.reason,
        "description": after_sale.description,
        "images": after_sale.images,
        "refund_amount": float(after_sale.refund_amount),
        "status": after_sale.status,
        "status_label": status_labels.get(after_sale.status, after_sale.status),
        "admin_remark": after_sale.admin_remark,
        "applied_at": str(after_sale.applied_at) if after_sale.applied_at else None,
        "processed_at": str(after_sale.processed_at) if after_sale.processed_at else None,
        "completed_at": str(after_sale.completed_at) if after_sale.completed_at else None,
        "created_at": str(after_sale.created_at)
    })


@router.post("/{after_sale_id}/cancel")
def cancel_after_sale(
    after_sale_id: int,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    取消售后申请（用户）
    """
    after_sale = db.query(AfterSale).filter(AfterSale.id == after_sale_id).first()
    if not after_sale:
        raise HTTPException(status_code=404, detail="售后记录不存在")

    if after_sale.user_id != current_user["user_id"]:
        raise HTTPException(status_code=403, detail="无权取消此售后申请")

    if after_sale.status != "pending":
        raise HTTPException(status_code=400, detail="只能取消待处理状态的售后申请")

    after_sale.status = "cancelled"
    db.commit()

    return success_response(message="售后申请已取消")


# ==================== 管理员 API ====================

@router.put("/{after_sale_id}/process")
def process_after_sale(
    after_sale_id: int,
    request: AfterSaleProcess,
    current_user: dict = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """处理售后（管理员审批/拒绝，审批时校验累计退款不超实付金额）"""
    after_sale = db.query(AfterSale).filter(AfterSale.id == after_sale_id).with_for_update().first()
    if not after_sale:
        raise HTTPException(status_code=404, detail="售后记录不存在")

    if after_sale.status not in ["pending", "processing"]:
        raise HTTPException(status_code=400, detail="当前状态不允许处理")

    if request.action == "approve" and after_sale.type == "return_refund":
        payment = db.query(Payment).filter(
            Payment.order_id == after_sale.order_id,
            Payment.status.in_(["success", "refunded"]),
        ).with_for_update().first()
        if payment:
            new_refund = Decimal(str(payment.refund_amount or 0)) + Decimal(str(after_sale.refund_amount or 0))
            if new_refund > Decimal(str(payment.amount)):
                raise HTTPException(status_code=400, detail="累计退款金额超过订单实付金额")
            payment.refund_amount = new_refund

    after_sale.admin_remark = request.admin_remark
    after_sale.processed_at = datetime.now()
    after_sale.status = "approved" if request.action == "approve" else "rejected"

    db.commit()
    db.refresh(after_sale)

    return success_response(data={
        "id": after_sale.id,
        "status": after_sale.status,
        "admin_remark": after_sale.admin_remark
    }, message="处理成功")


@router.put("/{after_sale_id}/complete")
def complete_after_sale(
    after_sale_id: int,
    current_user: dict = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """完成售后（管理员确认执行，仅在整单退完时将订单/支付置为已退款）"""
    after_sale = db.query(AfterSale).filter(AfterSale.id == after_sale_id).with_for_update().first()
    if not after_sale:
        raise HTTPException(status_code=404, detail="售后记录不存在")

    if after_sale.status != "approved":
        raise HTTPException(status_code=400, detail="只有已通过的售后才能完成")

    after_sale.status = "completed"
    after_sale.completed_at = datetime.now()

    if after_sale.type == "return_refund":
        order = db.query(Order).filter(Order.id == after_sale.order_id).with_for_update().first()
        payment = db.query(Payment).filter(
            Payment.order_id == after_sale.order_id,
            Payment.status.in_(["success", "refunded"]),
        ).with_for_update().first()

        is_full_refund = _is_order_fully_refunded(db, order, after_sale, payment)
        if payment and Decimal(str(payment.refund_amount or 0)) >= Decimal(str(payment.amount)):
            payment.status = "refunded"
        if order and is_full_refund:
            order.status = "refunded"

    db.commit()

    return success_response(message="售后已完成")


def _is_order_fully_refunded(
    db: Session,
    order: Optional[Order],
    current_after_sale: AfterSale,
    payment: Optional[Payment],
) -> bool:
    """判断本次售后完成后整单是否已全部退款"""
    if not order:
        return False
    if current_after_sale.order_item_id is None:
        return True
    if payment and Decimal(str(payment.refund_amount or 0)) >= Decimal(str(payment.amount)):
        return True

    total_items = db.query(func.count(OrderItem.id)).filter(OrderItem.order_id == order.id).scalar() or 0
    refunded_items = db.query(func.count(func.distinct(AfterSale.order_item_id))).filter(
        AfterSale.order_id == order.id,
        AfterSale.type == "return_refund",
        AfterSale.status == "completed",
        AfterSale.order_item_id.isnot(None),
    ).scalar() or 0
    return total_items > 0 and refunded_items >= total_items
