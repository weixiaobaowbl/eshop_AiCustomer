"""
电商平台 FastAPI 主入口文件（Port 8000）
智能客服 Agent 与 RAG 知识库服务已独立拆分至 backend-agent（Port 8001）
"""
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import uvicorn

from app.api import (
    after_sales,
    auth,
    conversations,
    dashboard,
    logistics,
    orders,
    payments,
    products,
    user_behavior,
    users,
)

app = FastAPI(
    title="电商平台 API",
    description="全栈电商业务平台数据中心服务",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:5173",
        "http://localhost:5174",
        "http://localhost:5175",
        "http://localhost:3000",
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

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


@app.get("/")
async def root():
    return {
        "message": "欢迎使用电商平台 API",
        "version": "1.0.0",
        "status": "running",
    }


@app.get("/health")
async def health_check():
    return {"status": "healthy"}


if __name__ == "__main__":
    uvicorn.run("app.main:app", host="0.0.0.0", port=8000, reload=True)
