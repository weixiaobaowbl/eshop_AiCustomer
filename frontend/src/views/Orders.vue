<template>
  <div class="orders-container">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>{{ userStore.isAdmin ? '订单管理' : '我的订单' }}</span>
        </div>
      </template>

      <!-- 订单状态筛选 -->
      <div class="filter-bar">
        <el-radio-group v-model="statusFilter" @change="loadOrders">
          <el-radio-button value="">全部</el-radio-button>
          <el-radio-button value="pending_payment">待支付</el-radio-button>
          <el-radio-button value="paid">已支付</el-radio-button>
          <el-radio-button value="shipped">已发货</el-radio-button>
          <el-radio-button value="delivered">已送达</el-radio-button>
          <el-radio-button value="completed">已完成</el-radio-button>
          <el-radio-button value="cancelled">已取消</el-radio-button>
        </el-radio-group>
      </div>

      <!-- 空订单 -->
      <el-empty v-if="orders.length === 0" description="暂无订单">
        <el-button v-if="!userStore.isAdmin" type="primary" @click="$router.push('/products')">去购物</el-button>
      </el-empty>

      <!-- 订单列表 -->
      <div v-else class="order-list">
        <el-card v-for="order in orders" :key="order.id" class="order-item" shadow="hover">
          <div class="order-header">
            <div class="order-info">
              <span class="order-no">订单号：{{ order.order_no }}</span>
              <span class="order-time">{{ formatTime(order.created_at) }}</span>
            </div>
            <el-tag :type="getStatusType(order.status)" size="large">
              {{ getStatusText(order.status) }}
            </el-tag>
          </div>

          <div class="order-content" @click="goToDetail(order.id)">
            <div class="order-items">
              <div v-for="item in order.items" :key="item.id" class="order-item-info">
                <span class="item-name">{{ item.product_name }}</span>
                <span class="item-quantity">× {{ item.quantity }}</span>
                <span class="item-price">¥{{ item.price.toFixed(2) }}</span>
              </div>
            </div>
            <div class="order-total">
              <span>共 {{ order.items.length }} 件商品</span>
              <span class="total-price">合计：<strong>¥{{ order.total_amount.toFixed(2) }}</strong></span>
            </div>
          </div>

          <div class="order-actions">
            <el-button size="small" @click="goToDetail(order.id)">查看详情</el-button>
            <el-button
              v-if="!userStore.isAdmin && order.status === 'pending_payment'"
              type="danger"
              size="small"
              @click="handleCancel(order.id)"
            >
              取消订单
            </el-button>
          </div>
        </el-card>

        <!-- 分页 -->
        <el-pagination
          v-model:current-page="currentPage"
          v-model:page-size="pageSize"
          :total="total"
          :page-sizes="[10, 20, 50]"
          layout="total, sizes, prev, pager, next"
          @current-change="loadOrders"
          @size-change="loadOrders"
          class="pagination"
        />
      </div>
    </el-card>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { getOrders, cancelOrder } from '@/api/orders'
import { useUserStore } from '@/stores/user'

const router = useRouter()
const userStore = useUserStore()
const orders = ref([])
const statusFilter = ref('')
const currentPage = ref(1)
const pageSize = ref(10)
const total = ref(0)

// 加载订单
const loadOrders = async () => {
  try {
    const params = {
      page: currentPage.value,
      pageSize: pageSize.value
    }
    if (statusFilter.value) {
      params.status = statusFilter.value
    }

    const res = await getOrders(params)
    orders.value = res.list
    total.value = res.total
  } catch (error) {
    console.error('加载订单失败:', error)
    ElMessage.error('加载订单失败')
  }
}

// 格式化时间
const formatTime = (time) => {
  return new Date(time).toLocaleString('zh-CN')
}

// 获取状态文本
const getStatusText = (status) => {
  const statusMap = {
    pending_payment: '待支付',
    paid: '已支付',
    shipped: '已发货',
    delivered: '已送达',
    completed: '已完成',
    cancelled: '已取消'
  }
  return statusMap[status] || status
}

// 获取状态类型
const getStatusType = (status) => {
  const typeMap = {
    pending_payment: 'warning',
    paid: 'primary',
    shipped: 'primary',
    delivered: 'success',
    completed: 'success',
    cancelled: 'info'
  }
  return typeMap[status] || 'info'
}

// 跳转到详情
const goToDetail = (orderId) => {
  router.push(`/orders/${orderId}`)
}

// 取消订单
const handleCancel = async (orderId) => {
  try {
    await ElMessageBox.confirm('确定要取消这个订单吗？', '提示', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    })

    await cancelOrder(orderId)
    ElMessage.success('订单已取消')
    loadOrders()
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('取消失败')
    }
  }
}

onMounted(() => {
  loadOrders()
})
</script>

<style scoped>
.orders-container {
  padding: 20px;
}

.card-header {
  font-size: 18px;
  font-weight: bold;
}

.filter-bar {
  margin-bottom: 20px;
}

.order-list {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.order-item {
  cursor: pointer;
  transition: all 0.3s;
}

.order-item:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
}

.order-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 15px;
  padding-bottom: 10px;
  border-bottom: 1px solid #eee;
}

.order-info {
  display: flex;
  gap: 20px;
  align-items: center;
}

.order-no {
  font-weight: bold;
  color: #333;
}

.order-time {
  color: #999;
  font-size: 14px;
}

.order-content {
  padding: 10px 0;
}

.order-items {
  margin-bottom: 15px;
}

.order-item-info {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 8px 0;
  border-bottom: 1px dashed #eee;
}

.item-name {
  flex: 1;
  color: #333;
}

.item-quantity {
  color: #999;
  margin: 0 20px;
}

.item-price {
  color: #f56c6c;
  font-weight: bold;
}

.order-total {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding-top: 10px;
}

.total-price {
  font-size: 16px;
  color: #333;
}

.total-price strong {
  color: #f56c6c;
  font-size: 20px;
}

.order-actions {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  margin-top: 15px;
  padding-top: 15px;
  border-top: 1px solid #eee;
}

.pagination {
  margin-top: 20px;
  display: flex;
  justify-content: center;
}
</style>
