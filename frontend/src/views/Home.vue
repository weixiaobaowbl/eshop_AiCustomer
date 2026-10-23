<template>
  <div class="home-container">
    <el-container>
      <!-- 顶部导航 -->
      <el-header class="header">
        <div class="header-content">
          <div class="logo">
            <el-icon :size="28" color="#409EFF"><Service /></el-icon>
            <h1>电商平台</h1>
          </div>
          <div class="user-info">
            <el-badge :value="cartCount" :hidden="cartCount === 0" class="cart-badge">
              <el-button type="primary" size="small" @click="$router.push('/cart')">
                <el-icon><ShoppingCart /></el-icon>
                购物车
              </el-button>
            </el-badge>
            <el-avatar :size="32" style="background: #409EFF">
              {{ userStore.userInfo?.nickname?.charAt(0) || userStore.userInfo?.username?.charAt(0) }}
            </el-avatar>
            <span class="username">{{ userStore.userInfo?.nickname || userStore.userInfo?.username }}</span>
            <el-tag :type="userStore.isAdmin ? 'danger' : 'info'" size="small">
              {{ userStore.isAdmin ? '管理员' : '普通用户' }}
            </el-tag>
            <el-button type="danger" size="small" @click="handleLogout">
              <el-icon><SwitchButton /></el-icon>
              退出
            </el-button>
          </div>
        </div>
      </el-header>

      <el-container class="main-container">
        <!-- 侧边栏 -->
        <el-aside width="220px" class="sidebar">
          <el-menu
            :default-active="currentRoute"
            class="menu"
            router
            background-color="#304156"
            text-color="#bfcbd9"
            active-text-color="#409EFF"
          >
            <el-menu-item index="/">
              <el-icon><HomeFilled /></el-icon>
              <span>首页</span>
            </el-menu-item>
            <el-menu-item index="/chat">
              <el-icon><ChatDotRound /></el-icon>
              <span>智能客服</span>
            </el-menu-item>
            <el-menu-item index="/products">
              <el-icon><GoodsFilled /></el-icon>
              <span>商品管理</span>
            </el-menu-item>
            <el-menu-item index="/cart">
              <el-icon><ShoppingCart /></el-icon>
              <span>购物车</span>
            </el-menu-item>
            <el-menu-item index="/orders">
              <el-icon><Document /></el-icon>
              <span>订单管理</span>
            </el-menu-item>
            <el-menu-item index="/after-sales">
              <el-icon><RefreshRight /></el-icon>
              <span>售后管理</span>
            </el-menu-item>
            <el-divider style="margin: 10px 0; border-color: #4a5c6b" />
            <el-menu-item index="/conversations">
              <el-icon><ChatLineSquare /></el-icon>
              <span>客服对话</span>
            </el-menu-item>
            <el-menu-item index="/logistics">
              <el-icon><Van /></el-icon>
              <span>物流信息</span>
            </el-menu-item>
            <el-menu-item index="/user-behavior">
              <el-icon><TrendCharts /></el-icon>
              <span>用户行为</span>
            </el-menu-item>
            <el-divider style="margin: 10px 0; border-color: #4a5c6b" />
            <el-menu-item index="/profile">
              <el-icon><Tools /></el-icon>
              <span>个人设置</span>
            </el-menu-item>
            <el-divider v-if="userStore.isAdmin" style="margin: 10px 0; border-color: #4a5c6b" />
            <el-menu-item index="/knowledge" v-if="userStore.isAdmin">
              <el-icon><Collection /></el-icon>
              <span>知识库管理</span>
            </el-menu-item>
            <el-menu-item index="/agents" v-if="userStore.isAdmin">
              <el-icon><Avatar /></el-icon>
              <span>Agent 管理</span>
            </el-menu-item>
            <el-menu-item index="/dashboard" v-if="userStore.isAdmin">
              <el-icon><DataAnalysis /></el-icon>
              <span>监控面板</span>
            </el-menu-item>
          </el-menu>
        </el-aside>

        <!-- 主内容区 -->
        <el-main class="main-content">
          <div class="welcome-section">
            <h2>欢迎回来，{{ userStore.userInfo?.nickname || userStore.userInfo?.username }}！</h2>
            <p>这是一个集全电商业务、数据分析、智能客服于一体的综合平台</p>
          </div>

          <!-- 统计卡片 -->
          <el-row :gutter="20" class="stats-cards">
            <el-col :span="6">
              <el-card shadow="hover" class="stat-card">
                <div class="stat-content">
                  <el-icon :size="40" color="#409EFF"><ShoppingCart /></el-icon>
                  <div class="stat-info">
                    <div class="stat-number">{{ statistics.product_count }}</div>
                    <div class="stat-label">商品总数</div>
                  </div>
                </div>
              </el-card>
            </el-col>
            <el-col :span="6">
              <el-card shadow="hover" class="stat-card">
                <div class="stat-content">
                  <el-icon :size="40" color="#67C23A"><Document /></el-icon>
                  <div class="stat-info">
                    <div class="stat-number">{{ statistics.order_count }}</div>
                    <div class="stat-label">订单总数</div>
                  </div>
                </div>
              </el-card>
            </el-col>
            <el-col :span="6">
              <el-card shadow="hover" class="stat-card">
                <div class="stat-content">
                  <el-icon :size="40" color="#E6A23C"><User /></el-icon>
                  <div class="stat-info">
                    <div class="stat-number">{{ statistics.user_count }}</div>
                    <div class="stat-label">用户总数</div>
                  </div>
                </div>
              </el-card>
            </el-col>
            <el-col :span="6">
              <el-card shadow="hover" class="stat-card">
                <div class="stat-content">
                  <el-icon :size="40" color="#F56C6C"><ChatDotRound /></el-icon>
                  <div class="stat-info">
                    <div class="stat-number">{{ statistics.agent_count }}</div>
                    <div class="stat-label">Agent 数量</div>
                  </div>
                </div>
              </el-card>
            </el-col>
          </el-row>

          <!-- 快速入口 -->
          <el-row :gutter="20" class="quick-access">
            <el-col :span="12">
              <el-card shadow="hover" class="access-card">
                <template #header>
                  <div class="card-header">
                    <span>🤖 智能客服</span>
                  </div>
                </template>
                <p>体验基于 RAG 和多 Agent 协作的智能客服系统</p>
                <el-button type="primary" @click="$router.push('/chat')">
                  开始对话
                  <el-icon><ArrowRight /></el-icon>
                </el-button>
              </el-card>
            </el-col>
            <el-col :span="12">
              <el-card shadow="hover" class="access-card">
                <template #header>
                  <div class="card-header">
                    <span>📦 商品管理</span>
                  </div>
                </template>
                <p>查看和管理平台商品，了解售前咨询场景</p>
                <el-button type="success" @click="$router.push('/products')">
                  查看商品
                  <el-icon><ArrowRight /></el-icon>
                </el-button>
              </el-card>
            </el-col>
          </el-row>
        </el-main>
      </el-container>
    </el-container>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useUserStore } from '@/stores/user'
