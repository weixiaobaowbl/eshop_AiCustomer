# 电商平台

一个功能完整的电商平台，集成了智能客服 Agent 系统。

## 项目介绍

本项目是一个前后端分离的电商平台，包含完整的电商业务功能和智能客服 Agent 系统。后端采用 FastAPI + LangChain 构建，前端使用 Vue 3 + Element Plus 开发。

## 技术栈

### 后端
- **框架**: FastAPI
- **AI Agent**: LangChain 1.4 + LangGraph
- **数据库**: MySQL 5.7+
- **向量数据库**: ChromaDB
- **LLM**: DeepSeek API
- **Embedding**: 阿里云 Qwen 3.7-text-embedding

### 前端
- **框架**: Vue 3 (Composition API)
- **UI 库**: Element Plus
- **状态管理**: Pinia
- **构建工具**: Vite
- **图表**: ECharts
- **路由**: Vue Router

## 项目结构

```
├── backend/                 # 后端项目
│   ├── app/
│   │   ├── api/            # API 路由
│   │   │   ├── auth.py     # 认证接口
│   │   │   ├── products.py # 产品管理
│   │   │   ├── orders.py   # 订单管理
│   │   │   ├── payments.py # 支付管理
│   │   │   ├── logistics.py # 物流管理
│   │   │   ├── after_sales.py # 售后管理
│   │   │   ├── knowledge.py   # 知识库
│   │   │   ├── conversations.py # 对话管理
│   │   │   ├── dashboard.py   # 统计面板
│   │   │   └── user_behavior.py # 用户行为
│   │   ├── models/         # 数据模型
│   │   ├── services/       # 业务逻辑
│   │   ├── tools/          # Agent 工具
│   │   └── utils/          # 工具函数
│   └── requirements.txt    # 依赖
│
├── database/               # 数据库脚本
│   ├── init_shop.sql       # 表结构初始化
│   ├── sample_data.sql     # 示例数据
│   ├── setup.sh            # Linux/Mac 一键脚本
│   └── setup.bat           # Windows 一键脚本
│
├── frontend/               # 前端项目
│   ├── src/
│   │   ├── api/            # API 请求
│   │   ├── views/          # 页面组件
│   │   ├── stores/         # Pinia 状态
│   │   ├── router/         # 路由配置
│   │   └── components/     # 公共组件
│   └── package.json
│
└── start.sh / start.bat    # 启动脚本
```

## 核心功能

### 电商业务平台
- **产品管理**: 产品列表、分类、搜索、详情
- **购物车**: 添加、修改数量、删除商品
- **订单管理**: 创建订单、订单列表、订单详情、取消订单
- **支付模拟**: 支付创建、支付确认
- **物流管理**: 物流查询、物流列表
- **售后管理**: 售后申请、售后处理、售后完成
- **用户中心**: 个人资料、收货地址、密码修改

### 智能客服 Agent 系统
- **RAG 知识库**: 基于向量检索的问答系统
- **多 Agent 协作**: 售前咨询、售后支持、技术支持
- **Agent 工具调用**: 订单查询、产品推荐、退款处理
- **对话管理**: 会话列表、历史记录
- **监控面板**: 统计数据、运营分析

## 快速开始

### 前置要求

- Python 3.8+
- Node.js 16+
- MySQL 5.7+
- API Key:
  - [DeepSeek API Key](https://platform.deepseek.com/)
  - [阿里云 DashScope API Key](https://dashscope.console.aliyun.com/)

### 1. 初始化数据库

```bash
# 一键初始化（推荐）
bash database/setup.sh    # Linux/Mac
bash database/setup.bat   # Windows

# 或手动执行
mysql -u root -p123456 < database/init_shop.sql
mysql -u root -p123456 shop < database/sample_data.sql
```

### 2. 启动后端

```bash
cd backend

# 创建虚拟环境（推荐）
python -m venv venv
source venv/bin/activate  # Linux/Mac
# 或 venv\Scripts\activate  # Windows

# 安装依赖
pip install -r requirements.txt

# 配置环境变量
cp .env.example .env
# 编辑 .env 文件，填入 API Key

# 启动服务
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

### 3. 启动前端

```bash
cd frontend

# 安装依赖
npm install

# 启动开发服务器
npm run dev
```

### 4. 访问应用

- 前端界面: http://localhost:5173
- 后端 API 文档: http://localhost:8000/docs
- 数据库: MySQL shop@localhost:3306

### 快速启动（脚本）

```bash
# Linux/Mac
./start.sh

# Windows
start.bat
```

## API 接口概览

### 认证
- `POST /api/auth/login` - 用户登录
- `POST /api/auth/register` - 用户注册
- `GET /api/auth/info` - 获取用户信息

### 产品
- `GET /api/products/list` - 产品列表
- `GET /api/products/{id}` - 产品详情
- `POST /api/products/` - 创建产品（管理员）
- `PUT /api/products/{id}` - 更新产品（管理员）
- `DELETE /api/products/{id}` - 删除产品（管理员）

### 订单
- `GET /api/orders/list` - 订单列表
- `GET /api/orders/{id}` - 订单详情
- `POST /api/orders/checkout` - 创建订单
- `POST /api/orders/{id}/cancel` - 取消订单

### 购物车
- `GET /api/orders/cart/list` - 购物车列表
- `POST /api/orders/cart/add` - 加入购物车
- `PUT /api/orders/cart/{id}` - 更新数量
- `DELETE /api/orders/cart/{id}` - 删除商品

### 知识库
- `GET /api/knowledge/` - 知识库列表
- `POST /api/knowledge/search` - 知识检索
- `GET /api/knowledge/stats` - 知识库统计

### 对话
- `GET /api/conversations/list` - 对话列表
- `GET /api/conversations/{id}` - 对话详情
- `GET /api/conversations/stats/overview` - 对话统计

## 开发规范

### 后端 (Python)
- 遵循 PEP 8 代码规范
- 使用 Pydantic 进行数据校验
- 使用 SQLAlchemy ORM
- API 响应使用统一格式

### 前端 (Vue)
- 使用 Composition API
- 组件命名使用大驼峰
- 状态管理使用 Pinia
- API 请求封装在 `src/api/` 目录

## 页面说明

| 页面 | 路径 | 说明 |
|------|------|------|
| 首页 | `/` | 商品列表、轮播图 |
| 登录 | `/login` | 用户登录 |
| 注册 | `/register` | 用户注册 |
| 产品详情 | `/product/:id` | 产品详情页 |
| 购物车 | `/cart` | 购物车管理 |
| 结算 | `/checkout` | 订单确认 |
| 订单列表 | `/orders` | 订单管理 |
| 订单详情 | `/order/:id` | 订单详情 |
| 支付 | `/payment/:orderId` | 支付页面 |
| 物流 | `/logistics` | 物流查询 |
| 售后 | `/after-sales` | 售后管理 |
| 客服聊天 | `/chat` | AI 客服对话 |
| 知识库 | `/knowledge` | 知识库管理 |
| Agent 管理 | `/agents` | Agent 配置 |
| 对话记录 | `/conversations` | 对话历史 |
| 监控面板 | `/dashboard` | 数据统计 |
| 用户行为 | `/user-behavior` | 行为分析 |
| 个人中心 | `/profile` | 用户资料 |

## 注意事项

1. **API Key 配置**: 后端运行前需配置 DeepSeek 和 DashScope 的 API Key
2. **数据库连接**: 确保 MySQL 服务已启动，数据库名为 `shop`
3. **跨域配置**: 后端已配置 CORS，生产环境需修改
4. **端口占用**: 后端默认 8000，前端默认 5173

## 许可证

MIT License