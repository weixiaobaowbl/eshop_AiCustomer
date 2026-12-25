"""
RAG 知识库引擎（ChromaDB 持久化向量存储）
负责知识库 CRUD、多格式文档上传/删除/移动、向量持久化检索（相似度 / MMR）与 RAG 问答生成
"""
import json
import os
import re
import shutil
import uuid
from datetime import datetime
from pathlib import Path
from typing import Dict, List, Optional
import chromadb
import numpy as np

from app.config import settings
from app.core.document_parser import (
    extract_text_from_file,
    is_supported_file,
    split_text,
)
from app.core.embedding import embedding_service, extract_key_tokens
from app.core.llm_client import llm_client

DEFAULT_KBS = {
    "product": {
        "id": "product",
        "name": "产品知识库",
        "description": "存储产品手册、功能介绍、价格与选购指南、常见问题",
        "type": "product",
    },
    "aftersales": {
        "id": "aftersales",
        "name": "售后知识库",
        "description": "存储退换货政策、物流配送说明、保修与维修服务指南",
        "type": "aftersales",
    },
    "technical": {
        "id": "technical",
        "name": "技术知识库",
        "description": "存储错误码速查、设备安装配置、固件升级与故障排查手册",
        "type": "technical",
    },
}


def _now_str() -> str:
    return datetime.now().strftime("%Y-%m-%d %H:%M:%S")


def _safe_filename(filename: str) -> str:
    name = Path(filename).name.strip()
    if not name or name in {".", ".."}:
        raise ValueError("非法文件名")
    return name


def _make_doc_id(kb_id: str, filename: str) -> str:
    """使用完整文件名生成 doc_id，避免同名不同后缀文件互相覆盖"""
    return f"{kb_id}_{filename}"


