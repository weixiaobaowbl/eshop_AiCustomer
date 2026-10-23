<template>
  <div class="cart-container">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>购物车</span>
          <el-badge :value="cartItems.length" type="primary" />
        </div>
      </template>

      <!-- 空购物车 -->
      <el-empty v-if="cartItems.length === 0" description="购物车是空的">
        <el-button type="primary" @click="$router.push('/products')">去购物</el-button>
      </el-empty>

      <!-- 购物车列表 -->
      <div v-else>
        <el-table :data="cartItems" style="width: 100%">
          <el-table-column label="商品信息" min-width="300">
            <template #default="{ row }">
              <div class="product-info">
                <el-image
                  :src="row.main_image || 'https://via.placeholder.com/80'"
                  style="width: 80px; height: 80px"
                  fit="cover"
                />
                <div class="product-detail">
                  <div class="product-name">{{ row.product_name }}</div>
                  <div class="product-price">¥{{ row.price.toFixed(2) }}</div>
                </div>
              </div>
            </template>
          </el-table-column>

          <el-table-column label="单价" width="150">
            <template #default="{ row }">
              <span class="price">¥{{ row.price.toFixed(2) }}</span>
            </template>
          </el-table-column>

          <el-table-column label="数量" width="200">
            <template #default="{ row }">
              <el-input-number
                v-model="row.quantity"
                :min="1"
                :max="row.stock"
                @change="(val) => handleQuantityChange(row.id, val)"
                size="default"
              />
            </template>
          </el-table-column>

          <el-table-column label="小计" width="150">
            <template #default="{ row }">
              <span class="subtotal">¥{{ (row.price * row.quantity).toFixed(2) }}</span>
            </template>
          </el-table-column>

          <el-table-column label="操作" width="100">
            <template #default="{ row }">
              <el-button type="danger" size="small" @click="handleRemove(row.id)">
                删除
              </el-button>
            </template>
          </el-table-column>
        </el-table>

        <!-- 结算栏 -->
        <div class="cart-footer">
          <div class="total-info">
            <span>共 {{ cartItems.length }} 件商品</span>
            <span class="total-price">
              合计：<strong>¥{{ totalAmount.toFixed(2) }}</strong>
            </span>
          </div>
          <el-button type="primary" size="large" @click="handleCheckout">
            去结算
          </el-button>
        </div>
      </div>
    </el-card>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { getCart, updateCartItem, deleteCartItem } from '@/api/orders'

const router = useRouter()
const cartItems = ref([])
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

// 修改数量
const handleQuantityChange = async (itemId, quantity) => {
  try {
    await updateCartItem(itemId, { quantity })
    ElMessage.success('数量已更新')
  } catch (error) {
    ElMessage.error('更新失败')
    loadCart() // 恢复原值
  }
}

// 删除商品
const handleRemove = async (itemId) => {
  try {
    await ElMessageBox.confirm('确定要删除这个商品吗？', '提示', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    })

    await deleteCartItem(itemId)
    ElMessage.success('删除成功')
    loadCart()
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('删除失败')
    }
  }
}

// 去结算
const handleCheckout = () => {
  router.push('/checkout')
}

onMounted(() => {
  loadCart()
})
</script>

<style scoped>
.cart-container {
  padding: 20px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.product-info {
  display: flex;
  align-items: center;
  gap: 15px;
}

.product-detail {
  flex: 1;
}

.product-name {
  font-size: 14px;
  margin-bottom: 8px;
  color: #333;
}

.product-price {
  font-size: 14px;
  color: #999;
}

.price {
  color: #f56c6c;
  font-weight: bold;
}

.subtotal {
  color: #f56c6c;
  font-weight: bold;
  font-size: 16px;
}

.cart-footer {
  margin-top: 20px;
  padding: 20px;
  background: #f5f7fa;
  border-radius: 4px;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.total-info {
  display: flex;
  gap: 20px;
  align-items: center;
}

.total-price {
  font-size: 16px;
  color: #333;
}

.total-price strong {
  color: #f56c6c;
  font-size: 24px;
}
</style>
