/**
 * Vue Router 配置：固定主布局（MainLayout）+ 严格按角色分流的路由守卫
 */
import { createRouter, createWebHistory } from 'vue-router'
import { ElMessage } from 'element-plus'
import { useUserStore } from '@/stores/user'
import MainLayout from '@/layout/MainLayout.vue'

const routes = [
  { path: '/login', name: 'Login', component: () => import('@/views/Login.vue') },
  { path: '/register', name: 'Register', component: () => import('@/views/Register.vue') },
  {
    path: '/',
    component: MainLayout,
    children: [
      { path: '', name: 'Home', component: () => import('@/views/Home.vue') },
      { path: 'profile', name: 'Profile', component: () => import('@/views/Profile.vue') },

      // 管理员与普通用户共用页面（页面内按角色严格区分权限与操作）
      { path: 'products', name: 'Products', component: () => import('@/views/Products.vue') },
      { path: 'products/create', name: 'ProductCreate', component: () => import('@/views/ProductForm.vue'), meta: { role: 'admin' } },
      { path: 'products/:id/edit', name: 'ProductEdit', component: () => import('@/views/ProductForm.vue'), meta: { role: 'admin' } },
      { path: 'products/:id', name: 'ProductDetail', component: () => import('@/views/ProductDetail.vue') },
      { path: 'orders', name: 'Orders', component: () => import('@/views/Orders.vue') },
      { path: 'orders/:id', name: 'OrderDetail', component: () => import('@/views/OrderDetail.vue') },
      { path: 'after-sales', name: 'AfterSales', component: () => import('@/views/AfterSales.vue') },
      { path: 'chat', name: 'Chat', component: () => import('@/views/Chat.vue') },

      // 普通用户专属（购物车与下单支付）
      { path: 'cart', name: 'Cart', component: () => import('@/views/Cart.vue'), meta: { role: 'user' } },
      { path: 'checkout', name: 'Checkout', component: () => import('@/views/Checkout.vue'), meta: { role: 'user' } },
      { path: 'payments/:orderId', name: 'Payment', component: () => import('@/views/Payment.vue'), meta: { role: 'user' } },

      // 管理员专属（运营监控、知识库、Agent 配置、数据分析与人员权限管理）
      { path: 'conversations', name: 'Conversations', component: () => import('@/views/Conversations.vue'), meta: { role: 'admin' } },
      { path: 'logistics', name: 'Logistics', component: () => import('@/views/Logistics.vue'), meta: { role: 'admin' } },
      { path: 'user-behavior', name: 'UserBehavior', component: () => import('@/views/UserBehavior.vue'), meta: { role: 'admin' } },
      { path: 'analysis', name: 'Analysis', component: () => import('@/views/Analysis.vue'), meta: { role: 'admin' } },
      { path: 'knowledge', name: 'Knowledge', component: () => import('@/views/Knowledge.vue'), meta: { role: 'admin' } },
      { path: 'agents', name: 'Agents', component: () => import('@/views/Agents.vue'), meta: { role: 'admin' } },
      { path: 'dashboard', name: 'Dashboard', component: () => import('@/views/Dashboard.vue'), meta: { role: 'admin' } },
      { path: 'staff-permissions', name: 'StaffPermissions', component: () => import('@/views/StaffManagement.vue'), meta: { role: 'admin' } }
    ]
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

router.beforeEach((to) => {
  const userStore = useUserStore()
  const isLoggedIn = userStore.isLoggedIn

  if ((to.path === '/login' || to.path === '/register') && isLoggedIn) {
    return '/'
  }
  if (to.path !== '/login' && to.path !== '/register' && !isLoggedIn) {
    return '/login'
  }

  const requiredRole = to.meta?.role
  if (requiredRole === 'admin' && !userStore.isAdmin) {
    ElMessage.warning('该页面仅管理员可访问')
    return '/'
  }
  if (requiredRole === 'user' && userStore.isAdmin) {
    ElMessage.warning('管理员账号请使用后台运营与智能客服模块')
    return '/'
  }
})

// 前端重新发版后若旧标签页尝试加载已被替换的懒加载 chunk，自动刷新加载新版本
router.onError((error, to) => {
  const msg = String(error?.message || '')
  if (msg.includes('Failed to fetch dynamically imported module') || msg.includes('Importing a module script failed')) {
    window.location.assign(to.fullPath)
  }
})

export default router
