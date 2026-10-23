# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

电商平台 - 全栈电商业务平台 + 智能客服 Agent 系统

A full-stack e-commerce data center platform with intelligent customer service capabilities, including product management, order management, user management, payment, after-sales, logistics tracking, user behavior analytics, and a multi-agent customer service system powered by LangChain and LangGraph.

## Architecture

### Backend (FastAPI)
- **Framework**: FastAPI with Python
- **Agent Framework**: LangChain 1.4 + LangGraph
- **Database**: MySQL 5.7+ with SQLAlchemy ORM
- **Vector Database**: ChromaDB for RAG knowledge base
- **LLM**: DeepSeek API for agent reasoning
- **Embedding**: Alibaba Qwen 3.7-text-embedding via DashScope
- **Authentication**: JWT tokens with bcrypt password hashing

**Structure**:
```
backend/app/
├── api/           # API routes (auth, products, orders, users, dashboard, knowledge)
├── models/        # SQLAlchemy models
├── services/      # Business logic (knowledge_service)
├── agents/        # LangChain agents (presales, aftersales, techsupport, router)
├── core/          # Core services (rag_engine, agent_router, memory_manager)
├── tools/         # Agent tools (product, order, ticket operations)
├── utils/         # Helpers (security, response formatting)
├── main.py        # FastAPI entry point
├── config.py      # Pydantic settings
└── database.py    # Database connection & session management
```

### Frontend (Vue 3)
- **Framework**: Vue 3 with Composition API
- **UI Library**: Element Plus
- **State Management**: Pinia
- **Build Tool**: Vite
- **HTTP Client**: Axios with interceptors
- **Charts**: ECharts
- **Markdown**: markdown-it + highlight.js

**Structure**:
```
frontend/src/
├── views/         # Page components (Home, Chat, Products, Orders, etc.)
├── components/    # Reusable components
├── api/           # API client modules (one per domain)
├── stores/        # Pinia stores (user, chat)
├── router/        # Vue Router configuration
├── utils/         # Helper functions
└── assets/        # Static resources
```

## Common Commands

### Backend Development

```bash
# Navigate to backend directory
cd backend

# Install dependencies
pip install -r requirements.txt

# Copy environment template and configure API keys
cp .env.example .env
# Edit .env with actual DEEPSEEK_API_KEY and DASHSCOPE_API_KEY

# Start development server (auto-reload)
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# Run tests
pytest

# Test specific API endpoint
curl http://localhost:8000/health
```

### Frontend Development

```bash
# Navigate to frontend directory
cd frontend

# Install dependencies
npm install

# Start development server
npm run dev

# Build for production
npm run build

# Preview production build
npm run preview
```

### Database Setup

```bash
# Initialize database (from project root)
mysql -u root -p123456 < database/init_shop.sql

# Additional data scripts
mysql -u root -p123456 shop < database/add_more_products.sql
mysql -u root -p123456 shop < database/add_orders.sql
mysql -u root -p123456 shop < database/add_addresses.sql
```

## Access URLs

- Frontend: http://localhost:5173 (or 5174/5175)
- Backend API: http://localhost:8000
- API Documentation (Swagger): http://localhost:8000/docs
- API Documentation (ReDoc): http://localhost:8000/redoc

## Test Accounts

- **Admin**: admin / admin123
- **Regular Users**: user1-user8 / 123456

## Development Workflow

This project follows a 6-step development process (detailed in 开发规则.md):

1. **Requirements Analysis** (30 min) - Design data structures and API interfaces
2. **Backend Development** (2-4 hours) - Implement API endpoints and business logic
3. **API Testing** (1 hour) - Test with Postman/curl before frontend integration
4. **Frontend Development** (2-4 hours) - Build UI components and integrate APIs
5. **Integration Testing** (1-2 hours) - End-to-end testing and bug fixes
6. **Git Commit** (30 min) - Code review and version control

**Critical Rule**: Each step must be completed and tested before moving to the next. A feature is only "done" when all 6 steps pass.

## Git Commit Convention

Format: `<type>(<scope>): <subject>`

Types: feat, fix, docs, style, refactor, test, chore

Scopes: auth, user, product, order, chat, agent, knowledge

Example:
```bash
feat(auth): 实现用户登录功能
feat(product): 添加产品列表查询接口
fix(order): 修复价格显示错误
```

## Code Standards

### Backend (Python)
- Functions should not exceed 50 lines
- Use type hints and docstrings
- Follow RESTful API design
- Use Pydantic models for request/response validation
- Handle all exceptions explicitly
- Never hardcode configuration (use .env)

### Frontend (Vue)
- Components should not exceed 300 lines
- Use Composition API with `<script setup>`
- Use Element Plus components consistently
- Centralize API calls in `api/` directory
- Use Pinia for state management (not localStorage directly)
- Implement proper error handling with ElMessage

## Key Patterns

### Backend API Response Format
```python
# Use the standard response helper
from app.utils.response import success_response

return success_response(data={...}, message="操作成功")
```

### Frontend API Calls
```javascript
// All API calls go through the configured axios instance
import request from '@/api/request'

// API modules export functions that return promises
export const getProducts = (params) => {
  return request.get('/products/list', { params })
}
```

### Database Models
```python
# SQLAlchemy models inherit from Base
from app.database import Base

class Product(Base):
    __tablename__ = 'products'
    # ... columns
```

### Authentication
```python
# Protected endpoints use Depends(get_current_user)
from app.api.auth import get_current_user

@router.get("/protected")
def protected_route(current_user: dict = Depends(get_current_user)):
    user_id = current_user["user_id"]
```

## Environment Variables

Required in `backend/.env`:
- `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME` - Database config
- `DEEPSEEK_API_KEY` - For LLM agent reasoning
- `DASHSCOPE_API_KEY` - For Qwen text embedding
- `SECRET_KEY` - JWT signing key (change in production)

## Important Notes

1. **CORS Configuration**: Backend allows localhost:5173, 5174, 5175, 3000 by default
2. **Database**: MySQL database named `shop` on port 3306
3. **Knowledge Base**: Loads on startup via `knowledge_service.load_all_documents()`
4. **Agent System**: Multiple specialized agents (presales, aftersales, techsupport) coordinated by a router agent
5. **Progressive Development**: Implement one feature at a time, test thoroughly, then move to the next

## Documentation

- Requirements: `01-需求文档-平台部分.md`
- Development Rules: `开发规则.md`
- Quick Reference: `开发流程速查表.md`
- Task Template: `功能开发任务卡模板.md`
- Technical Designs: `docs/` directory contains detailed specs for each module
