<template>
  <div class="product-detail-page">
    <el-card v-if="product">
      <el-page-header @back="$router.push('/products')" content="商品详情" />

      <div class="product-content">
        <div class="product-images">
          <el-image
            :src="product.main_image || 'https://via.placeholder.com/600x600'"
            fit="cover"
            style="width: 100%; height: 500px; border-radius: 8px"
          />
        </div>

        <div class="product-info">
          <h1>{{ product.name }}</h1>

          <div class="product-stats">
            <div class="stat-item">
              <span class="label">价格</span>
              <span class="value price">¥{{ product.price.toFixed(2) }}</span>
            </div>
            <div class="stat-item">
              <span class="label">库存</span>
              <span class="value">{{ product.stock }}</span>
            </div>
            <div class="stat-item">
              <span class="label">状态</span>
              <el-tag :type="product.status === 'active' ? 'success' : 'info'">
                {{ product.status === 'active' ? '上架' : '下架' }}
              </el-tag>
            </div>
          </div>

          <el-divider />

          <div class="product-description">
            <h3>商品描述</h3>
            <p>{{ product.description || '暂无描述' }}</p>
          </div>

          <div class="product-specs" v-if="product.specifications">
            <h3>规格参数</h3>
            <el-descriptions :column="1" border>
              <el-descriptions-item
                v-for="(value, key) in product.specifications"
                :key="key"
                :label="key"
              >
                {{ value }}
              </el-descriptions-item>
            </el-descriptions>
          </div>

          <div class="product-actions" v-if="!userStore.isAdmin">
            <el-input-number
              v-model="quantity"
              :min="1"
              :max="product.stock"
              size="large"
              style="width: 150px; margin-right: 15px"
            />
            <el-button
              type="primary"
              size="large"
              :disabled="product.stock === 0"
              :loading="addingToCart"
              @click="handleAddToCart"
            >
              加入购物车
            </el-button>
          </div>
          <div class="product-actions" v-else>
            <el-button type="primary" size="large" @click="$router.push(`/products/${product.id}/edit`)">
              编辑商品
            </el-button>
          </div>
        </div>
      </div>
    </el-card>

    <el-empty v-else description="商品不存在" />
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { getProduct } from '@/api/products'
import { addToCart } from '@/api/orders'
import { useUserStore } from '@/stores/user'

const route = useRoute()
const router = useRouter()
const userStore = useUserStore()
const product = ref(null)
const quantity = ref(1)
const addingToCart = ref(false)

const loadProduct = async () => {
  try {
    const productId = route.params.id
    const data = await getProduct(productId)
    product.value = data
  } catch (error) {
    console.error('加载商品详情失败:', error)
    ElMessage.error('加载商品详情失败')
  }
}

// 加入购物车
const handleAddToCart = async () => {
  if (!product.value) return

  addingToCart.value = true
  try {
    await addToCart({
      product_id: product.value.id,
      quantity: quantity.value
    })
    ElMessage.success('已添加到购物车')
    // 可以选择跳转到购物车或留在当前页面
    // router.push('/cart')
  } catch (error) {
    console.error('添加购物车失败:', error)
    ElMessage.error('添加购物车失败')
  } finally {
    addingToCart.value = false
  }
}

onMounted(() => {
  loadProduct()
})
</script>

<style scoped>
.product-detail-page {
  padding: 20px;
  max-width: 1200px;
  margin: 0 auto;
}

.product-content {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 40px;
  margin-top: 30px;
}

.product-info h1 {
  font-size: 28px;
  margin: 0 0 20px 0;
  color: #333;
}

.product-stats {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.stat-item {
  display: flex;
  align-items: center;
  gap: 15px;
}

.stat-item .label {
  font-size: 14px;
  color: #666;
  min-width: 60px;
}

.stat-item .value {
  font-size: 16px;
  color: #333;
}

.price {
  font-size: 32px !important;
  font-weight: bold;
  color: #f56c6c !important;
}

.product-description,
.product-specs {
  margin-top: 30px;
}

.product-description h3,
.product-specs h3 {
  font-size: 18px;
  margin: 0 0 15px 0;
  color: #333;
}

.product-description p {
  font-size: 14px;
  line-height: 1.8;
  color: #666;
}

.product-actions {
  margin-top: 40px;
  display: flex;
  gap: 15px;
}

@media (max-width: 768px) {
  .product-content {
    grid-template-columns: 1fr;
  }
}
</style>
