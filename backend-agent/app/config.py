"""
Agent 服务配置管理
"""
import os
from pathlib import Path
from typing import Optional
from pydantic_settings import BaseSettings, SettingsConfigDict


AGENT_ROOT = Path(__file__).resolve().parents[1]
REPO_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_KB_DIR = str(REPO_ROOT / "knowledge_base")
DEFAULT_CHROMA_DIR = str(AGENT_ROOT / "chroma_db")
DEFAULT_AGENT_CONFIG_FILE = str(AGENT_ROOT / "agent_configs.json")


class Settings(BaseSettings):
    AGENT_APP_NAME: str = "智能客服 Agent 系统"
    AGENT_APP_VERSION: str = "2.0.0"
    AGENT_PORT: int = 8001
    DEBUG: bool = True

    ESHOP_API_BASE_URL: str = "http://localhost:8000"

    DB_HOST: str = "localhost"
    DB_PORT: int = 3306
    DB_USER: str = "root"
    DB_PASSWORD: str = "123456"
    DB_NAME: str = "shop"
    AGENT_DB_URL: Optional[str] = None

    KNOWLEDGE_BASE_DIR: str = ""
    CHROMA_PERSIST_DIR: str = ""
    CHROMA_COLLECTION_NAME: str = "knowledge_base"
    AGENT_CONFIG_FILE: str = ""

    DEEPSEEK_API_KEY: Optional[str] = None
    DEEPSEEK_MODEL: str = "deepseek-chat"
    DEEPSEEK_BASE_URL: str = "https://api.deepseek.com"

    DASHSCOPE_API_KEY: Optional[str] = None
    DASHSCOPE_BASE_URL: str = "https://dashscope.aliyuncs.com/compatible-mode/v1"
    EMBEDDING_MODEL: str = "text-embedding-v2"

    OPENAI_API_KEY: Optional[str] = None
    OPENAI_API_BASE: str = "https://api.openai.com/v1"

    SECRET_KEY: str = "your-secret-key-change-this-in-production"
    ALGORITHM: str = "HS256"

    CORS_ORIGINS: str = "http://localhost:5173,http://localhost:5174,http://localhost:5175,http://localhost:3000"

    MAX_UPLOAD_SIZE_BYTES: int = 50 * 1024 * 1024
    CHUNK_SIZE: int = 1000
    CHUNK_OVERLAP: int = 200
    MEMORY_WINDOW_MESSAGES: int = 12

    # AEM 智能体监控中台配置（AEM_URL 留空则不开启上报）
    AEM_URL: str = ""
    AEM_API_KEY: str = "aem-dev-api-key"
    AEM_PROJECT_ID: str = ""
    AEM_PROJECT_CODE: str = "eshop-data-center"
    AEM_AGENT_VERSION: str = "v2.0.0"

    @property
    def database_url(self) -> str:
        if self.AGENT_DB_URL:
            return self.AGENT_DB_URL
        return (
            f"mysql+pymysql://{self.DB_USER}:{self.DB_PASSWORD}"
            f"@{self.DB_HOST}:{self.DB_PORT}/{self.DB_NAME}?charset=utf8mb4"
        )

    @property
    def knowledge_base_path(self) -> Path:
        if self.KNOWLEDGE_BASE_DIR:
            return Path(self.KNOWLEDGE_BASE_DIR).resolve()
        return Path(DEFAULT_KB_DIR).resolve()

    @property
    def chroma_persist_path(self) -> Path:
        if self.CHROMA_PERSIST_DIR:
            return Path(self.CHROMA_PERSIST_DIR).resolve()
        return Path(DEFAULT_CHROMA_DIR).resolve()

    @property
    def agent_config_path(self) -> Path:
        if self.AGENT_CONFIG_FILE:
            return Path(self.AGENT_CONFIG_FILE).resolve()
        return Path(DEFAULT_AGENT_CONFIG_FILE).resolve()

    @property
    def cors_origins_list(self) -> list[str]:
        return [origin.strip() for origin in self.CORS_ORIGINS.split(",") if origin.strip()]

    @property
    def aem_project_id_int(self) -> Optional[int]:
        raw = self.AEM_PROJECT_ID.strip()
        return int(raw) if raw.isdigit() else None

    model_config = SettingsConfigDict(
        env_file=os.path.join(os.path.dirname(os.path.dirname(__file__)), ".env"),
        case_sensitive=True,
        extra="ignore",
    )


settings = Settings()
