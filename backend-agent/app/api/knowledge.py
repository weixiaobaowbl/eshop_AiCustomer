"""
知识库管理与 RAG 问答 API（端口 8001）
"""
import time
from typing import Dict, List, Optional
from fastapi import APIRouter, Depends, File, HTTPException, Query, UploadFile
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session

from app.core import monitor
from app.core.aem_telemetry import aem_reporter
from app.core.rag_engine import rag_engine
from app.database import get_db
from app.utils.auth import get_current_admin_user
from app.utils.response import success_response

router = APIRouter(dependencies=[Depends(get_current_admin_user)])


class KnowledgeBaseCreate(BaseModel):
    id: str = Field(..., min_length=2, max_length=40, description="知识库唯一标识（字母/数字/下划线/短横线）")
    name: str = Field(..., min_length=1, max_length=60)
    description: str = Field("", max_length=300)
    type: str = Field("custom", max_length=30)


class KnowledgeBaseUpdate(BaseModel):
    name: Optional[str] = Field(None, min_length=1, max_length=60)
    description: Optional[str] = Field(None, max_length=300)
    type: Optional[str] = Field(None, max_length=30)


class DocumentMoveRequest(BaseModel):
    target_knowledge_base_id: str = Field(..., min_length=2, max_length=40)


class RAGAskRequest(BaseModel):
    query: str = Field(..., min_length=1, max_length=1000)
    knowledge_base_id: Optional[str] = None
    top_k: int = Field(4, ge=1, le=20)
    threshold: float = Field(0.3, ge=0.0, le=1.0)
    history: Optional[List[Dict[str, str]]] = None


@router.get("/", summary="获取知识库列表")
async def get_knowledge_bases():
    return success_response(data=rag_engine.list_knowledge_bases())


@router.post("/", summary="创建知识库")
async def create_knowledge_base(payload: KnowledgeBaseCreate):
    try:
        kb = rag_engine.create_knowledge_base(
            kb_id=payload.id.strip(),
            name=payload.name.strip(),
            description=payload.description.strip(),
            kb_type=payload.type.strip(),
        )
        return success_response(data=kb, message="知识库创建成功")
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc))


@router.get("/stats", summary="获取知识库统计信息")
async def get_knowledge_stats():
    return success_response(data=rag_engine.get_stats())


@router.put("/{knowledge_base_id}", summary="编辑知识库信息")
async def update_knowledge_base(knowledge_base_id: str, payload: KnowledgeBaseUpdate):
    try:
        kb = rag_engine.update_knowledge_base(
            kb_id=knowledge_base_id,
            name=payload.name.strip() if payload.name is not None else None,
            description=payload.description.strip() if payload.description is not None else None,
            kb_type=payload.type.strip() if payload.type is not None else None,
        )
        return success_response(data=kb, message="知识库更新成功")
    except KeyError as exc:
        raise HTTPException(status_code=404, detail=str(exc))


@router.delete("/{knowledge_base_id}", summary="删除知识库")
async def delete_knowledge_base(knowledge_base_id: str):
    try:
        rag_engine.delete_knowledge_base(knowledge_base_id)
        return success_response(message="知识库已删除")
    except KeyError as exc:
        raise HTTPException(status_code=404, detail=str(exc))


@router.get("/{knowledge_base_id}/documents", summary="获取知识库的文档列表")
async def get_documents(knowledge_base_id: str):
    try:
        docs = rag_engine.list_documents(knowledge_base_id)
        return success_response(data=docs)
    except KeyError as exc:
        raise HTTPException(status_code=404, detail=str(exc))


@router.get("/{knowledge_base_id}/documents/{document_name}/content", summary="获取文档内容")
async def get_document_content(knowledge_base_id: str, document_name: str):
    try:
        doc = rag_engine.get_document_content(knowledge_base_id, document_name)
    except (KeyError, ValueError) as exc:
        raise HTTPException(status_code=404, detail=str(exc))

    if not doc:
        raise HTTPException(status_code=404, detail="文档不存在")
    return success_response(data=doc)


