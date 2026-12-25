"""
用户行为 API
"""
import logging
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from sqlalchemy import text
from typing import Optional

from app.database import get_db
from app.api.auth import get_current_admin_user
from app.utils.response import success_response

logger = logging.getLogger(__name__)
router = APIRouter()


# ============ 浏览记录 ============

@router.get("/browsing/list")
def get_browsing_history(
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    user_id: Optional[int] = Query(None),
    db: Session = Depends(get_db),
    current_user: dict = Depends(get_current_admin_user)
):
    """获取浏览记录"""
    try:
        query_str = """
            SELECT
                bh.id,
                bh.user_id,
                u.username as user_name,
                bh.product_id,
                p.name as product_name,
                p.price,
                bh.browsing_type,
                bh.source,
                bh.duration_seconds,
                bh.created_at
            FROM user_browsing_history bh
            LEFT JOIN users u ON bh.user_id = u.id
            LEFT JOIN products p ON bh.product_id = p.id
            WHERE 1=1
        """
        params = {}

        if user_id:
            query_str += " AND bh.user_id = :user_id"
            params['user_id'] = user_id

        query_str += " ORDER BY bh.created_at DESC"

        result = db.execute(text(query_str), params)
        all_records = result.fetchall()

        # 分页
        total = len(all_records)
        start = (page - 1) * page_size
        end = start + page_size
        records = all_records[start:end]

        data = {
            "list": [
                {
                    "id": r[0],
                    "user_id": r[1],
                    "user_name": r[2],
                    "product_id": r[3],
                    "product_name": r[4],
                    "price": float(r[5]) if r[5] else 0,
                    "browsing_type": r[6],
                    "source": r[7],
                    "duration_seconds": r[8],
                    "created_at": r[9].strftime("%Y-%m-%d %H:%M:%S") if r[9] else None
                }
                for r in records
            ],
            "total": total,
            "page": page,
            "page_size": page_size
        }

        return success_response(data=data)
    except HTTPException:
        raise
    except Exception:
        logger.exception("用户行为查询失败")
        raise HTTPException(status_code=500, detail="查询失败，请稍后重试")


# ============ 收藏记录 ============

@router.get("/favorites/list")
def get_favorites(
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    user_id: Optional[int] = Query(None),
    status: Optional[str] = Query("active"),
    db: Session = Depends(get_db),
    current_user: dict = Depends(get_current_admin_user)
):
    """获取收藏列表"""
    try:
        query_str = """
            SELECT
                uf.id,
                uf.user_id,
                u.username as user_name,
                uf.product_id,
                p.name as product_name,
                p.price,
                p.main_image,
                uf.status,
                uf.created_at
            FROM user_favorites uf
            LEFT JOIN users u ON uf.user_id = u.id
            LEFT JOIN products p ON uf.product_id = p.id
            WHERE 1=1
        """
        params = {}

        if user_id:
            query_str += " AND uf.user_id = :user_id"
            params['user_id'] = user_id
        if status:
            query_str += " AND uf.status = :status"
            params['status'] = status

        query_str += " ORDER BY uf.created_at DESC"

        result = db.execute(text(query_str), params)
        all_records = result.fetchall()

        # 分页
        total = len(all_records)
        start = (page - 1) * page_size
        end = start + page_size
        records = all_records[start:end]

        data = {
            "list": [
                {
                    "id": r[0],
                    "user_id": r[1],
                    "user_name": r[2],
                    "product_id": r[3],
                    "product_name": r[4],
                    "price": float(r[5]) if r[5] else 0,
                    "main_image": r[6],
                    "status": r[7],
                    "created_at": r[8].strftime("%Y-%m-%d %H:%M:%S") if r[8] else None
                }
                for r in records
            ],
            "total": total,
            "page": page,
            "page_size": page_size
        }

        return success_response(data=data)
    except HTTPException:
        raise
    except Exception:
        logger.exception("用户行为查询失败")
        raise HTTPException(status_code=500, detail="查询失败，请稍后重试")


# ============ 搜索历史 ============

@router.get("/search/list")
def get_search_history(
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    user_id: Optional[int] = Query(None),
    db: Session = Depends(get_db),
    current_user: dict = Depends(get_current_admin_user)
):
    """获取搜索历史"""
    try:
        query_str = """
            SELECT
                sh.id,
                sh.user_id,
                u.username as user_name,
                sh.search_keyword,
                sh.search_results_count,
                sh.created_at
            FROM user_search_history sh
            LEFT JOIN users u ON sh.user_id = u.id
            WHERE 1=1
        """
        params = {}

        if user_id:
            query_str += " AND sh.user_id = :user_id"
            params['user_id'] = user_id

        query_str += " ORDER BY sh.created_at DESC"

        result = db.execute(text(query_str), params)
        all_records = result.fetchall()

        # 分页
        total = len(all_records)
        start = (page - 1) * page_size
        end = start + page_size
        records = all_records[start:end]

        data = {
            "list": [
                {
                    "id": r[0],
                    "user_id": r[1],
                    "user_name": r[2],
                    "search_keyword": r[3],
                    "search_results_count": r[4],
                    "created_at": r[5].strftime("%Y-%m-%d %H:%M:%S") if r[5] else None
                }
                for r in records
            ],
            "total": total,
            "page": page,
            "page_size": page_size
        }

        return success_response(data=data)
    except HTTPException:
        raise
    except Exception:
        logger.exception("用户行为查询失败")
        raise HTTPException(status_code=500, detail="查询失败，请稍后重试")


# ============ 统计 ============

@router.get("/stats/overview")
def get_behavior_stats(
    db: Session = Depends(get_db),
    current_user: dict = Depends(get_current_admin_user)
):
    """获取用户行为统计"""
    try:
        # 浏览统计
        result = db.execute(text("""
            SELECT
                COUNT(*) as total,
                COUNT(DISTINCT user_id) as user_count,
                COUNT(DISTINCT product_id) as product_count,
                AVG(duration_seconds) as avg_duration
            FROM user_browsing_history
        """))
        browsing_stats = result.fetchone()

        # 收藏统计
        result = db.execute(text("""
            SELECT
                COUNT(*) as total,
                COUNT(DISTINCT user_id) as user_count,
                SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_count
            FROM user_favorites
        """))
        favorite_stats = result.fetchone()

        # 搜索统计
        result = db.execute(text("""
            SELECT
                COUNT(*) as total,
                COUNT(DISTINCT user_id) as user_count,
                COUNT(DISTINCT search_keyword) as keyword_count
            FROM user_search_history
        """))
        search_stats = result.fetchone()

        data = {
            "browsing": {
                "total": browsing_stats[0],
                "user_count": browsing_stats[1],
                "product_count": browsing_stats[2],
                "avg_duration": round(float(browsing_stats[3]), 2) if browsing_stats[3] else 0
            },
            "favorites": {
                "total": favorite_stats[0],
                "user_count": favorite_stats[1],
                "active_count": favorite_stats[2]
            },
            "search": {
                "total": search_stats[0],
                "user_count": search_stats[1],
                "keyword_count": search_stats[2]
            }
        }

        return success_response(data=data)
    except HTTPException:
        raise
    except Exception:
        logger.exception("用户行为查询失败")
        raise HTTPException(status_code=500, detail="查询失败，请稍后重试")
