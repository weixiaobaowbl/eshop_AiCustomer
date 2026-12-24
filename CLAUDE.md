# CLAUDE.md

本文件为 Claude Code (claude.ai/code) 在本仓库中工作时提供指导。

## 项目概述

电商平台 - 全栈电商业务平台 + 智能客服 Agent 系统

基于 FastAPI + Vue 3 的全栈电商数据中心平台，集成智能客服功能，包括商品管理、订单管理、用户管理、支付、售后、物流跟踪、用户行为分析，以及基于 LangChain 和 LangGraph 的多智能体客服系统。

## 架构

### 后端 (FastAPI)
- **框架**: FastAPI + Python
- **Agent 框架**: LangChain 1.4 + LangGraph
- **数据库**: MySQL 5.7+ + SQLAlchemy ORM
- **向量数据库**: ChromaDB（用于 RAG 知识库）
- **大模型**: DeepSeek API（Agent 推理）
- **Embedding**: 阿里通义千问 3.7-text-embedding（DashScope）
- **认证**: JWT + bcrypt 密码哈希

**目录结构**:
```
backend/app/          # 电商业务平台后端（Port 8000）
├── api/              # API 路由（auth, products, orders, users, payments, logistics, after_sales, conversations, user_behavior, dashboard）
├── models/           # SQLAlchemy 数据模型
├── utils/            # 工具函数（安全、响应格式化）
├── main.py           # FastAPI 入口文件
├── config.py         # Pydantic 配置
└── database.py       # 数据库连接与会话管理

backend-agent/app/    # 智能客服 Agent 服务（Port 8001）
├── api/              # API 路由（knowledge, agents, conversations, monitor）
├── agents/           # LangGraph 路由与专业 Agent（router, base, presales, aftersales, techsupport）
├── core/             # 核心引擎（rag_engine/ChromaDB, embedding, llm_client, agent_config, tool_registry, memory_manager, monitor）
├── tools/            # LangChain StructuredTool 业务工具（eshop_tools）
├── utils/            # JWT 鉴权与统一响应
├── main.py           # FastAPI 入口文件
├── config.py         # Pydantic 配置
└── database.py       # 对话与监控日志模型
```

### 前端 (Vue 3)
- **框架**: Vue 3 + Composition API
- **UI 库**: Element Plus
- **状态管理**: Pinia
- **构建工具**: Vite
- **HTTP 客户端**: Axios + 拦截器
- **图表**: ECharts
- **Markdown 渲染**: markdown-it + highlight.js

**目录结构**:
```
frontend/src/
├── views/         # 页面组件（首页、对话、商品、订单等）
├── components/    # 可复用组件
├── api/           # API 客户端模块（按领域划分）
├── stores/        # Pinia 状态仓库（user, chat）
├── router/        # Vue Router 路由配置
├── utils/         # 工具函数
└── assets/        # 静态资源
```

## 常用命令

### 后端开发

```bash
# 进入后端目录
cd backend

# 安装依赖
pip install -r requirements.txt

# 复制环境模板并配置 API 密钥
cp .env.example .env
# 编辑 .env 填入实际的 DEEPSEEK_API_KEY 和 DASHSCOPE_API_KEY

# 启动开发服务器（自动重载）
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# 运行测试
pytest

# 测试 API 端点
curl http://localhost:8000/health
```

### 前端开发

```bash
# 进入前端目录
cd frontend

# 安装依赖
npm install

# 启动开发服务器
npm run dev

# 生产环境构建
npm run build

# 预览生产构建
npm run preview
```

### 数据库初始化

```bash
# 一键初始化（推荐）
# Windows:
bash database/setup.bat
# Linux/Mac:
bash database/setup.sh

# 或手动执行:
# 步骤1: 初始化表结构和基础数据
mysql -u root -p123456 < database/init_shop.sql

# 步骤2: 导入示例数据
mysql -u root -p123456 shop < database/sample_data.sql
```

