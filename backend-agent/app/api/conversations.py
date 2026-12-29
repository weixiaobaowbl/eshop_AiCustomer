"""
用户会话管理 API（端口 8001）
负责聊天界面的会话创建、列表、详情、更新（标题/评分/关闭）与删除
"""
from datetime import datetime
from typing import Optional
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session

from app.core import memory_manager
from app.core.aem_telemetry import aem_reporter
from app.database import ConversationMessage, get_db
from app.utils.auth import get_current_user
from app.utils.response import success_response

router = APIRouter()


class ConversationCreate(BaseModel):
    topic: str = Field("新对话", max_length=100)
    agent_type: str = Field("presales", pattern="^(presales|aftersales|techsupport)$")


class ConversationUpdate(BaseModel):
    topic: Optional[str] = Field(None, min_length=1, max_length=100)
    status: Optional[str] = Field(None, pattern="^(active|closed|transferred)$")
    satisfaction_rating: Optional[int] = Field(None, ge=1, le=5)


@router.get("/", summary="获取当前用户的历史会话列表")
def list_conversations(
    limit: int = 50,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    rows = memory_manager.list_user_conversations(db, current_user["user_id"], limit=limit)
    return success_response(data=[memory_manager.serialize_conversation(c) for c in rows])


@router.post("/", summary="创建新会话")
def create_conversation(
    payload: ConversationCreate,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    conv = memory_manager.create_conversation(
        db,
        user_id=current_user["user_id"],
        agent_type=payload.agent_type,
        topic=payload.topic,
    )
    return success_response(data=memory_manager.serialize_conversation(conv), message="会话创建成功")


@router.get("/{conversation_id}", summary="获取会话详情及消息记录")
def get_conversation(
    conversation_id: int,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    conv = memory_manager.get_user_conversation(db, conversation_id, current_user["user_id"])
    if not conv:
        raise HTTPException(status_code=404, detail="会话不存在")

    msgs = (
        db.query(ConversationMessage)
        .filter(ConversationMessage.conversation_id == conv.id)
        .order_by(ConversationMessage.id.asc())
        .all()
    )
    return success_response(data={
        "conversation": memory_manager.serialize_conversation(conv),
        "messages": [memory_manager.serialize_message(m) for m in msgs],
    })


@router.put("/{conversation_id}", summary="更新会话标题、状态或满意度评分")
def update_conversation(
    conversation_id: int,
    payload: ConversationUpdate,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    conv = memory_manager.get_user_conversation(db, conversation_id, current_user["user_id"])
    if not conv:
        raise HTTPException(status_code=404, detail="会话不存在")

    if payload.topic is not None:
        conv.topic = payload.topic.strip()
    if payload.status is not None:
        conv.status = payload.status
        if payload.status == "closed":
            conv.ended_at = datetime.now()
    if payload.satisfaction_rating is not None:
        conv.satisfaction_rating = payload.satisfaction_rating

    conv.updated_at = datetime.now()
    db.commit()
    db.refresh(conv)
    if payload.satisfaction_rating is not None:
        aem_reporter.report_feedback(conv.id, payload.satisfaction_rating)
    return success_response(data=memory_manager.serialize_conversation(conv), message="会话更新成功")


@router.delete("/{conversation_id}", summary="删除会话")
def delete_conversation(
    conversation_id: int,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    conv = memory_manager.get_user_conversation(db, conversation_id, current_user["user_id"])
    if not conv:
        raise HTTPException(status_code=404, detail="会话不存在")

    db.delete(conv)
    db.commit()
    return success_response(message="会话已删除")
