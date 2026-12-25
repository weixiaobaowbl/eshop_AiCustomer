/**
 * Vue Router 配置与按角色分流的路由守卫
 */
import { createRouter, createWebHistory } from 'vue-router'
import { ElMessage } from 'element-plus'
import { useUserStore } from '@/stores/user'

const routes = [
  { path: '/', name: 'Home', component: () => import('@/views/Home.vue') },
  { path: '/login', name: 'Login', component: () => import('@/views/Login.vue') },
  { path: '/register', name: 'Register', component: () => import('@/views/Register.vue') },
  { path: '/profile', name: 'Profile', component: () => import('@/views/Profile.vue') },

  // 买家与管理员共用查看页面（页面内部按角色切换标题与操作）
  { path: '/products', name: 'Products', component: () => import('@/views/Products.vue') },
  { path: '/products/:id', name: 'ProductDetail', component: () => import('@/views/ProductDetail.vue') },
  { path: '/orders', name: 'Orders', component: () => import('@/views/Orders.vue') },
  { path: '/orders/:id', name: 'OrderDetail', component: () => import('@/views/OrderDetail.vue') },
  { path: '/after-sales', name: 'AfterSales', component: () => import('@/views/AfterSales.vue') },

  // 普通用户专属（买家购物与智能客服）
  { path: '/chat', name: 'Chat', component: () => import('@/views/Chat.vue'), meta: { role: 'user' } },
  { path: '/cart', name: 'Cart', component: () => import('@/views/Cart.vue'), meta: { role: 'user' } },
  { path: '/checkout', name: 'Checkout', component: () => import('@/views/Checkout.vue'), meta: { role: 'user' } },
  { path: '/payments/:orderId', name: 'Payment', component: () => import('@/views/Payment.vue'), meta: { role: 'user' } },

  // 管理员专属（后台运营管理与数据 / Agent 面板）
  { path: '/products/create', name: 'ProductCreate', component: () => import('@/views/ProductForm.vue'), meta: { role: 'admin' } },
  { path: '/products/:id/edit', name: 'ProductEdit', component: () => import('@/views/ProductForm.vue'), meta: { role: 'admin' } },
  { path: '/conversations', name: 'Conversations', component: () => import('@/views/Conversations.vue'), meta: { role: 'admin' } },
  { path: '/logistics', name: 'Logistics', component: () => import('@/views/Logistics.vue'), meta: { role: 'admin' } },
  { path: '/user-behavior', name: 'UserBehavior', component: () => import('@/views/UserBehavior.vue'), meta: { role: 'admin' } },
  { path: '/analysis', name: 'Analysis', component: () => import('@/views/Analysis.vue'), meta: { role: 'admin' } },
  { path: '/knowledge', name: 'Knowledge', component: () => import('@/views/Knowledge.vue'), meta: { role: 'admin' } },
  { path: '/agents', name: 'Agents', component: () => import('@/views/Agents.vue'), meta: { role: 'admin' } },
  { path: '/dashboard', name: 'Dashboard', component: () => import('@/views/Dashboard.vue'), meta: { role: 'admin' } }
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
    ElMessage.warning('管理员账号请使用后台管理与 Agent 面板')
    return '/'
  }
})

export default router
