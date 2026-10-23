"""
支付记录数据模型
"""
from sqlalchemy import Column, Integer, String, DECIMAL, TIMESTAMP, ForeignKey
from sqlalchemy.sql import func
from app.database import Base


class Payment(Base):
    """支付记录表模型"""
    __tablename__ = "payments"

    id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    payment_no = Column(String(64), unique=True, nullable=False, comment="支付流水号")
    order_id = Column(Integer, ForeignKey("orders.id"), nullable=False, comment="关联订单ID")
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, comment="支付用户ID")
    amount = Column(DECIMAL(10, 2), nullable=False, comment="支付金额")
    payment_method = Column(String(30), nullable=False, comment="支付方式: wechat/alipay/bank_card")
    status = Column(String(20), nullable=False, default="pending", comment="支付状态: pending/success/failed/refunded")
    transaction_id = Column(String(128), comment="模拟第三方交易号")
    paid_at = Column(TIMESTAMP, comment="支付成功时间")
    refund_amount = Column(DECIMAL(10, 2), default=0.00, comment="已退款金额")
    remark = Column(String(500), comment="备注")
    created_at = Column(TIMESTAMP, server_default=func.now())
    updated_at = Column(TIMESTAMP, server_default=func.now(), onupdate=func.now())