class RAGEngine:
    def __init__(self, base_dir: Optional[Path] = None, persist_dir: Optional[Path] = None):
        self.base_dir = (base_dir or settings.knowledge_base_path).resolve()
        self.base_dir.mkdir(parents=True, exist_ok=True)
        self.meta_file = self.base_dir / "metadata.json"

        self.persist_dir = (persist_dir or settings.chroma_persist_path).resolve()
        self.persist_dir.mkdir(parents=True, exist_ok=True)
        self.collection_name = settings.CHROMA_COLLECTION_NAME

        self.knowledge_bases: Dict[str, dict] = {}
        self._client = chromadb.PersistentClient(path=str(self.persist_dir))
        self._collection = self._get_or_init_collection()
        self._load_metadata()

    # ==================== ChromaDB 集合与元数据管理 ====================

    def _get_or_init_collection(self):
        collection = self._client.get_or_create_collection(
            name=self.collection_name,
            metadata={"hnsw:space": "cosine", "embedding_mode": embedding_service.mode},
        )
        # 模式变更时不静默删库，仅记录告警并提示管理员手动触发重建索引
        recorded_mode = (collection.metadata or {}).get("embedding_mode")
        if recorded_mode and recorded_mode != embedding_service.mode and collection.count() > 0:
            print(
                f"[WARN] ChromaDB collection embedding_mode ({recorded_mode}) != "
                f"current mode ({embedding_service.mode}). Call POST /api/knowledge/rebuild to re-index."
            )
        return collection

    def _reset_collection(self):
        try:
            self._client.delete_collection(self.collection_name)
        except Exception:
            pass
        self._collection = self._client.get_or_create_collection(
            name=self.collection_name,
            metadata={"hnsw:space": "cosine", "embedding_mode": embedding_service.mode},
        )

    def _load_metadata(self):
        if self.meta_file.exists():
            self.knowledge_bases = json.loads(self.meta_file.read_text(encoding="utf-8"))
            return

        now = _now_str()
        for kb_id, kb in DEFAULT_KBS.items():
            (self.base_dir / kb_id).mkdir(parents=True, exist_ok=True)
            self.knowledge_bases[kb_id] = {**kb, "created_at": now, "updated_at": now}
        self._save_metadata()

    def _save_metadata(self):
        self.meta_file.write_text(
            json.dumps(self.knowledge_bases, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )

    def load_all_documents(self, force_rebuild: bool = False):
        """同步磁盘知识库到 ChromaDB 持久化索引；未变更文档自动增量跳过"""
        if force_rebuild:
            self._reset_collection()

        indexed_mtimes = self._get_indexed_file_mtimes()
        disk_keys = set()

        for kb_id in self.knowledge_bases:
            kb_dir = self.base_dir / kb_id
            kb_dir.mkdir(parents=True, exist_ok=True)
            for file_path in sorted(kb_dir.iterdir()):
                if not file_path.is_file() or not is_supported_file(file_path.name):
                    continue
                key = (kb_id, file_path.name)
                disk_keys.add(key)
                mtime = int(file_path.stat().st_mtime)
                if not force_rebuild and indexed_mtimes.get(key) == mtime:
                    continue
                self._index_single_file(kb_id, file_path)

        # 清理磁盘已不存在但 ChromaDB 仍残留的孤儿文档
        for kb_id, doc_name in set(indexed_mtimes.keys()) - disk_keys:
            self._remove_document_vectors(kb_id, doc_name)

        print(
            f"[INFO] ChromaDB RAG index ready: {len(self.knowledge_bases)} KBs, "
            f"{self._collection.count()} chunks ({embedding_service.mode} mode, dir={self.persist_dir})"
        )

    def _get_indexed_file_mtimes(self) -> Dict[tuple[str, str], int]:
        if self._collection.count() == 0:
            return {}
        data = self._collection.get(include=["metadatas"])
        mtimes: Dict[tuple[str, str], int] = {}
        for meta in data.get("metadatas") or []:
            if not meta:
                continue
            kb_id = meta.get("knowledge_base_id")
            doc_name = meta.get("document_name")
            if kb_id and doc_name:
                mtimes[(kb_id, doc_name)] = int(meta.get("file_mtime", 0))
        return mtimes

    def _index_single_file(
        self,
        kb_id: str,
        file_path: Path,
        document_name: Optional[str] = None,
        raise_on_error: bool = False,
    ) -> int:
        """先解析、分块并向量化，确认成功后再 upsert 并清理多余旧 chunk，防止失败时丢失旧索引"""
        kb_name = self.knowledge_bases[kb_id]["name"]
        doc_name = document_name or file_path.name

        try:
            content = extract_text_from_file(file_path)
            chunks = split_text(content, settings.CHUNK_SIZE, settings.CHUNK_OVERLAP)
            vectors = embedding_service.embed(chunks) if chunks else None
        except Exception as exc:
            if raise_on_error:
                raise
            print(f"[WARN] Skip unreadable/unembeddable file {doc_name}: {exc}")
            return 0

        existing_ids = self._get_document_chunk_ids(kb_id, doc_name)
        if not chunks:
            if existing_ids:
                self._collection.delete(ids=existing_ids)
            return 0

        doc_id = _make_doc_id(kb_id, doc_name)
        mtime = int(file_path.stat().st_mtime)
        ids = [f"{doc_id}_chunk_{idx}" for idx in range(len(chunks))]
        metadatas = [
            {
                "document_id": doc_id,
                "document_name": doc_name,
                "knowledge_base_id": kb_id,
                "knowledge_base_name": kb_name,
                "chunk_index": idx,
                "total_chunks": len(chunks),
                "file_mtime": mtime,
            }
            for idx in range(len(chunks))
        ]
        self._collection.upsert(
            ids=ids,
            documents=chunks,
            embeddings=vectors.tolist(),
            metadatas=metadatas,
        )

        stale_ids = [cid for cid in existing_ids if cid not in set(ids)]
        if stale_ids:
            self._collection.delete(ids=stale_ids)
        return len(chunks)

    def _get_document_chunk_ids(self, kb_id: str, document_name: str) -> List[str]:
        if self._collection.count() == 0:
            return []
        data = self._collection.get(
            where={"$and": [{"knowledge_base_id": kb_id}, {"document_name": document_name}]},
            include=[],
        )
        return list(data.get("ids") or [])

    def _remove_document_vectors(self, kb_id: str, document_name: str):
        if self._collection.count() == 0:
            return
        self._collection.delete(
            where={"$and": [{"knowledge_base_id": kb_id}, {"document_name": document_name}]}
        )

    def _chunk_counts_for_kb(self, kb_id: str) -> Dict[str, int]:
        if self._collection.count() == 0:
            return {}
        data = self._collection.get(where={"knowledge_base_id": kb_id}, include=["metadatas"])
        counts: Dict[str, int] = {}
        for meta in data.get("metadatas") or []:
            name = meta.get("document_name") if meta else None
            if name:
                counts[name] = counts.get(name, 0) + 1
        return counts

    # ==================== 知识库 CRUD ====================

    def list_knowledge_bases(self) -> List[dict]:
        result = []
        for kb_id, kb_info in self.knowledge_bases.items():
            docs = self.list_documents(kb_id)
            result.append({
                **kb_info,
                "document_count": len(docs),
                "total_chunks": sum(d["chunk_count"] for d in docs),
                "storage_bytes": sum(d["file_size"] for d in docs),
            })
        return result

    def create_knowledge_base(self, kb_id: str, name: str, description: str, kb_type: str) -> dict:
        if not re.fullmatch(r"[a-zA-Z0-9_-]{2,40}", kb_id):
            raise ValueError("知识库 ID 需为 2-40 位字母、数字、下划线或短横线")
        if kb_id in self.knowledge_bases:
            raise ValueError(f"知识库 ID '{kb_id}' 已存在")

        now = _now_str()
        kb = {
            "id": kb_id,
            "name": name,
            "description": description,
            "type": kb_type,
            "created_at": now,
            "updated_at": now,
        }
        (self.base_dir / kb_id).mkdir(parents=True, exist_ok=True)
        self.knowledge_bases[kb_id] = kb
        self._save_metadata()
        return {**kb, "document_count": 0, "total_chunks": 0, "storage_bytes": 0}

    def update_knowledge_base(
        self,
        kb_id: str,
        name: Optional[str] = None,
        description: Optional[str] = None,
        kb_type: Optional[str] = None,
    ) -> dict:
        if kb_id not in self.knowledge_bases:
            raise KeyError("知识库不存在")
        kb = self.knowledge_bases[kb_id]
        if name is not None:
            kb["name"] = name
        if description is not None:
            kb["description"] = description
        if kb_type is not None:
            kb["type"] = kb_type
        kb["updated_at"] = _now_str()
        self._save_metadata()

        if name is not None and self._collection.count() > 0:
            existing = self._collection.get(where={"knowledge_base_id": kb_id}, include=["metadatas"])
            ids = existing.get("ids") or []
            metadatas = existing.get("metadatas") or []
            if ids:
                updated_metas = [{**m, "knowledge_base_name": kb["name"]} for m in metadatas]
                self._collection.update(ids=ids, metadatas=updated_metas)
        return kb

    def delete_knowledge_base(self, kb_id: str):
        if kb_id not in self.knowledge_bases:
            raise KeyError("知识库不存在")

        if self._collection.count() > 0:
            self._collection.delete(where={"knowledge_base_id": kb_id})

        kb_dir = self.base_dir / kb_id
        if kb_dir.exists():
            shutil.rmtree(kb_dir)
        del self.knowledge_bases[kb_id]
        self._save_metadata()

    # ==================== 文档管理 ====================

    def list_documents(self, kb_id: str) -> List[dict]:
        if kb_id not in self.knowledge_bases:
            raise KeyError("知识库不存在")
        kb_dir = self.base_dir / kb_id
        if not kb_dir.exists():
            return []

        chunk_counts = self._chunk_counts_for_kb(kb_id)
        docs = []
        for file_path in sorted(kb_dir.iterdir()):
            if not file_path.is_file() or not is_supported_file(file_path.name):
                continue
            stat = file_path.stat()
            docs.append({
                "id": _make_doc_id(kb_id, file_path.name),
                "name": file_path.name,
                "knowledge_base_id": kb_id,
                "file_path": str(file_path),
                "file_size": stat.st_size,
                "chunk_count": chunk_counts.get(file_path.name, 0),
                "status": "completed",
                "created_at": datetime.fromtimestamp(stat.st_ctime).strftime("%Y-%m-%d %H:%M:%S"),
                "updated_at": datetime.fromtimestamp(stat.st_mtime).strftime("%Y-%m-%d %H:%M:%S"),
            })
        return docs

    def get_document_content(self, kb_id: str, document_name: str) -> Optional[dict]:
        if kb_id not in self.knowledge_bases:
            raise KeyError("知识库不存在")
        safe_name = _safe_filename(document_name)
        file_path = self.base_dir / kb_id / safe_name
        if not file_path.exists():
            return None

        content = extract_text_from_file(file_path)
        chunks = self._get_document_chunks(kb_id, safe_name)
        if not chunks:
            chunks = split_text(content, settings.CHUNK_SIZE, settings.CHUNK_OVERLAP)

        return {
            "id": _make_doc_id(kb_id, safe_name),
            "name": safe_name,
            "content": content,
            "chunks": chunks,
            "metadata": {
                "chunk_count": len(chunks),
                "knowledge_base_id": kb_id,
                "file_size": file_path.stat().st_size,
            },
        }

    def _get_document_chunks(self, kb_id: str, document_name: str) -> List[str]:
        if self._collection.count() == 0:
            return []
        data = self._collection.get(
            where={"$and": [{"knowledge_base_id": kb_id}, {"document_name": document_name}]},
            include=["documents", "metadatas"],
        )
        pairs = list(zip(data.get("documents") or [], data.get("metadatas") or []))
        pairs.sort(key=lambda pair: int((pair[1] or {}).get("chunk_index", 0)))
        return [doc for doc, _ in pairs]

    def upload_document(self, kb_id: str, filename: str, content_bytes: bytes) -> dict:
        if kb_id not in self.knowledge_bases:
            raise KeyError("知识库不存在")
        safe_name = _safe_filename(filename)
        if not is_supported_file(safe_name):
            raise ValueError("仅支持 PDF、TXT、Markdown(.md)、Word(.docx) 格式")
        if len(content_bytes) > settings.MAX_UPLOAD_SIZE_BYTES:
            raise ValueError("单个文件大小不能超过 50MB")

        kb_dir = self.base_dir / kb_id
        kb_dir.mkdir(parents=True, exist_ok=True)
        file_path = kb_dir / safe_name
        temp_path = kb_dir / f".tmp_{uuid.uuid4().hex}_{safe_name}"

        # 先写入临时文件并完成解析和向量化，成功后再原子替换目标文件
        temp_path.write_bytes(content_bytes)
        try:
            chunk_count = self._index_single_file(
                kb_id, temp_path, document_name=safe_name, raise_on_error=True
            )
            os.replace(temp_path, file_path)
        except Exception:
            if temp_path.exists():
                temp_path.unlink()
            raise

        self.knowledge_bases[kb_id]["updated_at"] = _now_str()
        self._save_metadata()

        stat = file_path.stat()
        return {
            "id": _make_doc_id(kb_id, safe_name),
            "name": safe_name,
            "knowledge_base_id": kb_id,
            "file_size": stat.st_size,
            "chunk_count": chunk_count,
            "status": "completed",
            "updated_at": self.knowledge_bases[kb_id]["updated_at"],
        }

    def delete_document(self, kb_id: str, document_name: str):
        if kb_id not in self.knowledge_bases:
            raise KeyError("知识库不存在")
        safe_name = _safe_filename(document_name)
        file_path = self.base_dir / kb_id / safe_name
        if not file_path.exists():
            raise FileNotFoundError("文档不存在")

        file_path.unlink()
        self._remove_document_vectors(kb_id, safe_name)
        self.knowledge_bases[kb_id]["updated_at"] = _now_str()
        self._save_metadata()

    def move_document(self, src_kb_id: str, document_name: str, target_kb_id: str) -> dict:
        if src_kb_id not in self.knowledge_bases or target_kb_id not in self.knowledge_bases:
            raise KeyError("源知识库或目标知识库不存在")
        if src_kb_id == target_kb_id:
            raise ValueError("源知识库与目标知识库相同")

        safe_name = _safe_filename(document_name)
        src_path = self.base_dir / src_kb_id / safe_name
        if not src_path.exists():
            raise FileNotFoundError("文档不存在")

        target_dir = self.base_dir / target_kb_id
        target_dir.mkdir(parents=True, exist_ok=True)
        dst_path = target_dir / safe_name
        shutil.move(str(src_path), str(dst_path))

        self._remove_document_vectors(src_kb_id, safe_name)
        chunk_count = self._index_single_file(target_kb_id, dst_path)
        now = _now_str()
        self.knowledge_bases[src_kb_id]["updated_at"] = now
        self.knowledge_bases[target_kb_id]["updated_at"] = now
        self._save_metadata()

        return {
            "name": safe_name,
            "from_kb_id": src_kb_id,
            "to_kb_id": target_kb_id,
            "chunk_count": chunk_count,
        }

    # ==================== 检索与 RAG 问答 ====================

    def search(
        self,
        query: str,
        knowledge_base_id: Optional[str] = None,
        top_k: int = 4,
        threshold: float = 0.35,
        search_type: str = "similarity",
    ) -> List[dict]:
        total = self._collection.count()
        if total == 0:
            return []
        if knowledge_base_id and knowledge_base_id not in self.knowledge_bases:
            raise KeyError("知识库不存在")

        where_filter = {"knowledge_base_id": knowledge_base_id} if knowledge_base_id else None
        # 拉取扩大候选池以支持本地重排和 MMR 多样性选择
        fetch_k = min(total, max(top_k * 4, 20))
        q_vec = embedding_service.embed([query])[0]

        res = self._collection.query(
            query_embeddings=[q_vec.tolist()],
            n_results=fetch_k,
            where=where_filter,
            include=["documents", "metadatas", "distances", "embeddings"],
        )
        ids = (res.get("ids") or [[]])[0]
        if not ids:
            return []

        docs = (res.get("documents") or [[]])[0]
        metadatas = (res.get("metadatas") or [[]])[0]
        distances = (res.get("distances") or [[]])[0]
        embeddings = np.array((res.get("embeddings") or [[]])[0], dtype=np.float32)

        cos_scores = np.array([max(0.0, 1.0 - float(d)) for d in distances], dtype=np.float32)
        final_scores = self._compute_scores(query, docs, cos_scores)
        ranked = self._select_candidates(final_scores, embeddings, top_k=top_k, search_type=search_type)

        results = []
        for idx in ranked:
            score = float(final_scores[idx])
            if score < threshold:
                continue
            meta = metadatas[idx] or {}
            results.append({
                "chunk_id": ids[idx],
                "content": docs[idx],
                "score": round(score, 4),
                "document_name": meta.get("document_name", ""),
                "knowledge_base_name": meta.get("knowledge_base_name", ""),
                "metadata": {
                    "document_id": meta.get("document_id", ""),
                    "knowledge_base_id": meta.get("knowledge_base_id", ""),
                    "chunk_index": meta.get("chunk_index", 0),
                    "total_chunks": meta.get("total_chunks", 0),
                },
            })
        return results

    def _compute_scores(
        self, query: str, docs: List[str], cos_scores: np.ndarray
    ) -> np.ndarray:
        if embedding_service.mode != "local":
            return np.clip(cos_scores, 0.0, 1.0)

        q_tokens = extract_key_tokens(query)
        if not q_tokens:
            return np.clip(cos_scores, 0.0, 1.0)

        scores = np.zeros(len(docs), dtype=np.float32)
        for pos, content in enumerate(docs):
            chunk_tokens = extract_key_tokens(content)
            overlap_ratio = len(q_tokens & chunk_tokens) / len(q_tokens)
            scores[pos] = min(1.0, 0.45 * float(cos_scores[pos]) + 0.55 * overlap_ratio)
        return scores

    def _select_candidates(
        self, scores: np.ndarray, sub_vecs: np.ndarray, top_k: int, search_type: str
    ) -> List[int]:
        if search_type != "mmr" or len(scores) <= 1:
            order = np.argsort(-scores)[:top_k]
            return [int(i) for i in order]

        norms = np.linalg.norm(sub_vecs, axis=1, keepdims=True)
        norms[norms == 0] = 1.0
        unit_vecs = sub_vecs / norms

        selected: List[int] = []
        remaining = list(range(len(scores)))
        limit = min(top_k, len(scores))
        for _ in range(limit):
            best_idx = -1
            best_mmr = -1e9
            for idx in remaining:
                relevance = float(scores[idx])
                diversity = float(np.max(unit_vecs[selected] @ unit_vecs[idx])) if selected else 0.0
                mmr_score = 0.7 * relevance - 0.3 * diversity
                if mmr_score > best_mmr:
                    best_mmr = mmr_score
                    best_idx = idx
            selected.append(best_idx)
            remaining.remove(best_idx)
        return selected

    async def ask(
        self,
        query: str,
        knowledge_base_id: Optional[str] = None,
        history: Optional[List[dict]] = None,
        top_k: int = 4,
        threshold: float = 0.3,
    ) -> dict:
        sources = self.search(
            query=query,
            knowledge_base_id=knowledge_base_id,
            top_k=top_k,
            threshold=threshold,
        )
        context_blocks = [
            f"[{i + 1}] 来源：{s['knowledge_base_name']} / {s['document_name']}\n{s['content']}"
            for i, s in enumerate(sources)
        ]
        context_text = "\n\n".join(context_blocks) if context_blocks else "未检索到直接相关的知识库内容。"

        messages = [
            {
                "role": "system",
                "content": (
                    "你是电商平台知识库问答助手。请严格依据提供的参考资料回答用户问题，"
                    "在回答末尾标注引用来源文件名；若资料中未提及，请诚实告知。"
                ),
            }
        ]
        if history:
            messages.extend(history[-6:])
        messages.append({
            "role": "user",
            "content": f"参考资料：\n{context_text}\n\n用户问题：{query}",
        })

        llm_reply = await llm_client.chat(messages)
        if llm_reply:
            return {"answer": llm_reply, "sources": sources, "mode": "llm"}

        fallback = self._synthesize_local_answer(query, sources)
        return {"answer": fallback, "sources": sources, "mode": "local"}

    def _synthesize_local_answer(self, query: str, sources: List[dict]) -> str:
        if not sources:
            return f"抱歉，知识库中暂未检索到与“{query}”直接相关的资料，请换个关键词或联系人工客服。"

        top_snippets = []
        cited_docs = []
        for src in sources[:3]:
            snippet = src["content"].strip()
            if len(snippet) > 450:
                snippet = snippet[:450] + "..."
            top_snippets.append(snippet)
            doc_label = f"{src['knowledge_base_name']}《{src['document_name']}》"
            if doc_label not in cited_docs:
                cited_docs.append(doc_label)

        body = "\n\n".join(top_snippets)
        refs = "、".join(cited_docs)
        return f"根据知识库资料，为您整理相关信息如下：\n\n{body}\n\n参考来源：{refs}"

    def get_stats(self) -> dict:
        kbs = self.list_knowledge_bases()
        return {
            "knowledge_base_count": len(kbs),
            "total_documents": sum(kb["document_count"] for kb in kbs),
            "total_chunks_file": sum(kb["total_chunks"] for kb in kbs),
            "total_chunks_db": self._collection.count(),
            "storage_bytes": sum(kb["storage_bytes"] for kb in kbs),
            "vector_store": "chromadb",
            "persist_dir": str(self.persist_dir),
            "embedding_mode": embedding_service.mode,
            "llm_configured": llm_client.is_configured,
            "knowledge_bases": kbs,
        }


rag_engine = RAGEngine()
