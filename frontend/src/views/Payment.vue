<template>
  <div class="payment-container">
    <el-card v-if="!paymentSuccess">
      <template #header>
        <div class="card-header">
          <span>订单支付</span>
        </div>
      </template>

      <div v-if="loading" class="loading-wrapper">
        <el-skeleton :rows="5" animated />
      </div>

      <div v-else-if="order">
        <!-- 订单信息 -->
        <div class="order-summary">
          <h3>订单信息</h3>
          <div class="order-info">
            <div class="info-row">
              <span class="label">订单号：</span>
              <span class="value">{{ order.order_no }}</span>
            </div>
            <div class="info-row">
              <span class="label">收货地址：</span>
              <span class="value">{{ order.shipping_address }}</span>
            </div>
          </div>

          <!-- 商品列表 -->
          <div class="product-list">
            <div v-for="item in order.items" :key="item.id" class="product-item">
              <span class="product-name">{{ item.product_name }}</span>
              <span class="product-quantity">× {{ item.quantity }}</span>
              <span class="product-price">¥{{ item.price.toFixed(2) }}</span>
            </div>
          </div>

          <div class="total-amount">
            <span>应付金额：</span>
            <span class="amount">¥{{ order.total_amount.toFixed(2) }}</span>
          </div>
        </div>

        <el-divider />

        <!-- 选择支付方式 -->
        <div class="payment-method">
          <h3>选择支付方式</h3>
          <el-radio-group v-model="selectedMethod" class="method-group">
            <div class="method-card" :class="{ active: selectedMethod === 'wechat' }">
              <el-radio value="wechat" @click="selectedMethod = 'wechat'">
                <div class="method-info">
                  <span class="method-icon" style="color: #07C160">💚</span>
                  <span class="method-name">微信支付</span>
                </div>
              </el-radio>
            </div>
            <div class="method-card" :class="{ active: selectedMethod === 'alipay' }">
              <el-radio value="alipay" @click="selectedMethod = 'alipay'">
                <div class="method-info">
                  <span class="method-icon" style="color: #1677FF">💙</span>
                  <span class="method-name">支付宝</span>
                </div>
              </el-radio>
            </div>
            <div class="method-card" :class="{ active: selectedMethod === 'bank_card' }">
              <el-radio value="bank_card" @click="selectedMethod = 'bank_card'">
                <div class="method-info">
                  <span class="method-icon" style="color: #FF6B00">🧡</span>
                  <span class="method-name">银行卡</span>
                </div>
              </el-radio>
            </div>
          </el-radio-group>
        </div>

        <!-- 支付按钮 -->
        <div class="pay-action">
          <el-button
            type="primary"
            size="large"
            :loading="paying"
            :disabled="!selectedMethod"
            @click="handlePay"
            class="pay-button"
          >
            {{ paying ? '支付处理中...' : `确认支付 ¥${order.total_amount.toFixed(2)}` }}
          </el-button>
        </div>
      </div>

      <el-empty v-else description="订单不存在" />
    </el-card>

    <!-- 支付成功 -->
    <el-card v-else class="success-card">
      <el-result
        icon="success"
        title="支付成功"
        :sub-title="`支付金额：¥${order.total_amount.toFixed(2)}`"
      >
        <template #extra>
          <div class="success-info">
            <p>支付流水号：{{ paymentResult.payment_no }}</p>
            <p>交易号：{{ paymentResult.transaction_id }}</p>
            <p>支付方式：{{ methodLabel }}</p>
          </div>
          <el-button type="primary" @click="$router.push(`/orders/${orderId}`)">
            查看订单
          </el-button>
          <el-button @click="$router.push('/orders')">
            返回订单列表
          </el-button>
        </template>
      </el-result>
    </el-card>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { getOrder } from '@/api/orders'
import { createPayment, confirmPayment } from '@/api/payments'

const route = useRoute()
const router = useRouter()

const orderId = ref(route.params.orderId)
const order = ref(null)
const loading = ref(true)
const paying = ref(false)
const paymentSuccess = ref(false)
const paymentResult = ref({})
const selectedMethod = ref('wechat')

const methodLabels = {
  wechat: '微信支付',
  alipay: '支付宝',
  bank_card: '银行卡'
}