import { getCart } from '@/api/orders'
import { getStatistics } from '@/api/dashboard'
import {
  HomeFilled,
  ChatDotRound,
  GoodsFilled,
  Document,
  Collection,
  Avatar,
  DataAnalysis,
  Service,
  SwitchButton,
  ShoppingCart,
  User,
  ArrowRight,
  Tools,
  RefreshRight,
  ChatLineSquare,
  Van,
  TrendCharts
} from '@element-plus/icons-vue'

const router = useRouter()
const route = useRoute()
const userStore = useUserStore()

const currentRoute = computed(() => route.path)
const cartCount = ref(0)
const statistics = ref({
  product_count: 0,
  order_count: 0,
  user_count: 0,
  agent_count: 0
})

// 加载购物车数量
const loadCartCount = async () => {
  try {
    const res = await getCart()
    cartCount.value = res.items.length
  } catch (error) {
    console.error('加载购物车失败', error)
  }
}

// 加载统计数据
const loadStatistics = async () => {
  try {
    const res = await getStatistics()
    statistics.value = res
  } catch (error) {
    console.error('加载统计数据失败', error)
  }
}

const handleLogout = () => {
  userStore.logout()
  router.push('/login')
}

onMounted(() => {
  loadCartCount()
  loadStatistics()
})
</script>

<style scoped>
.home-container {
  min-height: 100vh;
  background: #f5f7fa;
}

.header {
  background: #fff;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
  padding: 0 24px;
  height: 60px;
}

.header-content {
  display: flex;
  justify-content: space-between;
  align-items: center;
  height: 100%;
}

.logo {
  display: flex;
  align-items: center;
  gap: 12px;
}

.logo h1 {
  margin: 0;
  font-size: 20px;
  color: #303133;
  font-weight: 600;
}

.user-info {
  display: flex;
  align-items: center;
  gap: 12px;
}

.cart-badge {
  margin-right: 8px;
}

.username {
  color: #606266;
  font-size: 14px;
  font-weight: 500;
}

.main-container {
  height: calc(100vh - 60px);
}

.sidebar {
  background: #304156;
  overflow-y: auto;
}

.menu {
  border-right: none;
  height: 100%;
}

.main-content {
  background: #f5f7fa;
  padding: 24px;
  overflow-y: auto;
}

.welcome-section {
  margin-bottom: 24px;
}

.welcome-section h2 {
  margin: 0 0 8px 0;
  font-size: 24px;
  color: #303133;
  font-weight: 600;
}

.welcome-section p {
  margin: 0;
  color: #909399;
  font-size: 14px;
}

.stats-cards {
  margin-bottom: 24px;
}

.stat-card {
  cursor: pointer;
  transition: transform 0.3s;
}

.stat-card:hover {
  transform: translateY(-4px);
}

.stat-content {
  display: flex;
  align-items: center;
  gap: 16px;
}

.stat-info {
  flex: 1;
}

.stat-number {
  font-size: 28px;
  font-weight: 600;
  color: #303133;
  line-height: 1;
  margin-bottom: 8px;
}

.stat-label {
  font-size: 14px;
  color: #909399;
}

.quick-access {
  margin-top: 24px;
}

.access-card {
  height: 100%;
}

.access-card .card-header {
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}

.access-card p {
  color: #606266;
  font-size: 14px;
  line-height: 1.6;
  margin-bottom: 16px;
}
</style>
