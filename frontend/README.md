# 智能客服平台 - 前端

基于 Vue 3 + Element Plus 的智能客服平台前端系统。

## 技术栈

- **框架**: Vue 3
- **UI 库**: Element Plus
- **状态管理**: Pinia
- **路由**: Vue Router
- **HTTP 客户端**: Axios
- **构建工具**: Vite
- **图表库**: ECharts
- **Markdown 渲染**: markdown-it
- **代码高亮**: highlight.js

## 项目结构

```
frontend/
├── src/
│   ├── views/              # 页面组件
│   │   ├── Home.vue        # 首页
│   │   ├── Chat.vue        # 聊天界面
│   │   ├── Products.vue    # 产品管理
│   │   ├── Orders.vue      # 订单管理
│   │   ├── Knowledge.vue   # 知识库管理
│   │   ├── Agents.vue      # Agent 管理
│   │   ├── Dashboard.vue   # 监控面板
│   │   └── Login.vue       # 登录页
│   │
│   ├── components/         # 公共组件
│   │   ├── ChatWindow.vue  # 聊天窗口
│   │   ├── MessageBubble.vue # 消息气泡
│   │   ├── FileUpload.vue  # 文件上传
│   │   └── AgentCard.vue   # Agent 卡片
│   │
│   ├── stores/             # Pinia 状态管理
│   │   ├── user.js         # 用户状态
│   │   └── chat.js         # 聊天状态
│   │
│   ├── api/                # API 接口
│   │   ├── request.js      # Axios 配置
│   │   ├── chat.js         # 聊天接口
│   │   ├── products.js     # 产品接口
│   │   ├── orders.js       # 订单接口
│   │   ├── knowledge.js    # 知识库接口
│   │   └── agents.js       # Agent 接口
│   │
│   ├── router/             # 路由配置
│   │   └── index.js        # 路由定义
│   │
│   ├── assets/             # 静态资源
│   │   ├── images/         # 图片
│   │   └── styles/         # 样式文件
│   │
│   ├── utils/              # 工具函数
│   │   ├── auth.js         # 认证工具
│   │   └── helpers.js      # 辅助函数
│   │
│   ├── App.vue             # 根组件
│   ├── main.js             # 入口文件
│   └── style.css           # 全局样式
│
├── public/                 # 公共静态资源
├── package.json            # 依赖配置
├── vite.config.js          # Vite 配置
└── README.md               # 说明文档
```

## 安装依赖

```bash
cd frontend
npm install
```

## 开发

```bash
# 启动开发服务器
npm run dev

# 访问 http://localhost:5173
```

## 构建

```bash
# 生产构建
npm run build

# 预览构建结果
npm run preview
```

## 页面说明

### 1. 首页 (Home)
- 平台介绍
- 功能入口
- 统计数据

### 2. 聊天界面 (Chat)
- 会话列表
- 聊天窗口
- Agent 信息展示
- 消息历史

### 3. 产品管理 (Products)
- 产品列表
- 产品详情
- 添加/编辑产品
- 分类管理

### 4. 订单管理 (Orders)
- 订单列表
- 订单详情
- 订单状态跟踪
- 售后处理

### 5. 知识库管理 (Knowledge)
- 知识库列表
- 文档上传
- 检索测试
- 知识库配置

### 6. Agent 管理 (Agents)
- Agent 列表
- Agent 配置
- Agent 测试
- 性能监控

### 7. 监控面板 (Dashboard)
- 数据统计
- 性能监控
- 使用分析
- 错误日志

### 8. 登录页 (Login)
- 用户登录
- 注册入口
- 密码找回

## API 配置

在 `src/api/request.js` 中配置后端 API 地址：

```javascript
const request = axios.create({
  baseURL: 'http://localhost:8000/api',  // 修改为实际后端地址
  timeout: 30000
})
```

## 环境变量

创建 `.env` 文件：

```env
VITE_API_BASE_URL=http://localhost:8000/api
VITE_APP_TITLE=智能客服平台
```

## 开发规范

### 组件命名
- 使用 PascalCase 命名
- 文件名与组件名一致
- 公共组件放在 `components/` 目录

### 状态管理
- 使用 Pinia 进行状态管理
- 按功能模块划分 store
- 避免在组件中直接操作 localStorage

### API 调用
- 统一使用 `api/` 目录下的封装方法
- 错误处理在拦截器中统一处理
- 返回 Promise 便于 async/await 使用

### 路由
- 使用懒加载加载页面组件
- 路由元信息中可添加权限标识
- 保持路由路径语义化

## 注意事项

1. 确保后端 API 服务已启动（默认端口 8000）
2. 配置正确的 API 地址
3. 生产环境需要配置正确的跨域策略
4. 建议使用 Nginx 部署生产环境

## 浏览器支持

- Chrome >= 88
- Firefox >= 78
- Safari >= 14
- Edge >= 88

## 开发计划

### 第一阶段：基础框架
- [x] 项目初始化
- [x] 路由配置
- [x] 状态管理
- [x] API 封装
- [ ] 登录认证

### 第二阶段：电商功能
- [ ] 产品展示
- [ ] 购物车
- [ ] 订单管理
- [ ] 用户中心

### 第三阶段：Agent 功能
- [ ] 聊天界面
- [ ] 知识库管理
- [ ] Agent 配置
- [ ] 监控面板

### 第四阶段：优化
- [ ] 性能优化
- [ ] 响应式适配
- [ ] 国际化
- [ ] 主题切换