const methodLabel = computed(() => methodLabels[selectedMethod.value] || selectedMethod.value)

// 加载订单信息
const loadOrder = async () => {
  loading.value = true
  try {
    const res = await getOrder(orderId.value)
    order.value = res
  } catch (error) {
    ElMessage.error('加载订单信息失败')
  } finally {
    loading.value = false
  }
}

// 处理支付
const handlePay = async () => {
  if (!selectedMethod.value) {
    ElMessage.warning('请选择支付方式')
    return
  }

  paying.value = true

  try {
    // 1. 创建支付记录（如果还没有）
    let paymentId
    try {
      const createRes = await createPayment({
        order_id: parseInt(orderId.value),
        payment_method: selectedMethod.value
      })
      paymentId = createRes.id
    } catch (e) {
      // 如果已存在支付记录，获取已有记录
      const { getPaymentByOrder } = await import('@/api/payments')
      const existingPayment = await getPaymentByOrder(orderId.value)
      paymentId = existingPayment.id
    }

    // 2. 模拟支付处理（2秒延迟）
    await new Promise(resolve => setTimeout(resolve, 2000))

    // 3. 确认支付
    const confirmRes = await confirmPayment(paymentId)
    paymentResult.value = confirmRes
    paymentSuccess.value = true
    ElMessage.success('支付成功！')
  } catch (error) {
    ElMessage.error(error.message || '支付失败，请重试')
  } finally {
    paying.value = false
  }
}

onMounted(() => {
  loadOrder()
})
</script>

<style scoped>
.payment-container {
  max-width: 700px;
  margin: 0 auto;
}

.card-header {
  font-size: 18px;
  font-weight: 600;
}

.loading-wrapper {
  padding: 20px 0;
}

.order-summary {
  margin-bottom: 20px;
}

.order-summary h3 {
  margin-bottom: 16px;
  font-size: 16px;
  color: #303133;
}

.order-info {
  background: #f5f7fa;
  padding: 16px;
  border-radius: 8px;
  margin-bottom: 16px;
}

.info-row {
  display: flex;
  margin-bottom: 8px;
  font-size: 14px;
}

.info-row:last-child {
  margin-bottom: 0;
}

.info-row .label {
  color: #909399;
  min-width: 80px;
}

.info-row .value {
  color: #303133;
}

.product-list {
  margin-bottom: 16px;
}

.product-item {
  display: flex;
  align-items: center;
  padding: 8px 0;
  border-bottom: 1px solid #f0f0f0;
  font-size: 14px;
}

.product-item:last-child {
  border-bottom: none;
}

.product-name {
  flex: 1;
  color: #303133;
}

.product-quantity {
  color: #909399;
  margin: 0 16px;
}

.product-price {
  color: #f56c6c;
  font-weight: 500;
}

.total-amount {
  text-align: right;
  font-size: 16px;
  padding: 12px 0;
}

.total-amount .amount {
  color: #f56c6c;
  font-size: 24px;
  font-weight: 600;
}

.payment-method {
  margin-bottom: 20px;
}

.payment-method h3 {
  margin-bottom: 16px;
  font-size: 16px;
  color: #303133;
}

.method-group {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.method-card {
  border: 2px solid #e4e7ed;
  border-radius: 8px;
  padding: 16px;
  cursor: pointer;
  transition: all 0.3s;
}

.method-card:hover {
  border-color: #409EFF;
  background: #f0f7ff;
}

.method-card.active {
  border-color: #409EFF;
  background: #ecf5ff;
}

.method-card :deep(.el-radio) {
  width: 100%;
}

.method-info {
  display: flex;
  align-items: center;
  gap: 12px;
}

.method-icon {
  font-size: 24px;
}

.method-name {
  font-size: 16px;
  font-weight: 500;
}

.pay-action {
  text-align: center;
  padding: 20px 0;
}

.pay-button {
  width: 100%;
  height: 50px;
  font-size: 18px;
}

.success-card {
  margin-top: 40px;
}

.success-info {
  text-align: left;
  background: #f5f7fa;
  padding: 16px 24px;
  border-radius: 8px;
  margin-bottom: 20px;
}

.success-info p {
  margin: 8px 0;
  font-size: 14px;
  color: #606266;
}
</style>
