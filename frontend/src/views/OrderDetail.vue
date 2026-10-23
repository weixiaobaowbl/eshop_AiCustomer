<template>
  <div class="order-detail-container">
    <el-page-header @back="$router.push('/orders')" content="订单详情" />

    <el-card v-if="order" class="order-card">
      <!-- 订单状态 -->
      <div class="order-status-section">
        <el-steps :active="getStepActive(order.status)" finish-status="success">
          <el-step title="提交订单" :description="formatTime(order.created_at)" />
          <el-step title="付款成功" v-if="order.status !== 'pending_payment' && order.status !== 'cancelled'" />
          <el-step title="商家发货" v-if="order.status === 'shipped' || order.status === 'delivered' || order.status === 'completed'" />
          <el-step title="确认收货" v-if="order.status === 'delivered' || order.status === 'completed'" />
          <el-step title="已完成" v-if="order.status === 'completed'" />
          <el-step title="已取消" v-if="order.status === 'cancelled'" status="error" />
        </el-steps>
      </div>

      <!-- 收货信息 -->
      <div class="section">
        <h3>收货信息</h3>
        <el-descriptions :column="2" border>
          <el-descriptions-item label="收货地址" :span="2">
            {{ order.shipping_address }}
          </el-descriptions-item>
        </el-descriptions>
      </div>

      <!-- 商品信息 -->
      <div class="section">
        <h3>商品信息</h3>
        <el-table :data="order.items" style="width: 100%">
          <el-table-column label="商品" min-width="300">
            <template #default="{ row }">
              <div class="product-info">
                <el-image
                  :src="row.main_image || 'https://via.placeholder.com/60'"
                  style="width: 60px; height: 60px"
                  fit="cover"
                />
                <div class="product-name">{{ row.product_name }}</div>
              </div>
            </template>
          </el-table-column>

          <el-table-column label="单价" width="150">
            <template #default="{ row }">
              <span>¥{{ row.price.toFixed(2) }}</span>
            </template>
          </el-table-column>

          <el-table-column label="数量" width="100">
            <template #default="{ row }">
              <span>× {{ row.quantity }}</span>
            </template>
          </el-table-column>

          <el-table-column label="小计" width="150">
            <template #default="{ row }">
              <span class="subtotal">¥{{ (row.price * row.quantity).toFixed(2) }}</span>
            </template>
          </el-table-column>
        </el-table>
      </div>

      <!-- 订单信息 -->
      <div class="section">
        <h3>订单信息</h3>
        <el-descriptions :column="2" border>
          <el-descriptions-item label="订单号">
            {{ order.order_no }}
          </el-descriptions-item>
          <el-descriptions-item label="订单状态">
            <el-tag :type="getStatusType(order.status)">
              {{ getStatusText(order.status) }}
            </el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="下单时间">
            {{ formatTime(order.created_at) }}
          </el-descriptions-item>
          <el-descriptions-item label="更新时间">
            {{ formatTime(order.updated_at) }}
          </el-descriptions-item>
        </el-descriptions>
      </div>

      <!-- 费用信息 -->
      <div class="section">
        <h3>费用信息</h3>
        <el-descriptions :column="1" border>
          <el-descriptions-item label="商品总额">
            ¥{{ order.total_amount.toFixed(2) }}
          </el-descriptions-item>
          <el-descriptions-item label="运费">
            ¥0.00
          </el-descriptions-item>
          <el-descriptions-item label="应付金额">
            <span class="total-price">¥{{ order.total_amount.toFixed(2) }}</span>
          </el-descriptions-item>
        </el-descriptions>
      </div>

      <!-- 操作按钮 -->
      <div class="order-actions">
        <el-button @click="$router.push('/orders')">返回订单列表</el-button>
        <el-button
          v-if="order.status === 'pending_payment'"
          type="primary"
          @click="handlePay"
        >
          去支付
        </el-button>
        <el-button
          v-if="order.status === 'pending_payment'"
          type="danger"
          @click="handleCancel"
        >
          取消订单
        </el-button>
        <el-button
          v-if="['paid', 'shipped', 'delivered', 'completed'].includes(order.status)"
          type="warning"
          @click="$router.push('/after-sales')"
        >
          申请售后
        </el-button>
      </div>
    </el-card>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { getOrder, cancelOrder } from '@/api/orders'

const route = useRoute()
const router = useRouter()
const order = ref(null)

// 加载订单详情
const loadOrder = async () => {
  try {
    const orderId = route.params.id
    const res = await getOrder(orderId)
    order.value = res
  } catch (error) {
    console.error('加载订单详情失败:', error)
    ElMessage.error('加载订单详情失败')
    router.push('/orders')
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

// 获取步骤激活状态
const getStepActive = (status) => {
  const stepMap = {
    pending_payment: 0,
    paid: 1,
    shipped: 2,
    delivered: 3,
    completed: 4,
    cancelled: 0
  }
  return stepMap[status] || 0
}

// 去支付
const handlePay = () => {
  router.push(`/payments/${order.value.id}`)
}

// 取消订单
const handleCancel = async () => {
  try {
    await ElMessageBox.confirm('确定要取消这个订单吗？', '提示', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    })

    await cancelOrder(order.value.id)
    ElMessage.success('订单已取消')
    loadOrder()
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('取消失败')
    }
  }
}

onMounted(() => {
  loadOrder()
})
</script>

<style scoped>
.order-detail-container {
  padding: 20px;
}

.order-card {
  margin-top: 20px;
}

.order-status-section {
  margin-bottom: 30px;
  padding: 20px;
  background: #f5f7fa;
  border-radius: 4px;
}

.section {
  margin-bottom: 30px;
}

.section h3 {
  margin-bottom: 15px;
  font-size: 16px;
  color: #333;
  padding-bottom: 10px;
  border-bottom: 2px solid #409eff;
}

.product-info {
  display: flex;
  align-items: center;
  gap: 10px;
}

.product-name {
  flex: 1;
  font-size: 14px;
}

.subtotal {
  color: #f56c6c;
  font-weight: bold;
}

.total-price {
  color: #f56c6c;
  font-size: 20px;
  font-weight: bold;
}

.order-actions {
  margin-top: 30px;
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  padding-top: 20px;
  border-top: 1px solid #eee;
}
</style>
