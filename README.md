# 智能客服平台 - 代码目录

本目录包含智能客服平台的前后端代码。

## 项目结构

```
code/
├── backend/          # 后端项目（FastAPI + LangChain）
├── frontend/         # 前端项目（Vue 3 + Element Plus）
└── README.md         # 本文件
```

## 快速开始

### 1. 初始化数据库

```bash
# 执行数据库初始化脚本
mysql -u root -p123456 < ../../database/init_shop.sql
```

### 2. 启动后端

```bash
cd backend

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

- 前端界面：http://localhost:5173
- 后端 API 文档：http://localhost:8000/docs
- 数据库：MySQL shop@localhost:3306

## 技术栈

### 后端
- **框架**: FastAPI
- **Agent**: LangChain 1.4 + LangGraph
- **数据库**: MySQL 5.7+
- **向量库**: ChromaDB
- **LLM**: DeepSeek API
- **Embedding**: 阿里云 Qwen 3.7-text-embedding

### 前端
- **框架**: Vue 3
- **UI 库**: Element Plus
- **状态管理**: Pinia
- **构建工具**: Vite
- **图表**: ECharts

## 核心功能

### 第一部分：电商业务平台
- 产品管理
- 订单管理
- 用户管理
- 购物车
- 支付模拟

### 第二部分：智能客服 Agent 系统
- RAG 知识库问答
- 多 Agent 协作（售前、售后、技术支持）
- Agent 工具调用
- 对话管理
- 监控面板

## 开发文档

- [后端文档](./backend/README.md)
- [前端文档](./frontend/README.md)
- [需求文档](../../需求文档.md)
- [数据库设计](../../database/README.md)

## 目录说明

### backend/
后端项目，详见 [backend/README.md](./backend/README.md)

### frontend/
前端项目，详见 [frontend/README.md](./frontend/README.md)

## 注意事项

1. **API Key 配置**
   - DeepSeek API Key: https://platform.deepseek.com/
   - 阿里云 DashScope API Key: https://dashscope.console.aliyun.com/

2. **数据库连接**
   - 确保 MySQL 服务已启动
   - 数据库名：shop
   - 用户名：root
   - 密码：123456

3. **跨域配置**
   - 后端已配置 CORS 允许前端访问
   - 生产环境需要修改配置

4. **端口占用**
   - 后端默认端口：8000
   - 前端默认端口：5173
   - 如有冲突请在配置文件中修改

## 开发团队

如有问题，请联系开发团队。

## 版本历史

- v1.0.0 (2024-01-01): 初始版本
  - 完成项目结构搭建
  - 完成数据库初始化
  - 完成前后端基础框架
