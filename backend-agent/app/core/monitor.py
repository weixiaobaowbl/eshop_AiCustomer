"""
监控与日志统计模块
提供调用日志写入、核心运行指标汇总、日志分页筛选及 CSV 报表导出
"""
import csv
import io
from datetime import datetime
from typing import Optional
from sqlalchemy import func
from sqlalchemy.orm import Session

from app.core.rag_engine import rag_engine
from app.core.tool_registry import tool_registry
from app.database import AgentCallLog, CustomerConversation


def record_call_log(
    db: Session,
    log_type: str,
    endpoint: str,
    latency_ms: int,
    agent_type: Optional[str] = None,
    user_id: Optional[int] = None,
    mode: str = "local",
    status: str = "success",
    tool_calls_count: int = 0,
    sources_count: int = 0,
    query_preview: Optional[str] = None,
    error_message: Optional[str] = None,
):
    entry = AgentCallLog(
        log_type=log_type,
        endpoint=endpoint,
        agent_type=agent_type,
        user_id=user_id,
        mode=mode,
        status=status,
        latency_ms=max(0, int(latency_ms)),
        tool_calls_count=tool_calls_count,
        sources_count=sources_count,
        query_preview=(query_preview or "")[:200],
        error_message=error_message,
        created_at=datetime.now(),
    )
    db.add(entry)
    db.commit()


def get_monitor_overview(db: Session) -> dict:
    today_start = datetime.now().replace(hour=0, minute=0, second=0, microsecond=0)

    total_conversations = db.query(func.count(CustomerConversation.id)).scalar() or 0
    today_conversations = (
        db.query(func.count(CustomerConversation.id))
        .filter(CustomerConversation.created_at >= today_start)
        .scalar()
        or 0
    )
    avg_rating = db.query(func.avg(CustomerConversation.satisfaction_rating)).scalar()

    dist_rows = (
        db.query(CustomerConversation.agent_type, func.count(CustomerConversation.id))
        .group_by(CustomerConversation.agent_type)
        .all()
    )
    agent_distribution = {row[0] or "unknown": int(row[1]) for row in dist_rows}

    total_calls = db.query(func.count(AgentCallLog.id)).scalar() or 0
    today_calls = (
        db.query(func.count(AgentCallLog.id))
        .filter(AgentCallLog.created_at >= today_start)
        .scalar()
        or 0
    )
    error_calls = (
        db.query(func.count(AgentCallLog.id))
        .filter(AgentCallLog.status == "error")
        .scalar()
        or 0
    )
    avg_latency = db.query(func.avg(AgentCallLog.latency_ms)).scalar() or 0
    total_tool_calls = db.query(func.sum(AgentCallLog.tool_calls_count)).scalar() or 0

    kb_stats = rag_engine.get_stats()
    error_rate = round((error_calls / total_calls) * 100, 2) if total_calls else 0.0

    return {
        "total_conversations": int(total_conversations),
        "today_conversations": int(today_conversations),
        "avg_satisfaction": round(float(avg_rating), 2) if avg_rating is not None else 0.0,
        "agent_distribution": agent_distribution,
        "total_api_calls": int(total_calls),
        "today_api_calls": int(today_calls),
        "error_calls": int(error_calls),
        "error_rate": error_rate,
        "avg_latency_ms": round(float(avg_latency), 1),
        "total_tool_calls": int(total_tool_calls),
        "registered_tools_count": len(tool_registry.list_tools()),
        "knowledge": {
            "knowledge_base_count": kb_stats["knowledge_base_count"],
            "total_documents": kb_stats["total_documents"],
            "total_chunks_db": kb_stats["total_chunks_db"],
            "vector_store": kb_stats["vector_store"],
            "embedding_mode": kb_stats["embedding_mode"],
            "llm_configured": kb_stats["llm_configured"],
        },
    }


def query_logs(
    db: Session,
    log_type: Optional[str] = None,
    status: Optional[str] = None,
    agent_type: Optional[str] = None,
    page: int = 1,
    page_size: int = 20,
) -> dict:
    q = db.query(AgentCallLog)
    if log_type:
        q = q.filter(AgentCallLog.log_type == log_type)
    if status:
        q = q.filter(AgentCallLog.status == status)
    if agent_type:
        q = q.filter(AgentCallLog.agent_type == agent_type)

    total = q.count()
    rows = (
        q.order_by(AgentCallLog.id.desc())
        .offset((page - 1) * page_size)
        .limit(page_size)
        .all()
    )
    return {
        "total": total,
        "page": page,
        "page_size": page_size,
        "list": [
            {
                "id": row.id,
                "log_type": row.log_type,
                "endpoint": row.endpoint,
                "agent_type": row.agent_type,
                "user_id": row.user_id,
                "mode": row.mode,
                "status": row.status,
                "latency_ms": row.latency_ms,
                "tool_calls_count": row.tool_calls_count,
                "sources_count": row.sources_count,
                "query_preview": row.query_preview,
                "error_message": row.error_message,
                "created_at": row.created_at.strftime("%Y-%m-%d %H:%M:%S") if row.created_at else None,
            }
            for row in rows
        ],
    }


def export_logs_csv(db: Session, limit: int = 1000) -> str:
    rows = db.query(AgentCallLog).order_by(AgentCallLog.id.desc()).limit(limit).all()
    buf = io.StringIO()
    writer = csv.writer(buf)
    writer.writerow([
        "ID", "类型", "接口", "Agent", "用户ID", "模式", "状态",
        "耗时(ms)", "工具调用数", "引用数", "请求摘要", "错误信息", "时间",
    ])
    for row in rows:
        writer.writerow([
            row.id,
            row.log_type,
            row.endpoint,
            row.agent_type or "",
            row.user_id or "",
            row.mode,
            row.status,
            row.latency_ms,
            row.tool_calls_count,
            row.sources_count,
            row.query_preview or "",
            row.error_message or "",
            row.created_at.strftime("%Y-%m-%d %H:%M:%S") if row.created_at else "",
        ])
    return buf.getvalue()
