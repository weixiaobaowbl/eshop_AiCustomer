<template>
  <div class="products-page">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>{{ userStore.isAdmin ? '商品管理' : '商品浏览' }}</span>
          <el-button v-if="userStore.isAdmin" type="primary" @click="$router.push('/products/create')">
            <el-icon><Plus /></el-icon>
            创建商品
          </el-button>
        </div>
      </template>

      <!-- 搜索和筛选 -->
      <div class="filter-bar">
        <el-input
          v-model="searchQuery"
          placeholder="搜索商品名称..."
          style="width: 300px"
          clearable
          @clear="handleSearch"
          @keyup.enter="handleSearch"
        >
          <template #append>
            <el-button @click="handleSearch">
              <el-icon><Search /></el-icon>
            </el-button>
          </template>
        </el-input>

        <el-select v-model="selectedCategory" placeholder="选择分类" clearable @change="handleSearch">
          <el-option
            v-for="category in categories"
            :key="category.id"
            :label="category.name"
            :value="category.id"
          />
        </el-select>
      </div>

      <!-- 商品列表 -->
      <el-row :gutter="20" class="product-grid">
        <el-col :xs="24" :sm="12" :md="8" :lg="6" v-for="product in products" :key="product.id">
          <el-card shadow="hover" class="product-card" @click="$router.push(`/products/${product.id}`)">
            <div class="product-image">
              <el-image
                :src="product.main_image || 'https://via.placeholder.com/300x300'"
                fit="cover"
                style="width: 100%; height: 200px"
              />
            </div>
            <div class="product-info">
              <h3>{{ product.name }}</h3>
              <p class="description">{{ product.description }}</p>
              <div class="product-meta">
                <span class="price">¥{{ product.price.toFixed(2) }}</span>
                <span class="stock">库存：{{ product.stock }}</span>
              </div>
              <div class="product-actions" v-if="userStore.isAdmin">
                <el-button size="small" @click.stop="handleEdit(product.id)">编辑</el-button>
                <el-button size="small" type="danger" @click.stop="handleDelete(product.id)">删除</el-button>
              </div>
            </div>
          </el-card>
        </el-col>
      </el-row>

      <!-- 空状态 -->
      <el-empty v-if="products.length === 0" description="暂无商品" />

      <!-- 分页 -->
      <div class="pagination" v-if="total > 0">
        <el-pagination
          v-model:current-page="currentPage"
          v-model:page-size="pageSize"
          :page-sizes="[10, 20, 50, 100]"
          :total="total"
          layout="total, sizes, prev, pager, next, jumper"
          @size-change="handleSizeChange"
          @current-change="handlePageChange"
        />
      </div>
    </el-card>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { useUserStore } from '@/stores/user'
import { getProducts, getCategories, deleteProduct } from '@/api/products'

const router = useRouter()
const userStore = useUserStore()

const products = ref([])
const categories = ref([])
const total = ref(0)
const currentPage = ref(1)
const pageSize = ref(10)
const searchQuery = ref('')
const selectedCategory = ref(null)

// 加载商品列表
const loadProducts = async () => {
  try {
    const params = {
      page: currentPage.value,
      pageSize: pageSize.value
    }
    if (searchQuery.value) {
      params.search = searchQuery.value
    }
    if (selectedCategory.value) {
      params.category_id = selectedCategory.value
    }

    const data = await getProducts(params)
    products.value = data.list
    total.value = data.total
  } catch (error) {
    ElMessage.error('加载商品列表失败')
  }
}

// 加载分类列表
const loadCategories = async () => {
  try {
    const data = await getCategories()
    categories.value = data
  } catch (error) {
    console.error('加载分类失败', error)
  }
}

// 搜索
const handleSearch = () => {
  currentPage.value = 1
  loadProducts()
}

// 分页
const handleSizeChange = (size) => {
  pageSize.value = size
  currentPage.value = 1
  loadProducts()
}

const handlePageChange = (page) => {
  currentPage.value = page
  loadProducts()
}

// 编辑商品
const handleEdit = (id) => {
  router.push(`/products/${id}/edit`)
}

// 删除商品
const handleDelete = async (id) => {
  try {
    await ElMessageBox.confirm('确定要删除这个商品吗？', '提示', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    })

    await deleteProduct(id)
    ElMessage.success('删除成功')
    loadProducts()
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('删除失败')
    }
  }
}

onMounted(() => {
  loadProducts()
  loadCategories()
})
</script>

<style scoped>
.products-page {
  padding: 20px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.filter-bar {
  display: flex;
  gap: 15px;
  margin-bottom: 20px;
}

.product-grid {
  margin-top: 20px;
}

.product-card {
  cursor: pointer;
  transition: transform 0.3s;
  margin-bottom: 20px;
}

.product-card:hover {
  transform: translateY(-5px);
}

.product-image {
  width: 100%;
  height: 200px;
  overflow: hidden;
  border-radius: 4px;
}

.product-info {
  padding: 15px 0 0;
}

.product-info h3 {
  margin: 0 0 10px 0;
  font-size: 16px;
  color: #333;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.description {
  margin: 0 0 10px 0;
  font-size: 14px;
  color: #666;
  overflow: hidden;
  text-overflow: ellipsis;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  min-height: 42px;
}

.product-meta {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 10px;
}

.price {
  font-size: 18px;
  font-weight: bold;
  color: #f56c6c;
}

.stock {
  font-size: 14px;
  color: #999;
}

.product-actions {
  display: flex;
  gap: 10px;
  margin-top: 10px;
}

.pagination {
  margin-top: 30px;
  display: flex;
  justify-content: center;
}
</style>
