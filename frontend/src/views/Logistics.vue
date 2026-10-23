<template>
  <div class="logistics-container">
    <el-card class="box-card">
      <template #header>
        <div class="card-header">
          <span>物流信息管理</span>
          <div>
            <el-select v-model="filterStatus" placeholder="物流状态" clearable style="width: 150px; margin-right: 10px">
              <el-option label="待发货" value="pending" />
              <el-option label="运输中" value="in_transit" />
              <el-option label="已送达" value="delivered" />
              <el-option label="异常" value="exception" />
            </el-select>
            <el-select v-model="filterCompany" placeholder="物流公司" clearable style="width: 150px">
              <el-option label="顺丰速运" value="顺丰速运" />
              <el-option label="圆通速递" value="圆通速递" />
              <el-option label="中通快递" value="中通快递" />
              <el-option label="韵达快递" value="韵达快递" />
            </el-select>
          </div>
        </div>
      </template>

      <!-- 统计卡片 -->
      <el-row :gutter="20" style="margin-bottom: 20px">
        <el-col :span="6">
          <el-statistic title="总物流数" :value="stats.total" />
        </el-col>
        <el-col :span="6">
          <el-statistic title="已送达" :value="stats.delivered" />
        </el-col>
        <el-col :span="6">
          <el-statistic title="运输中" :value="stats.in_transit" />
        </el-col>
        <el-col :span="6">
          <el-statistic title="物流公司" :value="stats.company_count" />
        </el-col>
      </el-row>

      <!-- 物流列表 -->
      <el-table :data="logistics" style="width: 100%" v-loading="loading">
        <el-table-column prop="order_no" label="订单号" width="180" />
        <el-table-column prop="logistics_company" label="物流公司" width="120" />
        <el-table-column prop="tracking_number" label="物流单号" width="180" />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="getStatusTag(row.status)">
              {{ getStatusText(row.status) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="estimated_delivery" label="预计送达" width="120" />
        <el-table-column prop="node_count" label="节点数" width="80" />
        <el-table-column prop="created_at" label="创建时间" width="180" />
        <el-table-column label="操作" width="100" fixed="right">
          <template #default="{ row }">
            <el-button type="primary" link @click="viewDetail(row)">轨迹</el-button>
          </template>
        </el-table-column>
      </el-table>

      <!-- 分页 -->
      <el-pagination
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        :page-sizes="[10, 20, 50, 100]"
        layout="total, sizes, prev, pager, next, jumper"
        :total="total"
        @size-change="handleSizeChange"
        @current-change="handleCurrentChange"
        style="margin-top: 20px; justify-content: flex-end"
      />
    </el-card>

    <!-- 物流轨迹对话框 -->
    <el-dialog v-model="dialogVisible" title="物流轨迹" width="600px">
      <div v-if="currentLogistics">
        <el-descriptions :column="2" border style="margin-bottom: 20px">
          <el-descriptions-item label="订单号">{{ currentLogistics.order_no }}</el-descriptions-item>
          <el-descriptions-item label="物流公司">{{ currentLogistics.logistics_company }}</el-descriptions-item>
          <el-descriptions-item label="物流单号">{{ currentLogistics.tracking_number }}</el-descriptions-item>
          <el-descriptions-item label="状态">
            <el-tag :type="getStatusTag(currentLogistics.status)">
              {{ getStatusText(currentLogistics.status) }}
            </el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="预计送达">{{ currentLogistics.estimated_delivery }}</el-descriptions-item>
          <el-descriptions-item label="创建时间">{{ currentLogistics.created_at }}</el-descriptions-item>
        </el-descriptions>

        <h4>物流轨迹</h4>
        <el-timeline>
          <el-timeline-item
            v-for="node in nodes"
            :key="node.id"
            :timestamp="node.node_time"
            placement="top"
            :type="getTimelineType(node.status)"
          >
            <el-card>
              <p><strong>{{ node.description }}</strong></p>
              <p v-if="node.location">📍 {{ node.location }}</p>
            </el-card>
          </el-timeline-item>
        </el-timeline>
      </div>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted, watch } from 'vue'
import { getLogisticsList, getLogisticsByOrder, getLogisticsStats } from '@/api/logistics'

const loading = ref(false)
const logistics = ref([])
const total = ref(0)
const currentPage = ref(1)
const pageSize = ref(10)
const filterStatus = ref('')
const filterCompany = ref('')
const stats = ref({
  total: 0,
  delivered: 0,
  in_transit: 0,
  pending: 0,
  company_count: 0
})

const dialogVisible = ref(false)
const currentLogistics = ref(null)
const nodes = ref([])

const loadLogistics = async () => {
  loading.value = true
  try {
    const params = {
      page: currentPage.value,
      page_size: pageSize.value
    }
    if (filterStatus.value) params.status = filterStatus.value
    if (filterCompany.value) params.logistics_company = filterCompany.value

    const res = await getLogisticsList(params)
    logistics.value = res.list
    total.value = res.total
  } catch (error) {
    console.error('加载物流列表失败:', error)
  } finally {
    loading.value = false
  }
}

const loadStats = async () => {
  try {
    const res = await getLogisticsStats()
    stats.value = res
  } catch (error) {
    console.error('加载统计数据失败:', error)
  }
}

const viewDetail = async (row) => {
  try {
    const res = await getLogisticsByOrder(row.order_id)
    currentLogistics.value = res.logistics
    nodes.value = res.nodes
    dialogVisible.value = true
  } catch (error) {
    console.error('加载物流详情失败:', error)
  }
}

const getStatusText = (status) => {
  const map = {
    pending: '待发货',
    in_transit: '运输中',
    delivered: '已送达',
    exception: '异常'
  }
  return map[status] || status
}

const getStatusTag = (status) => {
  const map = {
    pending: 'info',
    in_transit: 'warning',
    delivered: 'success',
    exception: 'danger'
  }
  return map[status] || 'info'
}

const getTimelineType = (status) => {
  const map = {
    created: 'info',
    picked_up: 'primary',
    in_transit: 'warning',
    out_for_delivery: 'warning',
    delivered: 'success',
    exception: 'danger'
  }
  return map[status] || 'info'
}

const handleSizeChange = () => {
  currentPage.value = 1
  loadLogistics()
}

const handleCurrentChange = () => {
  loadLogistics()
}

watch([filterStatus, filterCompany], () => {
  currentPage.value = 1
  loadLogistics()
})

onMounted(() => {
  loadLogistics()
  loadStats()
})
</script>

<style scoped>
.logistics-container {
  padding: 20px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}
</style>
