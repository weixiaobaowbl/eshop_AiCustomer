"""
知识库服务层
负责文档加载、分块、向量化和检索
"""
import os
import sys
import hashlib
from typing import List, Dict, Optional
from datetime import datetime
import chromadb
from chromadb.config import Settings
import openai
from dotenv import load_dotenv

# 设置控制台编码
if sys.platform == 'win32':
    import io
    sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8', errors='replace')
    sys.stderr = io.TextIOWrapper(sys.stderr.buffer, encoding='utf-8', errors='replace')

# 加载环境变量
load_dotenv()

# 知识库根目录
KNOWLEDGE_BASE_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', 'knowledge_base'))

# ChromaDB 配置
CHROMA_HOST = os.getenv('CHROMA_HOST', 'localhost')
CHROMA_PORT = int(os.getenv('CHROMA_PORT', '8000'))
CHROMA_COLLECTION = os.getenv('CHROMA_COLLECTION', 'knowledge_base')

# OpenAI API 配置（用于 Embedding）
OPENAI_API_KEY = os.getenv('OPENAI_API_KEY', '')
OPENAI_API_BASE = os.getenv('OPENAI_API_BASE', 'https://api.openai.com/v1')

# 文本分块配置
CHUNK_SIZE = 1000  # 每块大小（字符数）
CHUNK_OVERLAP = 200  # 重叠大小