详细文档见 `database/README.md`

## 访问地址

- 前端: http://localhost:5173（或 5174/5175）
- 电商平台后端 API: http://localhost:8000（Swagger: http://localhost:8000/docs）
- 智能客服 Agent API: http://localhost:8001（Swagger: http://localhost:8001/docs）

## 测试账号

- **管理员**: admin / admin123
- **普通用户**: user1-user8 / 123456

## 开发流程

本项目遵循 6 步开发流程（详见 `开发规则.md`）：

1. **需求分析**（30 分钟）- 设计数据结构和 API 接口
2. **后端开发**（2-4 小时）- 实现 API 端点和业务逻辑
3. **API 测试**（1 小时）- 使用 Postman/curl 测试，再进行前端集成
4. **前端开发**（2-4 小时）- 构建 UI 组件并对接 API
5. **集成测试**（1-2 小时）- 端到端测试和修复 Bug
6. **Git 提交**（30 分钟）- 代码审查和版本控制

**关键规则**: 每一步必须完成并测试后才能进入下一步。一个功能只有在 6 步全部通过后才算"完成"。

## Git 提交规范

格式: `<type>(<scope>): <subject>`

类型: feat, fix, docs, style, refactor, test, chore

范围: auth, user, product, order, chat, agent, knowledge

示例:
```bash
feat(auth): 实现用户登录功能
feat(product): 添加产品列表查询接口
fix(order): 修复价格显示错误
```

## 代码规范

### 后端 (Python)
- 函数不超过 50 行
- 使用类型提示和文档字符串
- 遵循 RESTful API 设计
- 使用 Pydantic 模型进行请求/响应校验
- 显式处理所有异常
- 禁止硬编码配置（使用 .env）

### 前端 (Vue)
- 组件不超过 300 行
- 使用 Composition API + `<script setup>`
- 统一使用 Element Plus 组件
- API 调用集中在 `api/` 目录
- 使用 Pinia 进行状态管理（不要直接使用 localStorage）
- 使用 ElMessage 实现合理的错误处理

## 关键模式

### 后端 API 响应格式
```python
# 使用标准响应函数
from app.utils.response import success_response

return success_response(data={...}, message="操作成功")
```

### 前端 API 调用
```javascript
// 所有 API 调用通过配置好的 axios 实例
import request from '@/api/request'

// API 模块导出返回 promise 的函数
export const getProducts = (params) => {
  return request.get('/products/list', { params })
}
```

### 数据库模型
```python
# SQLAlchemy 模型继承自 Base
from app.database import Base

class Product(Base):
    __tablename__ = 'products'
    # ... 字段定义
```

### 认证
```python
# 受保护的端点使用 Depends(get_current_user)
from app.api.auth import get_current_user

@router.get("/protected")
def protected_route(current_user: dict = Depends(get_current_user)):
    user_id = current_user["user_id"]
```

## 环境变量

`backend/.env` 中需要配置:
- `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME` - 数据库配置
- `DEEPSEEK_API_KEY` - 大模型 Agent 推理
- `DASHSCOPE_API_KEY` - 通义千问文本 Embedding
- `SECRET_KEY` - JWT 签名密钥（生产环境必须修改）

## 重要说明

1. **CORS 配置**: 后端默认允许 localhost:5173, 5174, 5175, 3000
2. **数据库**: MySQL 数据库名为 `shop`，端口 3306
3. **知识库**: 启动时通过 `knowledge_service.load_all_documents()` 加载
4. **Agent 系统**: 多个专业 Agent（售前、售后、技术支持）由路由 Agent 协调
5. **渐进式开发**: 一次实现一个功能，充分测试后再进行下一个

## 文档

- 需求文档: `01-需求文档-平台部分.md`
- 开发规则: `开发规则.md`
- 速查表: `开发流程速查表.md`
- 任务模板: `功能开发任务卡模板.md`
- 技术设计: `docs/` 目录包含各模块详细设计文档
