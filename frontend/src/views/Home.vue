<template>
  <div class="home-container">
    <el-container>
      <el-header class="header">
        <div class="header-content">
          <div class="logo">
            <el-icon :size="28" color="#409EFF"><Service /></el-icon>
            <h1>{{ userStore.isAdmin ? '电商运营与 Agent 管理平台' : '电商商城与智能客服' }}</h1>
          </div>
          <div class="user-info">
            <el-badge v-if="!userStore.isAdmin" :value="cartCount" :hidden="cartCount === 0" class="cart-badge">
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

            <!-- 普通用户菜单：购物、我的订单/售后、智能客服 -->
            <template v-if="!userStore.isAdmin">
              <el-menu-item index="/products">
                <el-icon><GoodsFilled /></el-icon>
                <span>商品浏览</span>
              </el-menu-item>
              <el-menu-item index="/cart">
                <el-icon><ShoppingCart /></el-icon>
                <span>购物车</span>
              </el-menu-item>
              <el-menu-item index="/orders">
                <el-icon><Document /></el-icon>
                <span>我的订单</span>
              </el-menu-item>
              <el-menu-item index="/after-sales">
                <el-icon><RefreshRight /></el-icon>
                <span>我的售后</span>
              </el-menu-item>
              <el-menu-item index="/chat">
                <el-icon><ChatDotRound /></el-icon>
                <span>智能客服</span>
              </el-menu-item>
            </template>

            <!-- 管理员菜单：后台业务管理、数据看板、AI Agent 面板 -->
            <template v-else>
              <el-menu-item index="/products">
                <el-icon><GoodsFilled /></el-icon>
                <span>商品管理</span>
              </el-menu-item>
              <el-menu-item index="/orders">
                <el-icon><Document /></el-icon>
                <span>订单管理</span>
              </el-menu-item>
              <el-menu-item index="/after-sales">
                <el-icon><RefreshRight /></el-icon>
                <span>售后管理</span>
              </el-menu-item>
              <el-divider class="menu-divider" />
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
              <el-divider class="menu-divider" />
              <el-menu-item index="/analysis">
                <el-icon><PieChart /></el-icon>
                <span>数据分析 Agent</span>
              </el-menu-item>
              <el-menu-item index="/knowledge">
                <el-icon><Collection /></el-icon>
                <span>知识库管理</span>
              </el-menu-item>
              <el-menu-item index="/agents">
                <el-icon><Avatar /></el-icon>
                <span>Agent 管理</span>
              </el-menu-item>
              <el-menu-item index="/dashboard">
                <el-icon><DataAnalysis /></el-icon>
                <span>监控面板</span>
              </el-menu-item>
            </template>

            <el-divider class="menu-divider" />
            <el-menu-item index="/profile">
              <el-icon><Tools /></el-icon>
              <span>个人设置</span>
            </el-menu-item>
          </el-menu>
        </el-aside>

        <el-main class="main-content">
          <div class="welcome-section">
            <h2>欢迎回来，{{ userStore.userInfo?.nickname || userStore.userInfo?.username }}！</h2>
            <p>
              {{
                userStore.isAdmin
                  ? '后台运营管理、数据分析 Agent 与智能客服配置中心'
                  : '浏览商城商品、管理个人订单与售后，或随时咨询多 Agent 智能客服'
              }}
            </p>
          </div>

          <!-- 管理员视图：统计卡片 + 后台快捷入口 -->
          <template v-if="userStore.isAdmin">
            <el-row :gutter="20" class="stats-cards">
              <el-col :span="6" v-for="card in statCards" :key="card.label">
                <el-card shadow="hover" class="stat-card">
                  <div class="stat-content">
                    <el-icon :size="38" :color="card.color"><component :is="card.icon" /></el-icon>
                    <div class="stat-info">
                      <div class="stat-number">{{ statistics[card.key] }}</div>
                      <div class="stat-label">{{ card.label }}</div>
                    </div>
                  </div>
                </el-card>
              </el-col>
            </el-row>

            <el-row :gutter="20" class="quick-access">
              <el-col :span="8">
                <el-card shadow="hover" class="access-card">
                  <template #header><span class="card-title">数据分析 Agent</span></template>
                  <p>通过自然语言生成只读 SQL、ECharts 图表与业务洞察报告</p>
                  <el-button type="primary" @click="$router.push('/analysis')">
                    进入分析 <el-icon><ArrowRight /></el-icon>
                  </el-button>
                </el-card>
              </el-col>
              <el-col :span="8">
                <el-card shadow="hover" class="access-card">
                  <template #header><span class="card-title">Agent 与知识库配置</span></template>
                  <p>管理多 Agent 提示词、工具权限、RAG 知识库文档与向量索引</p>
                  <el-button type="success" @click="$router.push('/agents')">
                    前往配置 <el-icon><ArrowRight /></el-icon>
                  </el-button>
                </el-card>
              </el-col>
              <el-col :span="8">
                <el-card shadow="hover" class="access-card">
                  <template #header><span class="card-title">系统监控面板</span></template>
                  <p>查看对话分布、接口耗时、错误率并导出 CSV 调用报表</p>
                  <el-button type="warning" @click="$router.push('/dashboard')">
                    查看监控 <el-icon><ArrowRight /></el-icon>
                  </el-button>
                </el-card>
              </el-col>
            </el-row>
          </template>

          <!-- 普通用户视图：买家快捷入口 -->
          <template v-else>
            <el-row :gutter="20" class="quick-access">
              <el-col :span="8">
                <el-card shadow="hover" class="access-card">
                  <template #header><span class="card-title">智能客服</span></template>
                  <p>体验多 Agent 协作：售前选购、订单/物流查询、售后办理与技术排查</p>
                  <el-button type="primary" @click="$router.push('/chat')">
                    开始对话 <el-icon><ArrowRight /></el-icon>
                  </el-button>
                </el-card>
              </el-col>
              <el-col :span="8">
                <el-card shadow="hover" class="access-card">
                  <template #header><span class="card-title">商品浏览</span></template>
                  <p>浏览热销商品、查看规格参数并加入购物车下单</p>
                  <el-button type="success" @click="$router.push('/products')">
                    逛逛商城 <el-icon><ArrowRight /></el-icon>
                  </el-button>
                </el-card>
              </el-col>
              <el-col :span="8">
                <el-card shadow="hover" class="access-card">
                  <template #header><span class="card-title">我的订单与售后</span></template>
                  <p>查看个人订单进度、物流状态，或发起退换货申请</p>
                  <el-button type="info" @click="$router.push('/orders')">
                    查看订单 <el-icon><ArrowRight /></el-icon>
                  </el-button>
                </el-card>
              </el-col>
            </el-row>
          </template>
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
  HomeFilled, ChatDotRound, GoodsFilled, Document, Collection, Avatar,
  DataAnalysis, Service, SwitchButton, ShoppingCart, User, ArrowRight,
  Tools, RefreshRight, ChatLineSquare, Van, TrendCharts, PieChart
} from '@element-plus/icons-vue'

