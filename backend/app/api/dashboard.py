"""
统计数据 API
"""
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from sqlalchemy import func
from app.database import get_db
from app.models.product import Product
from app.models.order import Order
from app.models.user import User
from app.api.auth import get_current_admin_user
from app.utils.response import success_response

router = APIRouter()


@router.get("/statistics")
def get_statistics(
    current_user: dict = Depends(get_current_admin_user),
    db: Session = Depends(get_db),
):
    """
    获取管理后台首页统计数据（管理员）
    """
    product_count = db.query(func.count(Product.id)).scalar()
    order_count = db.query(func.count(Order.id)).scalar()
    user_count = db.query(func.count(User.id)).scalar()
    # 售前、售后、技术支持、数据分析 4 个 Agent
    agent_count = 4

    return success_response(data={
        "product_count": product_count,
        "order_count": order_count,
        "user_count": user_count,
        "agent_count": agent_count
    })
