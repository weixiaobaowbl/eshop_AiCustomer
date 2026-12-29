"""
数据库连接与客服对话 / 监控日志 ORM 模型
与电商平台共用 shop 库的 customer_conversations / conversation_messages 表，并扩展 agent_call_logs 表
"""
import time
from datetime import datetime
from pathlib import Path
from sqlalchemy import Column, DateTime, ForeignKey, Integer, String, Text, create_engine, text
from sqlalchemy.orm import declarative_base, relationship, sessionmaker
from app.config import settings

Base = declarative_base()


class User(Base):
    """共享电商库 users 表（仅用于 JWT 活跃状态与管理员角色校验）"""
    __tablename__ = "users"
    __table_args__ = {"extend_existing": True}

    id = Column(Integer, primary_key=True, autoincrement=True)
    username = Column(String(50), nullable=False, unique=True, index=True)
    role = Column(String(20), default="user")
    status = Column(String(20), default="active")


class CustomerConversation(Base):
    __tablename__ = "customer_conversations"

    id = Column(Integer, primary_key=True, autoincrement=True)
    conversation_no = Column(String(50), nullable=False, unique=True, index=True)
    user_id = Column(Integer, nullable=False, index=True)
    agent_type = Column(String(20), nullable=False, default="presales")
    topic = Column(String(100), nullable=False, default="新对话")
    status = Column(String(20), default="active")
    satisfaction_rating = Column(Integer, nullable=True)
    message_count = Column(Integer, default=0)
    started_at = Column(DateTime, nullable=False, default=datetime.now)
    ended_at = Column(DateTime, nullable=True)
    created_at = Column(DateTime, default=datetime.now)
    updated_at = Column(DateTime, default=datetime.now, onupdate=datetime.now)

    messages = relationship(
        "ConversationMessage",
        back_populates="conversation",
        cascade="all, delete-orphan",
        order_by="ConversationMessage.created_at",
    )


class ConversationMessage(Base):
    __tablename__ = "conversation_messages"

    id = Column(Integer, primary_key=True, autoincrement=True)
    conversation_id = Column(
        Integer,
        ForeignKey("customer_conversations.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    sender_type = Column(String(20), nullable=False)  # customer / agent / system
    sender_name = Column(String(50), nullable=False)
    message_content = Column(Text, nullable=False)
    message_type = Column(String(20), default="text")
    created_at = Column(DateTime, default=datetime.now)

    conversation = relationship("CustomerConversation", back_populates="messages")


class AgentCallLog(Base):
    __tablename__ = "agent_call_logs"

    id = Column(Integer, primary_key=True, autoincrement=True)
    log_type = Column(String(20), nullable=False, default="chat", index=True)  # chat / rag / intent / test
    endpoint = Column(String(80), nullable=False)
    agent_type = Column(String(20), nullable=True, index=True)
    user_id = Column(Integer, nullable=True, index=True)
    mode = Column(String(20), nullable=False, default="local")
    status = Column(String(20), nullable=False, default="success", index=True)  # success / error
    latency_ms = Column(Integer, nullable=False, default=0)
    tool_calls_count = Column(Integer, nullable=False, default=0)
    sources_count = Column(Integer, nullable=False, default=0)
    query_preview = Column(String(200), nullable=True)
    error_message = Column(Text, nullable=True)
    created_at = Column(DateTime, nullable=False, default=datetime.now, index=True)


def _build_engine(db_url: str):
    if db_url.startswith("sqlite"):
        return create_engine(db_url, connect_args={"check_same_thread": False})
    return create_engine(db_url, pool_pre_ping=True, pool_recycle=3600)


def _init_engine():
    """连接配置数据库（带启动重试，避免宿主机重启时 MySQL 尚未就绪）；仅本地调试模式允许降级 SQLite"""
    primary_url = settings.database_url
    eng = _build_engine(primary_url)
    max_attempts = 15 if not primary_url.startswith("sqlite") else 1
    last_exc: Exception | None = None

    for attempt in range(1, max_attempts + 1):
        try:
            with eng.connect() as conn:
                conn.execute(text("SELECT 1"))
            return eng
        except Exception as exc:
            last_exc = exc
            if attempt < max_attempts:
                print(f"[WARN] Waiting for primary DB ({attempt}/{max_attempts}): {exc}")
                time.sleep(2)

    if settings.DEBUG:
        fallback_path = Path(__file__).resolve().parents[1] / "agent_local.db"
        print(f"[WARN] Primary DB unavailable ({last_exc}), falling back to SQLite: {fallback_path}")
        fallback_eng = _build_engine(f"sqlite:///{fallback_path}")
        Base.metadata.create_all(bind=fallback_eng)
        return fallback_eng

    raise RuntimeError(f"Primary DB unavailable after {max_attempts} attempts: {last_exc}")


engine = _init_engine()
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


def ensure_tables():
    Base.metadata.create_all(bind=engine)


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
