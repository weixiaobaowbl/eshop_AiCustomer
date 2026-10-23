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
from app.utils.response import success_response

router = APIRouter()


@router.get("/statistics")
def get_statistics(db: Session = Depends(get_db)):
    """
    获取首页统计数据
    """
    # 商品总数
    product_count = db.query(func.count(Product.id)).scalar()

    # 订单总数
    order_count = db.query(func.count(Order.id)).scalar()

    # 用户总数
    user_count = db.query(func.count(User.id)).scalar()

    # Agent 数量（暂时硬编码，后续会实现）
    agent_count = 3

    return success_response(data={
        "product_count": product_count,
        "order_count": order_count,
        "user_count": user_count,
        "agent_count": agent_count
    })
