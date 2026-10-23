"""
售后管理 API
"""
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from datetime import datetime
from app.database import get_db
from app.models.after_sale import AfterSale
from app.models.order import Order, OrderItem
from app.models.payment import Payment
from app.api.auth import get_current_user
from app.utils.response import success_response
from pydantic import BaseModel, Field
from typing import Optional, List
import uuid
import time

router = APIRouter()


# 依赖注入：检查是否为管理员
def get_current_admin_user(
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """检查当前用户是否为管理员"""
    from app.models.user import User
    user = db.query(User).filter(User.id == current_user["user_id"]).first()
    if not user or user.role != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="需要管理员权限"
        )
    return current_user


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
    """
    申请售后
    """
    # 检查订单是否存在
    order = db.query(Order).filter(Order.id == request.order_id).first()
    if not order:
        raise HTTPException(status_code=404, detail="订单不存在")

    # 检查是否为自己的订单
    if order.user_id != current_user["user_id"]:
        raise HTTPException(status_code=403, detail="无权操作此订单")

    # 检查订单状态（已支付、已发货、已送达、已完成才能申请售后）
    allowed_statuses = ["paid", "shipped", "delivered", "completed"]
    if order.status not in allowed_statuses:
        raise HTTPException(
            status_code=400,
            detail=f"订单状态为{order.status}，不允许申请售后"
        )

    # 如果指定了订单项，检查是否存在
    if request.order_item_id:
        order_item = db.query(OrderItem).filter(
            OrderItem.id == request.order_item_id,
            OrderItem.order_id == request.order_id
        ).first()
        if not order_item:
            raise HTTPException(status_code=404, detail="订单项不存在")

        # 检查是否已有售后申请
        existing = db.query(AfterSale).filter(
            AfterSale.order_item_id == request.order_item_id,
            AfterSale.status.notin_(["rejected", "cancelled"])
        ).first()
        if existing:
            raise HTTPException(status_code=400, detail="该商品已有售后申请")

    # 退货退款需要填写退款金额
    if request.type == "return_refund" and not request.refund_amount:
        raise HTTPException(status_code=400, detail="退货退款需填写退款金额")

    # 创建售后记录
    after_sale = AfterSale(
        after_sale_no=generate_after_sale_no(),
        order_id=request.order_id,
        order_item_id=request.order_item_id,
        user_id=current_user["user_id"],
        type=request.type,
        reason=request.reason,
        description=request.description,
        images=request.images,
        refund_amount=request.refund_amount or 0,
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
    from app.models.user import User
    user = db.query(User).filter(User.id == current_user["user_id"]).first()

    query = db.query(AfterSale)

    # 普通用户只能看自己的
    if user.role != "admin":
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
    from app.models.user import User
    user = db.query(User).filter(User.id == current_user["user_id"]).first()

    after_sale = db.query(AfterSale).filter(AfterSale.id == after_sale_id).first()
    if not after_sale:
        raise HTTPException(status_code=404, detail="售后记录不存在")

    # 普通用户只能看自己的
    if user.role != "admin" and after_sale.user_id != current_user["user_id"]:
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
    """
    处理售后（管理员审批/拒绝）
    """
    after_sale = db.query(AfterSale).filter(AfterSale.id == after_sale_id).first()
    if not after_sale:
        raise HTTPException(status_code=404, detail="售后记录不存在")

    if after_sale.status not in ["pending", "processing"]:
        raise HTTPException(status_code=400, detail="当前状态不允许处理")

    after_sale.admin_remark = request.admin_remark
    after_sale.processed_at = datetime.now()

    if request.action == "approve":
        after_sale.status = "approved"

        # 如果是退货退款，更新支付记录的退款金额
        if after_sale.type == "return_refund":
            payment = db.query(Payment).filter(
                Payment.order_id == after_sale.order_id,
                Payment.status == "success"
            ).first()
            if payment:
                payment.refund_amount = (payment.refund_amount or 0) + after_sale.refund_amount

    elif request.action == "reject":
        after_sale.status = "rejected"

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
    """
    完成售后（管理员确认退款已执行）
    """
    after_sale = db.query(AfterSale).filter(AfterSale.id == after_sale_id).first()
    if not after_sale:
        raise HTTPException(status_code=404, detail="售后记录不存在")

    if after_sale.status != "approved":
        raise HTTPException(status_code=400, detail="只有已通过的售后才能完成")

    after_sale.status = "completed"
    after_sale.completed_at = datetime.now()

    # 如果是退货退款，更新订单状态
    if after_sale.type == "return_refund":
        order = db.query(Order).filter(Order.id == after_sale.order_id).first()
        if order:
            order.status = "refunded"

    db.commit()

    return success_response(message="售后已完成")
