# 智能客服平台 - 后端

基于 FastAPI + LangChain 的智能客服平台后端系统。

## 技术栈

- **框架**: FastAPI
- **Agent 框架**: LangChain 1.4 + LangGraph
- **数据库**: MySQL 5.7+
- **向量数据库**: ChromaDB
- **LLM**: DeepSeek API
- **Embedding**: 阿里云 Qwen 3.7-text-embedding
- **认证**: JWT

## 项目结构

```
backend/
├── app/
│   ├── api/              # API 路由
│   │   ├── chat.py       # 聊天接口
│   │   ├── products.py   # 产品接口
│   │   ├── orders.py     # 订单接口
│   │   ├── users.py      # 用户接口
│   │   ├── knowledge.py  # 知识库接口
│   │   └── agents.py     # Agent 接口
│   │
│   ├── core/             # 核心服务
│   │   ├── rag_engine.py       # RAG 引擎
│   │   ├── agent_router.py     # Agent 路由器
│   │   ├── agent_manager.py    # Agent 管理器
│   │   ├── memory_manager.py   # 记忆管理
│   │   └── tool_registry.py    # 工具注册表
│   │
│   ├── agents/           # Agent 定义
│   │   ├── base_agent.py         # 基础 Agent 类
│   │   ├── presales_agent.py     # 售前 Agent
│   │   ├── aftersales_agent.py   # 售后 Agent
│   │   ├── techsupport_agent.py  # 技术支持 Agent
│   │   └── router_agent.py       # 路由 Agent
│   │
│   ├── tools/            # 工具定义
│   │   ├── product_tools.py    # 产品工具
│   │   ├── order_tools.py      # 订单工具
│   │   └── ticket_tools.py     # 工单工具
│   │
│   ├── models/           # 数据模型
│   │   ├── user.py       # 用户模型
│   │   ├── product.py    # 产品模型
│   │   ├── order.py      # 订单模型
│   │   ├── conversation.py # 对话模型
│   │   └── knowledge.py  # 知识库模型
│   │
│   ├── utils/            # 工具函数
│   │   ├── auth.py       # 认证工具
│   │   ├── security.py   # 安全工具
│   │   └── helpers.py    # 辅助函数
│   │
│   ├── main.py           # FastAPI 入口
│   ├── config.py         # 配置管理
│   └── database.py       # 数据库连接
│
├── tests/                # 测试文件
├── scripts/              # 脚本文件
├── requirements.txt      # 依赖包
├── .env.example          # 环境变量示例
└── README.md             # 说明文档
```

## 安装依赖

```bash
cd backend
pip install -r requirements.txt
```

## 配置环境变量

```bash
# 复制环境变量示例文件
cp .env.example .env

# 编辑 .env 文件，填入实际配置
```

## 运行后端服务

```bash
# 开发模式
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# 生产模式
uvicorn app.main:app --host 0.0.0.0 --port 8000 --workers 4
```

## API 文档

启动服务后访问：
- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

## 数据库初始化

```bash
# 使用初始化脚本
mysql -u root -p123456 < ../../../database/init_shop.sql
```

## 开发计划

### 第一阶段：基础架构
- [x] 项目结构搭建
- [x] 配置管理
- [x] 数据库连接
- [ ] 用户认证
- [ ] 基础 API

### 第二阶段：电商功能
- [ ] 产品管理
- [ ] 订单管理
- [ ] 购物车
- [ ] 支付模拟

### 第三阶段：Agent 系统
- [ ] RAG 引擎
- [ ] Agent 路由
- [ ] 售前 Agent
- [ ] 售后 Agent
- [ ] 技术支持 Agent

### 第四阶段：优化
- [ ] 监控面板
- [ ] 日志记录
- [ ] 性能优化

## 注意事项

1. 确保 MySQL 数据库已启动并初始化
2. 配置正确的 DeepSeek API Key
3. 配置正确的阿里云 DashScope API Key
4. 生产环境请修改 SECRET_KEY
