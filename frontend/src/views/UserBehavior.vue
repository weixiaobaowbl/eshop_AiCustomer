<template>
  <div class="user-behavior-container">
    <el-card class="box-card">
      <template #header>
        <div class="card-header">
          <span>用户行为数据</span>
        </div>
      </template>

      <!-- 统计卡片 -->
      <el-row :gutter="20" style="margin-bottom: 20px">
        <el-col :span="8">
          <el-statistic title="浏览记录" :value="stats.browsing.total">
            <template #suffix>
              <span style="font-size: 14px; color: #999">({{ stats.browsing.user_count }}个用户)</span>
            </template>
          </el-statistic>
        </el-col>
        <el-col :span="8">
          <el-statistic title="收藏记录" :value="stats.favorites.total">
            <template #suffix>
              <span style="font-size: 14px; color: #999">({{ stats.favorites.user_count }}个用户)</span>
            </template>
          </el-statistic>
        </el-col>
        <el-col :span="8">
          <el-statistic title="搜索历史" :value="stats.search.total">
            <template #suffix>
              <span style="font-size: 14px; color: #999">({{ stats.search.keyword_count }}个关键词)</span>
            </template>
          </el-statistic>
        </el-col>
      </el-row>

      <!-- Tab 切换 -->
      <el-tabs v-model="activeTab" type="border-card">
        <!-- 浏览记录 -->
        <el-tab-pane label="浏览记录" name="browsing">
          <el-table :data="browsingHistory" style="width: 100%" v-loading="browsingLoading">
            <el-table-column prop="user_name" label="用户" width="120" />
            <el-table-column prop="product_name" label="商品" min-width="200" />
            <el-table-column prop="price" label="价格" width="100">
              <template #default="{ row }">
                ¥{{ row.price.toFixed(2) }}
              </template>
            </el-table-column>
            <el-table-column prop="browsing_type" label="浏览类型" width="120">
              <template #default="{ row }">
                <el-tag size="small">{{ getBrowsingTypeText(row.browsing_type) }}</el-tag>
              </template>
            </el-table-column>
            <el-table-column prop="source" label="来源" width="120" />
            <el-table-column prop="duration_seconds" label="浏览时长" width="100">
              <template #default="{ row }">
                {{ row.duration_seconds }}秒
              </template>
            </el-table-column>
            <el-table-column prop="created_at" label="浏览时间" width="180" />
          </el-table>

          <el-pagination
            v-model:current-page="browsingPage"
            v-model:page-size="browsingPageSize"
            :page-sizes="[10, 20, 50]"
            layout="total, sizes, prev, pager, next"
            :total="browsingTotal"
            @size-change="handleBrowsingSizeChange"
            @current-change="handleBrowsingCurrentChange"
            style="margin-top: 20px; justify-content: flex-end"
          />
        </el-tab-pane>

        <!-- 收藏记录 -->
        <el-tab-pane label="收藏记录" name="favorites">
          <el-table :data="favorites" style="width: 100%" v-loading="favoritesLoading">
            <el-table-column prop="user_name" label="用户" width="120" />
            <el-table-column prop="product_name" label="商品" min-width="200" />
            <el-table-column prop="price" label="价格" width="100">
              <template #default="{ row }">
                ¥{{ row.price.toFixed(2) }}
              </template>
            </el-table-column>
            <el-table-column prop="status" label="状态" width="100">
              <template #default="{ row }">
                <el-tag :type="row.status === 'active' ? 'success' : 'info'">
                  {{ row.status === 'active' ? '收藏中' : '已取消' }}
                </el-tag>
              </template>
            </el-table-column>
            <el-table-column prop="created_at" label="收藏时间" width="180" />
          </el-table>

          <el-pagination
            v-model:current-page="favoritesPage"
            v-model:page-size="favoritesPageSize"
            :page-sizes="[10, 20, 50]"
            layout="total, sizes, prev, pager, next"
            :total="favoritesTotal"
            @size-change="handleFavoritesSizeChange"
            @current-change="handleFavoritesCurrentChange"
            style="margin-top: 20px; justify-content: flex-end"
          />
        </el-tab-pane>

        <!-- 搜索历史 -->
        <el-tab-pane label="搜索历史" name="search">
          <el-table :data="searchHistory" style="width: 100%" v-loading="searchLoading">
            <el-table-column prop="user_name" label="用户" width="120" />
            <el-table-column prop="search_keyword" label="搜索关键词" min-width="200" />
            <el-table-column prop="search_results_count" label="结果数量" width="100" />
            <el-table-column prop="created_at" label="搜索时间" width="180" />
          </el-table>

          <el-pagination
            v-model:current-page="searchPage"
            v-model:page-size="searchPageSize"
            :page-sizes="[10, 20, 50]"
            layout="total, sizes, prev, pager, next"
            :total="searchTotal"
            @size-change="handleSearchSizeChange"
            @current-change="handleSearchCurrentChange"
            style="margin-top: 20px; justify-content: flex-end"
          />
        </el-tab-pane>
      </el-tabs>
    </el-card>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getBrowsingHistory, getFavorites, getSearchHistory, getBehaviorStats } from '@/api/userBehavior'

