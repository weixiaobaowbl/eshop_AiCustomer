"""
支付管理 API
"""
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from app.database import get_db
from app.models.payment import Payment
from app.models.order import Order
from app.api.auth import get_current_user
from app.utils.response import success_response
from pydantic import BaseModel, Field
from typing import Optional
import uuid
import time
import random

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


def generate_payment_no():
    """生成支付流水号"""
    timestamp = int(time.time() * 1000)
    random_str = uuid.uuid4().hex[:6].upper()
    return f"PAY{timestamp}{random_str}"


def generate_transaction_id(method: str):
    """生成模拟第三方交易号"""
    prefix_map = {
        "wechat": "WX",
        "alipay": "ZFB",
        "bank_card": "BK"
    }
    prefix = prefix_map.get(method, "TX")
    random_num = "".join([str(random.randint(0, 9)) for _ in range(16)])
    return f"{prefix}{random_num}"


# 请求模型
class PaymentCreate(BaseModel):
    order_id: int
    payment_method: str = Field(..., pattern="^(wechat|alipay|bank_card)$")


# ==================== 用户 API ====================

@router.post("/create")
def create_payment(
    request: PaymentCreate,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    创建支付记录
    """
    # 检查订单是否存在
    order = db.query(Order).filter(Order.id == request.order_id).first()
    if not order:
        raise HTTPException(status_code=404, detail="订单不存在")

    # 检查是否为自己的订单
    if order.user_id != current_user["user_id"]:
        raise HTTPException(status_code=403, detail="无权操作此订单")

    # 检查订单状态
    if order.status != "pending_payment":
        raise HTTPException(status_code=400, detail="订单状态不允许支付")

    # 检查是否已有待支付的支付记录
    existing_payment = db.query(Payment).filter(
        Payment.order_id == request.order_id,
        Payment.status == "pending"
    ).first()
    if existing_payment:
        return success_response(data={
            "id": existing_payment.id,
            "payment_no": existing_payment.payment_no,
            "order_id": existing_payment.order_id,
            "amount": float(existing_payment.amount),
            "payment_method": existing_payment.payment_method,
            "status": existing_payment.status,
            "transaction_id": existing_payment.transaction_id
        }, message="已有待支付记录，请直接确认支付")

    # 创建支付记录
    payment = Payment(
        payment_no=generate_payment_no(),
        order_id=request.order_id,
        user_id=current_user["user_id"],
        amount=order.total_amount,
        payment_method=request.payment_method,
        status="pending",
        transaction_id=generate_transaction_id(request.payment_method)
    )

    db.add(payment)
    db.commit()
    db.refresh(payment)

    return success_response(data={
        "id": payment.id,
        "payment_no": payment.payment_no,
        "order_id": payment.order_id,
        "amount": float(payment.amount),
        "payment_method": payment.payment_method,
        "status": payment.status,
        "transaction_id": payment.transaction_id
    }, message="支付记录创建成功")


@router.post("/{payment_id}/confirm")
def confirm_payment(
    payment_id: int,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    确认支付（模拟即时到账）
    """
    # 检查支付记录是否存在
    payment = db.query(Payment).filter(Payment.id == payment_id).first()
    if not payment:
        raise HTTPException(status_code=404, detail="支付记录不存在")

    # 检查是否为自己的支付
    if payment.user_id != current_user["user_id"]:
        raise HTTPException(status_code=403, detail="无权操作此支付记录")

    # 检查支付状态
    if payment.status != "pending":
        raise HTTPException(status_code=400, detail="支付记录状态不允许确认")

    # 更新支付记录状态
    from datetime import datetime
    payment.status = "success"
    payment.paid_at = datetime.now()

    # 同步更新订单状态
    order = db.query(Order).filter(Order.id == payment.order_id).first()
    if order:
        order.status = "paid"
        order.paid_at = datetime.now()
        order.payment_method = payment.payment_method

    db.commit()
    db.refresh(payment)

    return success_response(data={
        "id": payment.id,
        "payment_no": payment.payment_no,
        "status": payment.status,
        "paid_at": str(payment.paid_at),
        "amount": float(payment.amount),
        "payment_method": payment.payment_method
    }, message="支付成功")


@router.get("/order/{order_id}")
def get_payment_by_order(
    order_id: int,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    查询订单支付记录
    """
    # 检查订单是否存在
    order = db.query(Order).filter(Order.id == order_id).first()
    if not order:
        raise HTTPException(status_code=404, detail="订单不存在")

    # 检查是否有权查看（用户看自己的，管理员看所有）
    from app.models.user import User
    user = db.query(User).filter(User.id == current_user["user_id"]).first()
    if user.role != "admin" and order.user_id != current_user["user_id"]:
        raise HTTPException(status_code=403, detail="无权查看此订单的支付信息")

    # 获取支付记录（取最新一条）
    payment = db.query(Payment).filter(
        Payment.order_id == order_id
    ).order_by(Payment.created_at.desc()).first()

    if not payment:
        raise HTTPException(status_code=404, detail="暂无支付记录")

    return success_response(data={
        "id": payment.id,
        "payment_no": payment.payment_no,
        "order_id": payment.order_id,
        "amount": float(payment.amount),
        "payment_method": payment.payment_method,
        "status": payment.status,
        "transaction_id": payment.transaction_id,
        "paid_at": str(payment.paid_at) if payment.paid_at else None,
        "refund_amount": float(payment.refund_amount),
        "remark": payment.remark,
        "created_at": str(payment.created_at)
    })


# ==================== 管理员 API ====================

@router.get("/list")
def get_payments(
    page: int = 1,
    pageSize: int = 10,
    status: Optional[str] = None,
    payment_method: Optional[str] = None,
    current_user: dict = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """
    获取支付列表（管理员）
    """
    query = db.query(Payment)

    if status:
        query = query.filter(Payment.status == status)

    if payment_method:
        query = query.filter(Payment.payment_method == payment_method)

    total = query.count()
    offset = (page - 1) * pageSize
    payments = query.order_by(Payment.created_at.desc()).offset(offset).limit(pageSize).all()

    payment_list = []
    for p in payments:
        # 获取订单号
        order = db.query(Order).filter(Order.id == p.order_id).first()
        payment_list.append({
            "id": p.id,
            "payment_no": p.payment_no,
            "order_id": p.order_id,
            "order_no": order.order_no if order else "",
            "user_id": p.user_id,
            "amount": float(p.amount),
            "payment_method": p.payment_method,
            "status": p.status,
            "transaction_id": p.transaction_id,
            "paid_at": str(p.paid_at) if p.paid_at else None,
            "refund_amount": float(p.refund_amount),
            "created_at": str(p.created_at)
        })

    method_labels = {"wechat": "微信支付", "alipay": "支付宝", "bank_card": "银行卡"}
    status_labels = {"pending": "待支付", "success": "成功", "failed": "失败", "refunded": "已退款"}
    for item in payment_list:
        item["payment_method_label"] = method_labels.get(item["payment_method"], item["payment_method"])
        item["status_label"] = status_labels.get(item["status"], item["status"])

    return success_response(data={
        "list": payment_list,
        "total": total,
        "page": page,
        "pageSize": pageSize
    })
