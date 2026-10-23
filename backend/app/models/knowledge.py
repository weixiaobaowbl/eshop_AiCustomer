"""
知识库数据模型
"""
from pydantic import BaseModel
from typing import Optional, List
from datetime import datetime


class KnowledgeBaseInfo(BaseModel):
    """知识库信息"""
    id: str
    name: str
    description: str
    type: str  # product, aftersales, technical
    document_count: int = 0
    total_chunks: int = 0
    created_at: str
    updated_at: str


class DocumentInfo(BaseModel):
    """文档信息"""
    id: str
    name: str
    knowledge_base_id: str
    file_path: str
    file_size: int  # 字节
    chunk_count: int = 0
    status: str = "completed"  # processing, completed, failed
    created_at: str
    updated_at: str


class DocumentContent(BaseModel):
    """文档内容"""
    id: str
    name: str
    content: str
    chunks: List[str] = []
    metadata: dict = {}


class ChunkInfo(BaseModel):
    """文档块信息"""
    id: str
    document_id: str
    content: str
    chunk_index: int
    metadata: dict = {}


class SearchResult(BaseModel):
    """检索结果"""
    chunk_id: str
    content: str
    score: float
    document_name: str
    knowledge_base_name: str
    metadata: dict = {}
