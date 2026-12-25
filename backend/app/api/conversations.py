"""
客服对话 API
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


@router.get("/list")
def get_conversations(
    page: int = Query(1, ge=1),
    page_size: int = Query(10, ge=1, le=100),
    agent_type: Optional[str] = Query(None),
    status: Optional[str] = Query(None),
    user_id: Optional[int] = Query(None),
    db: Session = Depends(get_db),
    current_user: dict = Depends(get_current_admin_user)
):
    """获取对话列表"""
    try:
        query_str = """
            SELECT
                cc.id, cc.conversation_no, cc.user_id, u.username as user_name,
                cc.agent_type, cc.topic, cc.status, cc.satisfaction_rating,
                cc.message_count, cc.started_at, cc.ended_at
            FROM customer_conversations cc
            LEFT JOIN users u ON cc.user_id = u.id
            WHERE 1=1
        """
        params = {}

        if agent_type:
            query_str += " AND cc.agent_type = :agent_type"
            params['agent_type'] = agent_type
        if status:
            query_str += " AND cc.status = :status"
            params['status'] = status
        if user_id:
            query_str += " AND cc.user_id = :user_id"
            params['user_id'] = user_id

        query_str += " ORDER BY cc.started_at DESC"

        result = db.execute(text(query_str), params)
        conversations = result.fetchall()

        total = len(conversations)
        start = (page - 1) * page_size
        end = start + page_size
        conversations = conversations[start:end]

        data = {
            "list": [
                {
                    "id": c[0], "conversation_no": c[1], "user_id": c[2], "user_name": c[3],
                    "agent_type": c[4], "topic": c[5], "status": c[6],
                    "satisfaction_rating": c[7], "message_count": c[8],
                    "started_at": c[9].strftime("%Y-%m-%d %H:%M:%S") if c[9] else None,
                    "ended_at": c[10].strftime("%Y-%m-%d %H:%M:%S") if c[10] else None
                }
                for c in conversations
            ],
            "total": total, "page": page, "page_size": page_size
        }

        return success_response(data=data)
    except HTTPException:
        raise
    except Exception:
        logger.exception("客服对话查询失败")
        raise HTTPException(status_code=500, detail="查询失败，请稍后重试")


@router.get("/{conversation_id}")
def get_conversation_detail(
    conversation_id: int,
    db: Session = Depends(get_db),
    current_user: dict = Depends(get_current_admin_user)
):
    """获取对话详情"""
    try:
        result = db.execute(text("""
            SELECT cc.id, cc.conversation_no, cc.user_id, u.username as user_name,
                cc.agent_type, cc.topic, cc.status, cc.satisfaction_rating,
                cc.message_count, cc.started_at, cc.ended_at
            FROM customer_conversations cc
            LEFT JOIN users u ON cc.user_id = u.id
            WHERE cc.id = :id
        """), {"id": conversation_id})
        conversation = result.fetchone()

        if not conversation:
            raise HTTPException(status_code=404, detail="对话不存在")

        result = db.execute(text("""
            SELECT id, sender_type, sender_name, message_content, message_type, created_at
            FROM conversation_messages
            WHERE conversation_id = :id
            ORDER BY created_at ASC
        """), {"id": conversation_id})
        messages = result.fetchall()

        data = {
            "conversation": {
                "id": conversation[0], "conversation_no": conversation[1],
                "user_id": conversation[2], "user_name": conversation[3],
                "agent_type": conversation[4], "topic": conversation[5],
                "status": conversation[6], "satisfaction_rating": conversation[7],
                "message_count": conversation[8],
                "started_at": conversation[9].strftime("%Y-%m-%d %H:%M:%S") if conversation[9] else None,
                "ended_at": conversation[10].strftime("%Y-%m-%d %H:%M:%S") if conversation[10] else None
            },
            "messages": [
                {
                    "id": m[0], "sender_type": m[1], "sender_name": m[2],
                    "content": m[3], "message_type": m[4],
                    "created_at": m[5].strftime("%Y-%m-%d %H:%M:%S") if m[5] else None
                }
                for m in messages
            ]
        }

        return success_response(data=data)
    except HTTPException:
        raise
    except Exception:
        logger.exception("客服对话查询失败")
        raise HTTPException(status_code=500, detail="查询失败，请稍后重试")


@router.get("/stats/overview")
def get_conversation_stats(
    db: Session = Depends(get_db),
    current_user: dict = Depends(get_current_admin_user)
):
    """获取对话统计"""
    try:
        result = db.execute(text("""
            SELECT
                COUNT(*) as total,
                AVG(satisfaction_rating) as avg_rating,
                SUM(CASE WHEN agent_type = 'presales' THEN 1 ELSE 0 END) as presales,
                SUM(CASE WHEN agent_type = 'aftersales' THEN 1 ELSE 0 END) as aftersales,
                SUM(CASE WHEN agent_type = 'techsupport' THEN 1 ELSE 0 END) as techsupport
            FROM customer_conversations
        """))
        stats = result.fetchone()

        data = {
            "total": stats[0],
            "avg_rating": round(float(stats[1]), 2) if stats[1] else 0,
            "presales": stats[2], "aftersales": stats[3], "techsupport": stats[4]
        }

        return success_response(data=data)
    except HTTPException:
        raise
    except Exception:
        logger.exception("客服对话查询失败")
        raise HTTPException(status_code=500, detail="查询失败，请稍后重试")
