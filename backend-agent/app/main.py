"""
智能客服 Agent 系统 FastAPI 主入口（Port 8001）
"""
from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import uvicorn

from app.config import settings
from app.database import ensure_tables
from app.core.aem_telemetry import aem_reporter
from app.core.rag_engine import rag_engine
import app.tools.eshop_tools  # noqa: F401 触发工具注册
from app.api import agents, analysis, conversations, knowledge, monitor


@asynccontextmanager
async def lifespan(_app: FastAPI):
    ensure_tables()
    rag_engine.load_all_documents()
    yield
    aem_reporter.close()


app = FastAPI(
    title=settings.AGENT_APP_NAME,
    description="电商智能客服多 Agent 协作（LangGraph + Function Calling + SSE）与 ChromaDB 持久化 RAG 服务",
    version=settings.AGENT_APP_VERSION,
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins_list,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(knowledge.router, prefix="/api/knowledge", tags=["知识库与 RAG"])
app.include_router(agents.router, prefix="/api/agents", tags=["多 Agent 对话与配置"])
app.include_router(analysis.router, prefix="/api/analysis", tags=["数据分析 Agent"])
app.include_router(conversations.router, prefix="/api/conversations", tags=["会话管理"])
app.include_router(monitor.router, prefix="/api/monitor", tags=["系统监控与日志"])


@app.get("/")
async def root():
    return {
        "message": "欢迎使用智能客服 Agent 系统 API",
        "version": settings.AGENT_APP_VERSION,
        "status": "running",
    }


@app.get("/health")
async def health_check():
    return {"status": "healthy", "port": settings.AGENT_PORT}


if __name__ == "__main__":
    uvicorn.run("app.main:app", host="0.0.0.0", port=settings.AGENT_PORT, reload=True)
