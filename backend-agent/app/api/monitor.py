"""
监控面板与调用日志 API（端口 8001）
"""
from typing import Optional
from fastapi import APIRouter, Depends, Query
from fastapi.responses import Response
from sqlalchemy.orm import Session

from app.core import monitor
from app.database import get_db
from app.utils.auth import get_current_admin_user
from app.utils.response import success_response

router = APIRouter(dependencies=[Depends(get_current_admin_user)])


@router.get("/overview", summary="获取 Agent 系统运行监控概览")
def get_overview(db: Session = Depends(get_db)):
    return success_response(data=monitor.get_monitor_overview(db))


@router.get("/logs", summary="分页查询调用与错误日志")
def get_logs(
    log_type: Optional[str] = Query(None, pattern="^(chat|rag|intent|test|analysis|eval)$"),
    status: Optional[str] = Query(None, pattern="^(success|error)$"),
    agent_type: Optional[str] = Query(None),
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db),
):
    data = monitor.query_logs(
        db,
        log_type=log_type,
        status=status,
        agent_type=agent_type,
        page=page,
        page_size=page_size,
    )
    return success_response(data=data)


@router.get("/export", summary="导出调用日志 CSV 报表")
def export_report(db: Session = Depends(get_db)):
    csv_text = monitor.export_logs_csv(db)
    # 加上 UTF-8 BOM，避免 Excel 打开中文乱码
    content = ("\ufeff" + csv_text).encode("utf-8")
    return Response(
        content=content,
        media_type="text/csv; charset=utf-8",
        headers={"Content-Disposition": "attachment; filename=agent_monitor_report.csv"},
    )
