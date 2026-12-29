<template>
  <el-container class="app-shell">
    <!-- 固定顶部导航与个人信息栏 -->
    <el-header class="app-header">
      <div class="header-left" @click="$router.push('/')">
        <div class="brand-badge">
          <el-icon :size="20" color="#fff"><Service /></el-icon>
        </div>
        <div class="brand-text">
          <h1>{{ userStore.isAdmin ? '智途车影 · 电商运营与 Agent 管理平台' : '智途车影 · 车载电器商城与智能客服' }}</h1>
        </div>
      </div>

      <div class="header-right">
        <el-badge v-if="!userStore.isAdmin" :value="cartCount" :hidden="cartCount === 0" class="cart-badge">
          <el-button type="primary" plain size="small" @click="$router.push('/cart')">
            <el-icon><ShoppingCart /></el-icon>
            <span>购物车</span>
          </el-button>
        </el-badge>

        <el-avatar :size="32" class="user-avatar">
          {{ avatarText }}
        </el-avatar>
        <div class="user-meta">
          <span class="username">{{ userStore.userInfo?.nickname || userStore.userInfo?.username }}</span>
          <el-tag :type="userStore.isAdmin ? 'danger' : 'success'" size="small" effect="light">
            {{ userStore.isAdmin ? '管理员' : '普通用户' }}
          </el-tag>
        </div>

        <el-button type="danger" plain size="small" @click="handleLogout">
          <el-icon><SwitchButton /></el-icon>
          <span>退出</span>
        </el-button>
      </div>
    </el-header>

    <!-- 下方主体：固定左侧导航 + 右侧局部路由切换 -->
    <el-container class="app-body">
      <el-aside width="228px" class="app-sidebar">
        <el-menu
          :default-active="activeMenu"
          class="sidebar-menu"
          router
          background-color="#1f2d3d"
          text-color="#bfcbd9"
          active-text-color="#409EFF"
        >
          <el-menu-item index="/">
            <el-icon><HomeFilled /></el-icon>
            <span>首页概览</span>
          </el-menu-item>

          <!-- 普通用户菜单 -->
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

          <!-- 管理员菜单 -->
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
            <el-menu-item index="/chat">
              <el-icon><ChatDotRound /></el-icon>
              <span>智能客服</span>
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
            <el-icon><Setting /></el-icon>
            <span>个人设置</span>
          </el-menu-item>
          <el-menu-item v-if="userStore.isAdmin" index="/staff-permissions">
            <el-icon><UserFilled /></el-icon>
            <span>人员权限管理</span>
          </el-menu-item>
        </el-menu>
      </el-aside>

      <el-main :class="['app-main', { 'is-fullbleed': isFullBleed }]">
        <router-view />
      </el-main>
    </el-container>
  </el-container>
</template>

<script setup>
import { computed, onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useUserStore } from '@/stores/user'
import { getCart } from '@/api/orders'

const router = useRouter()
const route = useRoute()
const userStore = useUserStore()
const cartCount = ref(0)

const avatarText = computed(() => {
  const name = userStore.userInfo?.nickname || userStore.userInfo?.username || 'U'
  return name.charAt(0).toUpperCase()
})

const activeMenu = computed(() => {
  const p = route.path
  if (p.startsWith('/products')) return '/products'
  if (p.startsWith('/orders') || p.startsWith('/payments')) return '/orders'
  if (p.startsWith('/checkout')) return '/cart'
  return p
})

const isFullBleed = computed(() => route.path === '/chat' || route.path === '/analysis')

const loadCartBadge = async () => {
  if (userStore.isAdmin || !userStore.isLoggedIn) {
    cartCount.value = 0
    return
  }
  try {
    const res = await getCart()
    cartCount.value = res?.items?.length || 0
  } catch {
    cartCount.value = 0
  }
}

const handleLogout = () => {
  userStore.logout()
  router.push('/login')
}

watch(() => route.path, () => {
  if (!userStore.isAdmin && (route.path === '/cart' || route.path === '/products' || route.path === '/')) {
    loadCartBadge()
  }
})

onMounted(loadCartBadge)
</script>

<style scoped>
.app-shell {
  height: 100vh;
  width: 100vw;
  overflow: hidden;
  display: flex;
  flex-direction: column;
  background: #f5f7fa;
}

.app-header {
  height: 60px;
  flex-shrink: 0;
  background: #ffffff;
  border-bottom: 1px solid #e4e7ed;
  box-shadow: 0 1px 6px rgba(0, 0, 0, 0.05);
  padding: 0 24px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  z-index: 20;
}

.header-left {
  display: flex;
  align-items: center;
  gap: 12px;
  cursor: pointer;
}

.brand-badge {
  width: 36px;
  height: 36px;
  border-radius: 10px;
  background: linear-gradient(135deg, #2563eb 0%, #0ea5e9 100%);
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 3px 10px rgba(37, 99, 235, 0.25);
}

.brand-text h1 {
  margin: 0;
  font-size: 18px;
  font-weight: 600;
  color: #1f2937;
}

.header-right {
  display: flex;
  align-items: center;
  gap: 14px;
}

.user-avatar {
  background: linear-gradient(135deg, #3b82f6, #6366f1);
  font-weight: 600;
}

.user-meta {
  display: flex;
  align-items: center;
  gap: 8px;
}

.username {
  font-size: 14px;
  font-weight: 500;
  color: #374151;
}

.app-body {
  flex: 1;
  min-height: 0;
  overflow: hidden;
}

.app-sidebar {
  background: #1f2d3d;
  height: 100%;
  overflow-y: auto;
  flex-shrink: 0;
  box-shadow: 2px 0 8px rgba(0, 0, 0, 0.08);
}

.sidebar-menu {
  border-right: none;
  padding: 8px 0;
}

.sidebar-menu :deep(.el-menu-item.is-active) {
  background-color: #263445 !important;
  font-weight: 600;
}

.menu-divider {
  margin: 8px 16px;
  width: calc(100% - 32px);
  border-color: #33465a;
}

.app-main {
  flex: 1;
  height: 100%;
  overflow-y: auto;
  padding: 0;
  background: #f5f7fa;
}

.app-main.is-fullbleed {
  overflow: hidden;
  display: flex;
  flex-direction: column;
}
</style>
