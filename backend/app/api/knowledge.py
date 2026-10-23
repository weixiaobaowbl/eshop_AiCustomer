"""
知识库 API 路由
"""
from fastapi import APIRouter, HTTPException, Query
from typing import Optional, List
from app.models.knowledge import KnowledgeBaseInfo, DocumentInfo, DocumentContent, SearchResult
from app.services.knowledge_service import knowledge_service

router = APIRouter()


@router.get("/", summary="获取知识库列表")
async def get_knowledge_bases():
    """
    获取所有知识库列表
    """
    try:
        knowledge_bases = knowledge_service.get_knowledge_bases()
        return {
            "code": 200,
            "message": "success",
            "data": knowledge_bases
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/{knowledge_base_id}/documents", summary="获取知识库的文档列表")
async def get_documents(knowledge_base_id: str):
    """
    获取指定知识库的文档列表
    :param knowledge_base_id: 知识库 ID
    """
    try:
        # 验证知识库是否存在
        if knowledge_base_id not in knowledge_service.knowledge_bases:
            raise HTTPException(status_code=404, detail="知识库不存在")

        documents = knowledge_service.get_documents(knowledge_base_id)
        return {
            "code": 200,
            "message": "success",
            "data": documents
        }
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/{knowledge_base_id}/documents/{document_name}/content", summary="获取文档内容")
async def get_document_content(knowledge_base_id: str, document_name: str):
    """
    获取文档内容
    :param knowledge_base_id: 知识库 ID
    :param document_name: 文档名称
    """
    try:
        # 验证知识库是否存在
        if knowledge_base_id not in knowledge_service.knowledge_bases:
            raise HTTPException(status_code=404, detail="知识库不存在")

        document = knowledge_service.get_document_content(knowledge_base_id, document_name)
        if not document:
            raise HTTPException(status_code=404, detail="文档不存在")

        return {
            "code": 200,
            "message": "success",
            "data": document
        }
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/search", summary="检索知识库")
async def search_knowledge_base(
    query: str = Query(..., description="查询文本"),
    knowledge_base_id: Optional[str] = Query(None, description="知识库 ID"),
    top_k: int = Query(4, description="返回结果数量", ge=1, le=20),
    threshold: float = Query(0.7, description="相似度阈值", ge=0, le=1)
):
    """
    检索知识库
    :param query: 查询文本
    :param knowledge_base_id: 知识库 ID（可选）
    :param top_k: 返回结果数量
    :param threshold: 相似度阈值
    """
    try:
        # 如果指定了知识库 ID，验证是否存在
        if knowledge_base_id and knowledge_base_id not in knowledge_service.knowledge_bases:
            raise HTTPException(status_code=404, detail="知识库不存在")

        results = knowledge_service.search(
            query=query,
            knowledge_base_id=knowledge_base_id,
            top_k=top_k,
            threshold=threshold
        )

        return {
            "code": 200,
            "message": "success",
            "data": results
        }
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/stats", summary="获取知识库统计信息")
async def get_knowledge_stats():
    """
    获取知识库统计信息
    """
    try:
        knowledge_bases = knowledge_service.get_knowledge_bases()
        total_docs = sum(kb['document_count'] for kb in knowledge_bases)
        total_chunks = sum(kb['total_chunks'] for kb in knowledge_bases)

        # 从 ChromaDB 获取实际块数
        chroma_chunks = knowledge_service.collection.count()

        return {
            "code": 200,
            "message": "success",
            "data": {
                "knowledge_base_count": len(knowledge_bases),
                "total_documents": total_docs,
                "total_chunks_file": total_chunks,
                "total_chunks_db": chroma_chunks,
                "knowledge_bases": knowledge_bases
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
