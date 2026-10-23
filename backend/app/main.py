"""
FastAPI 主入口文件
"""
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
import uvicorn

# 导入路由
from app.api import auth, users, products, orders, dashboard, knowledge, payments, after_sales, conversations, logistics, user_behavior
# from app.api import chat, products, orders, users, knowledge, agents

# 创建 FastAPI 应用
app = FastAPI(
    title="智能客服平台 API",
    description="电商业务平台 + 智能客服 Agent 系统",
    version="1.0.0"
)

# 配置 CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:5173", "http://localhost:5174", "http://localhost:5175", "http://localhost:3000"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 注册路由
app.include_router(auth.router, prefix="/api/auth", tags=["认证"])
app.include_router(users.router, prefix="/api/users", tags=["用户"])
app.include_router(products.router, prefix="/api/products", tags=["商品"])
app.include_router(orders.router, prefix="/api/orders", tags=["订单"])
app.include_router(payments.router, prefix="/api/payments", tags=["支付"])
app.include_router(after_sales.router, prefix="/api/after-sales", tags=["售后"])
app.include_router(conversations.router, prefix="/api/conversations", tags=["客服对话"])
app.include_router(logistics.router, prefix="/api/logistics", tags=["物流"])
app.include_router(user_behavior.router, prefix="/api/user-behavior", tags=["用户行为"])
app.include_router(dashboard.router, prefix="/api/dashboard", tags=["统计"])
app.include_router(knowledge.router, prefix="/api/knowledge", tags=["知识库"])
# app.include_router(chat.router, prefix="/api/chat", tags=["聊天"])
# app.include_router(products.router, prefix="/api/products", tags=["产品"])
# app.include_router(orders.router, prefix="/api/orders", tags=["订单"])
# app.include_router(users.router, prefix="/api/users", tags=["用户"])
# app.include_router(agents.router, prefix="/api/agents", tags=["Agent"])


@app.on_event("startup")
async def startup_event():
    """应用启动时加载知识库"""
    from app.services.knowledge_service import knowledge_service
    print("\n[INFO] Starting knowledge base service...")
    try:
        knowledge_service.load_all_documents()
        print("[INFO] Knowledge base service started successfully!\n")
    except Exception as e:
        print(f"[ERROR] Failed to start knowledge base service: {e}\n")

@app.get("/")
async def root():
    """根路径"""
    return {
        "message": "欢迎使用智能客服平台 API",
        "version": "1.0.0",
        "status": "running"
    }

@app.get("/health")
async def health_check():
    """健康检查"""
    return {"status": "healthy"}

if __name__ == "__main__":
    uvicorn.run(
        "app.main:app",
        host="0.0.0.0",
        port=8000,
        reload=True
    )
