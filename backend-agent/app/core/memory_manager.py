"""
多轮对话上下文记忆与会话持久化管理器
"""
import time
import uuid
from datetime import datetime
from typing import Dict, List, Optional
from sqlalchemy.orm import Session

from app.config import settings
from app.database import ConversationMessage, CustomerConversation


def _generate_conversation_no() -> str:
    ts = int(time.time() * 1000)
    rand = uuid.uuid4().hex[:6].upper()
    return f"CONV{ts}{rand}"


def _auto_title(first_message: str) -> str:
    cleaned = " ".join(first_message.strip().split())
    if len(cleaned) <= 24:
        return cleaned or "新对话"
    return cleaned[:24] + "..."


def create_conversation(
    db: Session,
    user_id: int,
    agent_type: str = "presales",
    topic: str = "新对话",
) -> CustomerConversation:
    conv = CustomerConversation(
        conversation_no=_generate_conversation_no(),
        user_id=user_id,
        agent_type=agent_type,
        topic=topic,
        status="active",
        message_count=0,
        started_at=datetime.now(),
    )
    db.add(conv)
    db.commit()
    db.refresh(conv)
    return conv


def get_user_conversation(
    db: Session, conversation_id: int, user_id: int
) -> Optional[CustomerConversation]:
    return (
        db.query(CustomerConversation)
        .filter(
            CustomerConversation.id == conversation_id,
            CustomerConversation.user_id == user_id,
        )
        .first()
    )


def list_user_conversations(
    db: Session, user_id: int, limit: int = 50
) -> List[CustomerConversation]:
    return (
        db.query(CustomerConversation)
        .filter(CustomerConversation.user_id == user_id)
        .order_by(CustomerConversation.updated_at.desc(), CustomerConversation.id.desc())
        .limit(limit)
        .all()
    )


def load_history_for_llm(
    db: Session, conversation_id: int, limit: Optional[int] = None
) -> List[Dict[str, str]]:
    window = limit or settings.MEMORY_WINDOW_MESSAGES
    rows = (
        db.query(ConversationMessage)
        .filter(ConversationMessage.conversation_id == conversation_id)
        .order_by(ConversationMessage.id.desc())
        .limit(window)
        .all()
    )
    rows.reverse()

    history: List[Dict[str, str]] = []
    for row in rows:
        role = "user" if row.sender_type == "customer" else "assistant"
        history.append({"role": role, "content": row.message_content})
    return history


def _format_reply_with_citations(reply: str, sources: Optional[List[dict]]) -> str:
    """将知识库引用出处固化进落库消息，确保刷新页面及客服对话管理页均可溯源查看"""
    text = (reply or "").strip()
    if not sources or "参考出处：" in text:
        return text

    seen = set()
    refs = []
    for src in sources:
        doc = src.get("document_name")
        if not doc or doc in seen:
            continue
        seen.add(doc)
        kb = src.get("knowledge_base_name") or src.get("knowledge_base_id") or "知识库"
        score = src.get("score")
        pct = f" · 相关度 {int(round(float(score) * 100))}%" if score is not None else ""
        refs.append(f"《{doc}》（{kb}{pct}）")
    if not refs:
        return text
    return f"{text}\n\n---\n📚 参考出处：{'、'.join(refs)}"


def append_turn(
    db: Session,
    conversation: CustomerConversation,
    user_name: str,
    user_message: str,
    agent_result: dict,
) -> tuple[ConversationMessage, ConversationMessage]:
    now = datetime.now()
    user_msg = ConversationMessage(
        conversation_id=conversation.id,
        sender_type="customer",
        sender_name=user_name,
        message_content=user_message,
        message_type="text",
        created_at=now,
    )
    persisted_reply = _format_reply_with_citations(
        agent_result.get("reply", ""),
        agent_result.get("sources"),
    )
    agent_msg = ConversationMessage(
        conversation_id=conversation.id,
        sender_type="agent",
        sender_name=agent_result.get("agent_name", "智能客服"),
        message_content=persisted_reply,
        message_type="text",
        created_at=now,
    )
    db.add(user_msg)
    db.add(agent_msg)

    if conversation.topic in ("", "新对话"):
        conversation.topic = _auto_title(user_message)

    agent_type = agent_result.get("agent_type")
    if agent_type in ("presales", "aftersales", "techsupport"):
        conversation.agent_type = agent_type
    elif agent_type == "handoff":
        conversation.status = "transferred"

    conversation.message_count = (conversation.message_count or 0) + 2
    conversation.updated_at = now
    db.commit()
    db.refresh(user_msg)
    db.refresh(agent_msg)
    db.refresh(conversation)
    return user_msg, agent_msg


def serialize_conversation(conv: CustomerConversation) -> dict:
    return {
        "id": conv.id,
        "conversation_no": conv.conversation_no,
        "user_id": conv.user_id,
        "agent_type": conv.agent_type,
        "topic": conv.topic,
        "status": conv.status,
        "satisfaction_rating": conv.satisfaction_rating,
        "message_count": conv.message_count or 0,
        "started_at": conv.started_at.strftime("%Y-%m-%d %H:%M:%S") if conv.started_at else None,
        "ended_at": conv.ended_at.strftime("%Y-%m-%d %H:%M:%S") if conv.ended_at else None,
        "updated_at": conv.updated_at.strftime("%Y-%m-%d %H:%M:%S") if conv.updated_at else None,
    }


def serialize_message(msg: ConversationMessage) -> dict:
    return {
        "id": msg.id,
        "conversation_id": msg.conversation_id,
        "sender_type": msg.sender_type,
        "sender_name": msg.sender_name,
        "content": msg.message_content,
        "message_type": msg.message_type,
        "created_at": msg.created_at.strftime("%Y-%m-%d %H:%M:%S") if msg.created_at else None,
    }