const router = useRouter()
const route = useRoute()
const userStore = useUserStore()

const currentRoute = computed(() => route.path)
const cartCount = ref(0)
const statistics = ref({ product_count: 0, order_count: 0, user_count: 0, agent_count: 4 })

const statCards = [
  { key: 'product_count', label: '商品总数', color: '#409EFF', icon: GoodsFilled },
  { key: 'order_count', label: '订单总数', color: '#67C23A', icon: Document },
  { key: 'user_count', label: '用户总数', color: '#E6A23C', icon: User },
  { key: 'agent_count', label: 'Agent 数量', color: '#F56C6C', icon: ChatDotRound }
]

const handleLogout = () => {
  userStore.logout()
  router.push('/login')
}

onMounted(async () => {
  if (userStore.isAdmin) {
    try {
      statistics.value = await getStatistics()
    } catch (error) {
      console.error('加载统计数据失败', error)
    }
  } else {
    try {
      const res = await getCart()
      cartCount.value = res.items?.length || 0
    } catch (error) {
      console.error('加载购物车失败', error)
    }
  }
})
</script>

<style scoped>
.home-container { min-height: 100vh; background: #f5f7fa; }
.header { background: #fff; box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08); padding: 0 24px; height: 60px; }
.header-content { display: flex; justify-content: space-between; align-items: center; height: 100%; }
.logo { display: flex; align-items: center; gap: 12px; }
.logo h1 { margin: 0; font-size: 20px; color: #303133; font-weight: 600; }
.user-info { display: flex; align-items: center; gap: 12px; }
.cart-badge { margin-right: 8px; }
.username { color: #606266; font-size: 14px; font-weight: 500; }
.main-container { height: calc(100vh - 60px); }
.sidebar { background: #304156; overflow-y: auto; }
.menu { border-right: none; height: 100%; }
.menu-divider { margin: 10px 0; border-color: #4a5c6b; }
.main-content { background: #f5f7fa; padding: 24px; overflow-y: auto; }
.welcome-section { margin-bottom: 24px; }
.welcome-section h2 { margin: 0 0 8px 0; font-size: 24px; color: #303133; font-weight: 600; }
.welcome-section p { margin: 0; color: #909399; font-size: 14px; }
.stats-cards { margin-bottom: 24px; }
.stat-content { display: flex; align-items: center; gap: 16px; }
.stat-number { font-size: 28px; font-weight: 600; color: #303133; line-height: 1; margin-bottom: 8px; }
.stat-label { font-size: 14px; color: #909399; }
.access-card { height: 100%; }
.card-title { font-size: 16px; font-weight: 600; color: #303133; }
.access-card p { color: #606266; font-size: 14px; line-height: 1.6; margin-bottom: 16px; }
</style>
