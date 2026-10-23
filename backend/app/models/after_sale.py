"""
售后记录数据模型
"""
from sqlalchemy import Column, Integer, String, Text, DECIMAL, TIMESTAMP, ForeignKey, JSON
from sqlalchemy.sql import func
from app.database import Base


class AfterSale(Base):
    """售后记录表模型"""
    __tablename__ = "after_sales"

    id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    after_sale_no = Column(String(64), unique=True, nullable=False, comment="售后单号")
    order_id = Column(Integer, ForeignKey("orders.id"), nullable=False, comment="关联订单ID")
    order_item_id = Column(Integer, nullable=True, comment="关联订单项ID（可选）")
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, comment="申请用户ID")
    type = Column(String(30), nullable=False, comment="售后类型: return_refund(退货退款)/exchange(换货)")
    reason = Column(String(200), nullable=False, comment="售后原因")
    description = Column(Text, comment="详细描述")
    images = Column(JSON, comment="凭证图片URL列表")
    refund_amount = Column(DECIMAL(10, 2), default=0.00, comment="退款金额")
    status = Column(String(30), nullable=False, default="pending", comment="状态: pending/processing/approved/rejected/completed/cancelled")
    admin_remark = Column(String(500), comment="管理员处理备注")
    applied_at = Column(TIMESTAMP, server_default=func.now(), comment="申请时间")
    processed_at = Column(TIMESTAMP, comment="处理时间")
    completed_at = Column(TIMESTAMP, comment="完成时间")
    created_at = Column(TIMESTAMP, server_default=func.now())
    updated_at = Column(TIMESTAMP, server_default=func.now(), onupdate=func.now())
