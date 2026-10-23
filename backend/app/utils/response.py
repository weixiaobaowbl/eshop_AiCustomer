"""
统一响应格式
"""
from typing import Any, Optional
from pydantic import BaseModel


class ResponseModel(BaseModel):
    """统一响应模型"""
    code: int
    message: str
    data: Optional[Any] = None


def success_response(data: Any = None, message: str = "success", code: int = 200) -> dict:
    """
    成功响应
    Args:
        data: 响应数据
        message: 响应消息
        code: 响应码
    Returns:
        dict: 统一格式的响应
    """
    return {
        "code": code,
        "message": message,
        "data": data
    }


def error_response(message: str = "error", code: int = 400, data: Any = None) -> dict:
    """
    错误响应
    Args:
        message: 错误消息
        code: 错误码
        data: 错误数据
    Returns:
        dict: 统一格式的响应
    """
    return {
        "code": code,
        "message": message,
        "data": data
    }
