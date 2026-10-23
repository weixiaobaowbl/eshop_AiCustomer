<template>
  <div class="checkout-container">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>确认订单</span>
        </div>
      </template>

      <div v-if="cartItems.length === 0" class="empty-cart">
        <el-empty description="购物车是空的">
          <el-button type="primary" @click="$router.push('/products')">去购物</el-button>
        </el-empty>
      </div>

      <div v-else>
        <!-- 收货地址 -->
        <div class="section">
          <h3>收货地址</h3>
          <el-radio-group v-model="selectedAddressId" class="address-list">
            <el-radio
              v-for="address in addresses"
              :key="address.id"
              :value="address.id"
              class="address-item"
            >
              <div class="address-info">
                <div class="address-header">
                  <span class="receiver-name">{{ address.receiver_name }}</span>
                  <span class="receiver-phone">{{ address.receiver_phone }}</span>
                  <el-tag v-if="address.is_default" size="small" type="success">默认</el-tag>
                </div>
                <div class="address-detail">{{ address.full_address }}</div>
              </div>
            </el-radio>
          </el-radio-group>

          <el-button v-if="addresses.length === 0" type="primary" @click="showAddressDialog = true">
            添加收货地址
          </el-button>
        </div>

        <!-- 商品清单 -->
        <div class="section">
          <h3>商品清单</h3>
          <el-table :data="cartItems" style="width: 100%">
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

        <!-- 订单备注 -->
        <div class="section">
          <h3>订单备注</h3>
          <el-input
            v-model="remark"
            type="textarea"
            :rows="3"
            placeholder="选填：请输入订单备注"
          />
        </div>

        <!-- 结算信息 -->
        <div class="checkout-footer">
          <div class="order-summary">
            <div class="summary-item">
              <span>商品总额：</span>
              <span class="value">¥{{ totalAmount.toFixed(2) }}</span>
            </div>
            <div class="summary-item">
              <span>运费：</span>
              <span class="value">¥0.00</span>
            </div>
            <div class="summary-item total">
              <span>应付金额：</span>
              <span class="value">¥{{ totalAmount.toFixed(2) }}</span>
            </div>
          </div>
          <el-button type="primary" size="large" @click="handleSubmitOrder" :loading="submitting">
            提交订单
          </el-button>
        </div>
      </div>
    </el-card>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { getCart, getAddresses, createOrder } from '@/api/orders'

const router = useRouter()
const cartItems = ref([])
const addresses = ref([])
const selectedAddressId = ref(null)
const remark = ref('')
const submitting = ref(false)

const totalAmount = computed(() => {
  return cartItems.value.reduce((sum, item) => sum + item.price * item.quantity, 0)
})

// 加载购物车
const loadCart = async () => {
  try {
    const res = await getCart()
    cartItems.value = res.items
  } catch (error) {
    console.error('加载购物车失败:', error)
    ElMessage.error('加载购物车失败')
  }
}

// 加载地址
const loadAddresses = async () => {
  try {
    const res = await getAddresses()
    addresses.value = res
    // 默认选择第一个地址或默认地址
    const defaultAddress = addresses.value.find(addr => addr.is_default)
    if (defaultAddress) {
      selectedAddressId.value = defaultAddress.id
    } else if (addresses.value.length > 0) {
      selectedAddressId.value = addresses.value[0].id
    }
  } catch (error) {
    console.error('加载地址失败:', error)
    ElMessage.error('加载地址失败')
  }
}

// 提交订单
const handleSubmitOrder = async () => {
  if (!selectedAddressId.value) {
    ElMessage.warning('请选择收货地址')
    return
  }

  submitting.value = true
  try {
    await createOrder({
      address_id: selectedAddressId.value,
      remark: remark.value
    })
    ElMessage.success('订单提交成功')
    router.push('/orders')
  } catch (error) {
    ElMessage.error(error.response?.data?.detail || '提交订单失败')
  } finally {
    submitting.value = false
  }
}

onMounted(() => {
  loadCart()
  loadAddresses()
})
</script>

<style scoped>
.checkout-container {
  padding: 20px;
}

.card-header {
  font-size: 18px;
  font-weight: bold;
}

.empty-cart {
  padding: 40px 0;
}

.section {
  margin-bottom: 30px;
}

.section h3 {
  margin-bottom: 15px;
  font-size: 16px;
  color: #333;
}

.address-list {
  display: flex;
  flex-direction: column;
  gap: 15px;
  width: 100%;
}

.address-item {
  display: block !important;
  width: 100%;
  padding: 15px;
  border: 1px solid #dcdfe6;
  border-radius: 4px;
  cursor: pointer;
  transition: all 0.3s;
  margin: 0 !important;
}

.address-item:hover {
  border-color: #409eff;
  background-color: #f5f7fa;
}

.address-item.is-checked {
  border-color: #409eff;
  background-color: #ecf5ff;
}

.address-item :deep(.el-radio__input) {
  position: absolute;
  left: 15px;
  top: 50%;
  transform: translateY(-50%);
}

.address-item :deep(.el-radio__label) {
  display: block;
  padding-left: 30px;
  width: 100%;
}

.address-info {
  width: 100%;
}

.address-header {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 8px;
  flex-wrap: wrap;
}

.receiver-name {
  font-weight: bold;
  font-size: 14px;
}

.receiver-phone {
  color: #666;
  font-size: 14px;
}

.address-detail {
  color: #666;
  font-size: 14px;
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

.checkout-footer {
  margin-top: 30px;
  padding: 20px;
  background: #f5f7fa;
  border-radius: 4px;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.order-summary {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.summary-item {
  display: flex;
  justify-content: space-between;
  font-size: 14px;
  color: #666;
}

.summary-item.total {
  font-size: 18px;
  font-weight: bold;
  color: #333;
  margin-top: 10px;
  padding-top: 10px;
  border-top: 1px solid #dcdfe6;
}

.summary-item .value {
  color: #f56c6c;
}
</style>
