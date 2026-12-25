"""
物流跟踪 API
"""
import logging
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from sqlalchemy import text
from typing import Optional

from app.database import get_db
from app.models.order import Order
from app.api.auth import get_current_user, get_current_admin_user
from app.utils.response import success_response

logger = logging.getLogger(__name__)
router = APIRouter()


@router.get("/order/{order_id}")
def get_logistics_by_order(
    order_id: int,
    db: Session = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """根据订单ID获取物流信息（校验订单归属或管理员权限）"""
    order = db.query(Order).filter(Order.id == order_id).first()
    if not order:
        raise HTTPException(status_code=404, detail="订单不存在")
    if current_user["role"] != "admin" and order.user_id != current_user["user_id"]:
        raise HTTPException(status_code=403, detail="无权查看该订单的物流信息")

    try:
        result = db.execute(text("""
            SELECT id, order_id, logistics_company, tracking_number, status, estimated_delivery, created_at
            FROM logistics_tracking
            WHERE order_id = :order_id
        """), {"order_id": order_id})
        logistics = result.fetchone()

        if not logistics:
            raise HTTPException(status_code=404, detail="物流信息不存在")

        result = db.execute(text("""
            SELECT id, node_time, location, description, status
            FROM logistics_nodes
            WHERE logistics_id = :id
            ORDER BY node_time ASC
        """), {"id": logistics[0]})
        nodes = result.fetchall()

        data = {
            "logistics": {
                "id": logistics[0], "order_id": logistics[1],
                "logistics_company": logistics[2], "tracking_number": logistics[3],
                "status": logistics[4],
                "estimated_delivery": logistics[5].strftime("%Y-%m-%d") if logistics[5] else None,
                "created_at": logistics[6].strftime("%Y-%m-%d %H:%M:%S") if logistics[6] else None
            },
            "nodes": [
                {
                    "id": n[0],
                    "node_time": n[1].strftime("%Y-%m-%d %H:%M:%S") if n[1] else None,
                    "location": n[2], "description": n[3], "status": n[4]
                }
                for n in nodes
            ]
        }

        return success_response(data=data)
    except HTTPException:
        raise
    except Exception:
        logger.exception("物流查询失败")
        raise HTTPException(status_code=500, detail="查询失败，请稍后重试")


@router.get("/list")
def get_logistics_list(
    page: int = Query(1, ge=1),
    page_size: int = Query(10, ge=1, le=100),
    status: Optional[str] = Query(None),
    logistics_company: Optional[str] = Query(None),
    db: Session = Depends(get_db),
    current_user: dict = Depends(get_current_admin_user)
):
    """获取物流列表"""
    try:
        query_str = """
            SELECT lt.id, lt.order_id, o.order_no, lt.logistics_company, lt.tracking_number,
                lt.status, lt.estimated_delivery, lt.created_at, COUNT(ln.id) as node_count
            FROM logistics_tracking lt
            LEFT JOIN orders o ON lt.order_id = o.id
            LEFT JOIN logistics_nodes ln ON lt.id = ln.logistics_id
            WHERE 1=1
        """
        params = {}

        if status:
            query_str += " AND lt.status = :status"
            params['status'] = status
        if logistics_company:
            query_str += " AND lt.logistics_company = :logistics_company"
            params['logistics_company'] = logistics_company

        query_str += " GROUP BY lt.id ORDER BY lt.created_at DESC"

        result = db.execute(text(query_str), params)
        all_logistics = result.fetchall()

        total = len(all_logistics)
        start = (page - 1) * page_size
        end = start + page_size
        logistics = all_logistics[start:end]

        data = {
            "list": [
                {
                    "id": l[0], "order_id": l[1], "order_no": l[2],
                    "logistics_company": l[3], "tracking_number": l[4],
                    "status": l[5],
                    "estimated_delivery": l[6].strftime("%Y-%m-%d") if l[6] else None,
                    "created_at": l[7].strftime("%Y-%m-%d %H:%M:%S") if l[7] else None,
                    "node_count": l[8]
                }
                for l in logistics
            ],
            "total": total, "page": page, "page_size": page_size
        }

        return success_response(data=data)
    except HTTPException:
        raise
    except Exception:
        logger.exception("物流查询失败")
        raise HTTPException(status_code=500, detail="查询失败，请稍后重试")


@router.get("/stats/overview")
def get_logistics_stats(
    db: Session = Depends(get_db),
    current_user: dict = Depends(get_current_admin_user)
):
    """获取物流统计"""
    try:
        result = db.execute(text("""
            SELECT
                COUNT(*) as total,
                SUM(CASE WHEN status = 'delivered' THEN 1 ELSE 0 END) as delivered,
                SUM(CASE WHEN status = 'in_transit' THEN 1 ELSE 0 END) as in_transit,
                SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) as pending,
                COUNT(DISTINCT logistics_company) as company_count
            FROM logistics_tracking
        """))
        stats = result.fetchone()

        data = {
            "total": stats[0], "delivered": stats[1], "in_transit": stats[2],
            "pending": stats[3], "company_count": stats[4]
        }

        return success_response(data=data)
    except HTTPException:
        raise
    except Exception:
        logger.exception("物流查询失败")
        raise HTTPException(status_code=500, detail="查询失败，请稍后重试")