const activeTab = ref('browsing')
const stats = ref({
  browsing: { total: 0, user_count: 0, product_count: 0, avg_duration: 0 },
  favorites: { total: 0, user_count: 0, active_count: 0 },
  search: { total: 0, user_count: 0, keyword_count: 0 }
})

// 浏览记录
const browsingLoading = ref(false)
const browsingHistory = ref([])
const browsingTotal = ref(0)
const browsingPage = ref(1)
const browsingPageSize = ref(20)

// 收藏记录
const favoritesLoading = ref(false)
const favorites = ref([])
const favoritesTotal = ref(0)
const favoritesPage = ref(1)
const favoritesPageSize = ref(20)

// 搜索历史
const searchLoading = ref(false)
const searchHistory = ref([])
const searchTotal = ref(0)
const searchPage = ref(1)
const searchPageSize = ref(20)

const loadStats = async () => {
  try {
    const res = await getBehaviorStats()
    stats.value = res
  } catch (error) {
    console.error('加载统计数据失败:', error)
  }
}

const loadBrowsingHistory = async () => {
  browsingLoading.value = true
  try {
    const params = {
      page: browsingPage.value,
      page_size: browsingPageSize.value
    }
    const res = await getBrowsingHistory(params)
    browsingHistory.value = res.list
    browsingTotal.value = res.total
  } catch (error) {
    console.error('加载浏览记录失败:', error)
  } finally {
    browsingLoading.value = false
  }
}

const loadFavorites = async () => {
  favoritesLoading.value = true
  try {
    const params = {
      page: favoritesPage.value,
      page_size: favoritesPageSize.value
    }
    const res = await getFavorites(params)
    favorites.value = res.list
    favoritesTotal.value = res.total
  } catch (error) {
    console.error('加载收藏记录失败:', error)
  } finally {
    favoritesLoading.value = false
  }
}

const loadSearchHistory = async () => {
  searchLoading.value = true
  try {
    const params = {
      page: searchPage.value,
      page_size: searchPageSize.value
    }
    const res = await getSearchHistory(params)
    searchHistory.value = res.list
    searchTotal.value = res.total
  } catch (error) {
    console.error('加载搜索历史失败:', error)
  } finally {
    searchLoading.value = false
  }
}

const getBrowsingTypeText = (type) => {
  const map = {
    product_detail: '商品详情',
    category: '分类页',
    search_result: '搜索结果',
    recommendation: '推荐'
  }
  return map[type] || type
}

const handleBrowsingSizeChange = () => {
  browsingPage.value = 1
  loadBrowsingHistory()
}

const handleBrowsingCurrentChange = () => {
  loadBrowsingHistory()
}

const handleFavoritesSizeChange = () => {
  favoritesPage.value = 1
  loadFavorites()
}

const handleFavoritesCurrentChange = () => {
  loadFavorites()
}

const handleSearchSizeChange = () => {
  searchPage.value = 1
  loadSearchHistory()
}

const handleSearchCurrentChange = () => {
  loadSearchHistory()
}

onMounted(() => {
  loadStats()
  loadBrowsingHistory()
  loadFavorites()
  loadSearchHistory()
})
</script>

<style scoped>
.user-behavior-container {
  padding: 20px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}
</style>