class KnowledgeService:
    """知识库服务"""

    def __init__(self):
        """初始化知识库服务"""
        # 初始化 ChromaDB 客户端（使用内存模式）
        print("[INFO] Initializing ChromaDB (memory mode)...")
        self.chroma_client = chromadb.Client(Settings(
            allow_reset=True,
            anonymized_telemetry=False
        ))
        print("[INFO] ChromaDB initialized successfully")

        # 获取或创建集合
        self.collection = self.chroma_client.get_or_create_collection(
            name=CHROMA_COLLECTION,
            metadata={"hnsw:space": "cosine"}
        )

        # 知识库元数据
        self.knowledge_bases = {
            'product': {
                'id': 'product',
                'name': '产品知识库',
                'description': '存储产品手册、功能介绍、价格表等',
                'type': 'product',
                'created_at': '2026-10-15 10:00:00',
                'updated_at': '2026-10-20 15:30:00'
            },
            'aftersales': {
                'id': 'aftersales',
                'name': '售后知识库',
                'description': '存储退换货政策、维修流程、投诉处理等',
                'type': 'aftersales',
                'created_at': '2026-10-16 10:00:00',
                'updated_at': '2026-10-19 14:20:00'
            },
            'technical': {
                'id': 'technical',
                'name': '技术知识库',
                'description': '存储技术文档、故障案例、操作手册等',
                'type': 'technical',
                'created_at': '2026-10-17 10:00:00',
                'updated_at': '2026-10-20 16:45:00'
            }
        }

    def load_markdown_file(self, file_path: str) -> str:
        """加载 Markdown 文件"""
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                return f.read()
        except Exception as e:
            print(f"[ERROR] Failed to load file {file_path}: {e}")
            return ""

    def split_text(self, text: str, chunk_size: int = CHUNK_SIZE, overlap: int = CHUNK_OVERLAP) -> List[str]:
        """
        文本分块
        :param text: 原始文本
        :param chunk_size: 每块大小
        :param overlap: 重叠大小
        :return: 文本块列表
        """
        chunks = []
        start = 0
        text_length = len(text)

        while start < text_length:
            end = min(start + chunk_size, text_length)
            chunk = text[start:end]
            chunks.append(chunk)

            # 移动起始位置，考虑重叠
            start += chunk_size - overlap

            # 如果已经到达末尾，停止
            if end >= text_length:
                break

        return chunks

    def generate_embedding(self, texts: List[str]) -> List[List[float]]:
        """
        生成文本向量
        :param texts: 文本列表
        :return: 向量列表
        """
        if not OPENAI_API_KEY:
            # 如果没有配置 API Key，使用随机向量（仅用于测试）
            print("[WARN] OPENAI_API_KEY not configured, using random vectors")
            return [[float(i % 100) / 100 for i in range(1536)] for _ in texts]

        try:
            client = openai.OpenAI(
                api_key=OPENAI_API_KEY,
                base_url=OPENAI_API_BASE
            )
            response = client.embeddings.create(
                model="text-embedding-ada-002",
                input=texts
            )
            return [item.embedding for item in response.data]
        except Exception as e:
            print(f"[ERROR] Failed to generate embeddings: {e}")
            # 返回随机向量
            return [[float(i % 100) / 100 for i in range(1536)] for _ in texts]

    def generate_file_hash(self, file_path: str) -> str:
        """生成文件哈希值"""
        with open(file_path, 'rb') as f:
            return hashlib.md5(f.read()).hexdigest()

    def load_all_documents(self):
        """加载所有文档到向量数据库"""
        print("\n[INFO] Starting to load knowledge base documents...")

        for kb_type, kb_info in self.knowledge_bases.items():
            kb_dir = os.path.join(KNOWLEDGE_BASE_DIR, kb_type)
            if not os.path.exists(kb_dir):
                print(f"[WARN] Knowledge base directory not found: {kb_dir}")
                continue

            print(f"\n[INFO] Loading knowledge base: {kb_info['name']}")

            for filename in os.listdir(kb_dir):
                if not filename.endswith('.md'):
                    continue

                file_path = os.path.join(kb_dir, filename)
                print(f"  [INFO] Processing file: {filename}")

                # 加载文件内容
                content = self.load_markdown_file(file_path)
                if not content:
                    continue

                # 文本分块
                chunks = self.split_text(content)
                print(f"    [INFO] Chunks: {len(chunks)}")

                # 生成向量
                embeddings = self.generate_embedding(chunks)

                # 生成文档 ID
                doc_id = f"{kb_type}_{filename.replace('.md', '')}"

                # 存储到 ChromaDB
                ids = [f"{doc_id}_chunk_{i}" for i in range(len(chunks))]
                metadatas = [{
                    'document_id': doc_id,
                    'document_name': filename,
                    'knowledge_base_id': kb_type,
                    'knowledge_base_name': kb_info['name'],
                    'chunk_index': i,
                    'total_chunks': len(chunks)
                } for i in range(len(chunks))]

                self.collection.add(
                    ids=ids,
                    embeddings=embeddings,
                    documents=chunks,
                    metadatas=metadatas
                )

                print(f"    [INFO] Stored {len(chunks)} chunks")

        print(f"\n[INFO] Knowledge base loaded successfully! Total {self.collection.count()} chunks\n")

    def get_knowledge_bases(self) -> List[Dict]:
        """获取所有知识库列表"""
        result = []

        for kb_type, kb_info in self.knowledge_bases.items():
            # 统计文档数量
            kb_dir = os.path.join(KNOWLEDGE_BASE_DIR, kb_type)
            doc_count = 0
            total_chunks = 0

            if os.path.exists(kb_dir):
                for filename in os.listdir(kb_dir):
                    if filename.endswith('.md'):
                        doc_count += 1
                        # 计算块数
                        file_path = os.path.join(kb_dir, filename)
                        content = self.load_markdown_file(file_path)
                        chunks = self.split_text(content)
                        total_chunks += len(chunks)

            result.append({
                **kb_info,
                'document_count': doc_count,
                'total_chunks': total_chunks
            })

        return result

    def get_documents(self, knowledge_base_id: str) -> List[Dict]:
        """获取知识库的文档列表"""
        kb_dir = os.path.join(KNOWLEDGE_BASE_DIR, knowledge_base_id)
        if not os.path.exists(kb_dir):
            return []

        kb_info = self.knowledge_bases.get(knowledge_base_id, {})
        documents = []

        for filename in os.listdir(kb_dir):
            if not filename.endswith('.md'):
                continue

            file_path = os.path.join(kb_dir, filename)
            stat = os.stat(file_path)

            # 计算块数
            content = self.load_markdown_file(file_path)
            chunks = self.split_text(content)

            # 生成文档 ID
            doc_id = f"{knowledge_base_id}_{filename.replace('.md', '')}"

            documents.append({
                'id': doc_id,
                'name': filename,
                'knowledge_base_id': knowledge_base_id,
                'file_path': file_path,
                'file_size': stat.st_size,
                'chunk_count': len(chunks),
                'status': 'completed',
                'created_at': datetime.fromtimestamp(stat.st_ctime).strftime('%Y-%m-%d %H:%M:%S'),
                'updated_at': datetime.fromtimestamp(stat.st_mtime).strftime('%Y-%m-%d %H:%M:%S')
            })

        return documents

    def get_document_content(self, knowledge_base_id: str, document_name: str) -> Optional[Dict]:
        """获取文档内容"""
        file_path = os.path.join(KNOWLEDGE_BASE_DIR, knowledge_base_id, document_name)
        if not os.path.exists(file_path):
            return None

        content = self.load_markdown_file(file_path)
        chunks = self.split_text(content)

        doc_id = f"{knowledge_base_id}_{document_name.replace('.md', '')}"

        return {
            'id': doc_id,
            'name': document_name,
            'content': content,
            'chunks': chunks,
            'metadata': {
                'chunk_count': len(chunks),
                'knowledge_base_id': knowledge_base_id
            }
        }

    def search(self, query: str, knowledge_base_id: Optional[str] = None, top_k: int = 4, threshold: float = 0.7) -> List[Dict]:
        """
        检索知识库
        :param query: 查询文本
        :param knowledge_base_id: 知识库 ID（可选，不指定则搜索所有）
        :param top_k: 返回结果数量
        :param threshold: 相似度阈值
        :return: 检索结果列表
        """
        # 生成查询向量
        query_embedding = self.generate_embedding([query])[0]

        # 构建过滤条件
        where_filter = None
        if knowledge_base_id:
            where_filter = {'knowledge_base_id': knowledge_base_id}

        # 查询
        results = self.collection.query(
            query_embeddings=[query_embedding],
            n_results=top_k,
            where=where_filter,
            include=['documents', 'metadatas', 'distances']
        )

        # 格式化结果
        search_results = []
        if results and results['ids'] and results['ids'][0]:
            for i, doc_id in enumerate(results['ids'][0]):
                distance = results['distances'][0][i] if results['distances'] else 0
                score = 1 - distance  # 转换为相似度分数
                content = results['documents'][0][i] if results['documents'] else ''
                metadata = results['metadatas'][0][i] if results['metadatas'] else {}

                # 过滤低于阈值的结果
                if score < threshold:
                    continue

                search_results.append({
                    'chunk_id': doc_id,
                    'content': content,
                    'score': score,
                    'document_name': metadata.get('document_name', ''),
                    'knowledge_base_name': metadata.get('knowledge_base_name', ''),
                    'metadata': metadata
                })

        return search_results


# 全局知识库服务实例
knowledge_service = KnowledgeService()