@router.post("/{knowledge_base_id}/documents/upload", summary="上传文档（支持单文件与批量上传）")
async def upload_documents(
    knowledge_base_id: str,
    files: List[UploadFile] = File(...),
):
    if knowledge_base_id not in rag_engine.knowledge_bases:
        raise HTTPException(status_code=404, detail="知识库不存在")
    if not files:
        raise HTTPException(status_code=400, detail="请至少选择一个文件")

    uploaded = []
    failed = []
    for upload in files:
        filename = upload.filename or ""
        try:
            raw = await upload.read()
            info = rag_engine.upload_document(knowledge_base_id, filename, raw)
            uploaded.append(info)
        except (ValueError, KeyError) as exc:
            failed.append({"name": filename, "error": str(exc)})
        except Exception as exc:
            failed.append({"name": filename, "error": f"解析失败: {exc}"})

    if not uploaded and failed:
        raise HTTPException(status_code=400, detail=failed[0]["error"])

    return success_response(
        data={"uploaded": uploaded, "failed": failed},
        message=f"成功上传 {len(uploaded)} 个文档" + (f"，失败 {len(failed)} 个" if failed else ""),
    )


@router.delete("/{knowledge_base_id}/documents/{document_name}", summary="删除文档及其向量数据")
async def delete_document(knowledge_base_id: str, document_name: str):
    try:
        rag_engine.delete_document(knowledge_base_id, document_name)
        return success_response(message="文档已删除")
    except (KeyError, FileNotFoundError) as exc:
        raise HTTPException(status_code=404, detail=str(exc))
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc))


@router.post("/{knowledge_base_id}/documents/{document_name}/move", summary="移动文档到其他知识库")
async def move_document(
    knowledge_base_id: str,
    document_name: str,
    payload: DocumentMoveRequest,
):
    try:
        result = rag_engine.move_document(
            src_kb_id=knowledge_base_id,
            document_name=document_name,
            target_kb_id=payload.target_knowledge_base_id,
        )
        return success_response(data=result, message="文档移动成功")
    except (KeyError, FileNotFoundError) as exc:
        raise HTTPException(status_code=404, detail=str(exc))
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc))


@router.post("/rebuild", summary="强制重建 ChromaDB 向量索引")
async def rebuild_index():
    rag_engine.load_all_documents(force_rebuild=True)
    return success_response(data=rag_engine.get_stats(), message="向量索引已重建")


@router.post("/search", summary="检索知识库")
async def search_knowledge_base(
    query: str = Query(..., min_length=1, description="查询文本"),
    knowledge_base_id: Optional[str] = Query(None, description="知识库 ID"),
    top_k: int = Query(4, ge=1, le=20),
    threshold: float = Query(0.35, ge=0.0, le=1.0),
    search_type: str = Query("similarity", pattern="^(similarity|mmr)$"),
    db: Session = Depends(get_db),
):
    started = time.perf_counter()
    try:
        results = rag_engine.search(
            query=query,
            knowledge_base_id=knowledge_base_id,
            top_k=top_k,
            threshold=threshold,
            search_type=search_type,
        )
        elapsed = int((time.perf_counter() - started) * 1000)
        monitor.record_call_log(
            db, log_type="rag", endpoint="/api/knowledge/search", latency_ms=elapsed,
            sources_count=len(results), query_preview=query,
        )
        return success_response(data=results)
    except KeyError as exc:
        raise HTTPException(status_code=404, detail=str(exc))


@router.post("/ask", summary="基于知识库的 RAG 问答生成")
async def ask_knowledge_base(payload: RAGAskRequest, db: Session = Depends(get_db)):
    started = time.perf_counter()
    try:
        result = await rag_engine.ask(
            query=payload.query,
            knowledge_base_id=payload.knowledge_base_id,
            history=payload.history,
            top_k=payload.top_k,
            threshold=payload.threshold,
        )
        elapsed = int((time.perf_counter() - started) * 1000)
        monitor.record_call_log(
            db, log_type="rag", endpoint="/api/knowledge/ask", latency_ms=elapsed,
            mode=result["mode"], sources_count=len(result["sources"]), query_preview=payload.query,
        )
        aem_reporter.report_chat(
            message=payload.query,
            reply=result["answer"],
            agent_type="rag",
            mode=result["mode"],
            latency_ms=elapsed,
            sources=result.get("sources"),
        )
        return success_response(data=result)
    except KeyError as exc:
        raise HTTPException(status_code=404, detail=str(exc))
