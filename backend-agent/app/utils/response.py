"""
统一响应格式（与电商平台 backend 保持一致）
"""
from typing import Any


def success_response(data: Any = None, message: str = "success", code: int = 200) -> dict:
    return {"code": code, "message": message, "data": data}


def error_response(message: str = "error", code: int = 400, data: Any = None) -> dict:
    return {"code": code, "message": message, "data": data}
