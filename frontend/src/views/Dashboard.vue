<template>
  <div class="dashboard-page" v-loading="loading">
    <div class="page-header">
      <div class="header-left">
        <el-button @click="$router.push('/')" icon="ArrowLeft">返回首页</el-button>
        <h2>📊 Agent 系统监控面板</h2>
      </div>
      <div class="header-actions">
        <el-button type="success" @click="handleExport">导出统计报表 (CSV)</el-button>
        <el-button type="primary" @click="loadAll">刷新数据</el-button>
      </div>
    </div>

    <!-- 核心 KPI 指标 -->
    <el-row :gutter="16" class="kpi-row">
      <el-col :span="4">
        <el-card shadow="never"><el-statistic title="总对话数" :value="overview.total_conversations" /></el-card>
      </el-col>
      <el-col :span="4">
        <el-card shadow="never"><el-statistic title="今日对话" :value="overview.today_conversations" /></el-card>
      </el-col>
      <el-col :span="4">
        <el-card shadow="never"><el-statistic title="总 API 调用" :value="overview.total_api_calls" /></el-card>
      </el-col>
      <el-col :span="4">
        <el-card shadow="never">
          <el-statistic title="平均响应(ms)" :value="overview.avg_latency_ms" :precision="1" />
        </el-card>
      </el-col>
      <el-col :span="4">
        <el-card shadow="never">
          <el-statistic title="错误率(%)" :value="overview.error_rate" :precision="2" />
        </el-card>
      </el-col>
      <el-col :span="4">
        <el-card shadow="never">
          <el-statistic title="平均满意度" :value="overview.avg_satisfaction" :precision="2" />
        </el-card>
      </el-col>
    </el-row>

    <!-- 平台与向量库状态 -->
    <el-row :gutter="16" class="chart-row">
      <el-col :span="12">
        <el-card shadow="never">
          <template #header><span>Agent 使用分布</span></template>
          <div ref="agentChartRef" class="chart-box" />
        </el-card>
      </el-col>
      <el-col :span="12">
        <el-card shadow="never">
          <template #header>
            <div class="card-head">
              <span>知识库与基础设施状态</span>
              <el-tag size="small" type="success">{{ overview.knowledge.vector_store }}</el-tag>
            </div>
          </template>
          <el-descriptions :column="2" border>
            <el-descriptions-item label="知识库数">{{ overview.knowledge.knowledge_base_count }}</el-descriptions-item>
            <el-descriptions-item label="文档总数">{{ overview.knowledge.total_documents }}</el-descriptions-item>
            <el-descriptions-item label="持久化向量块">{{ overview.knowledge.total_chunks_db }}</el-descriptions-item>
            <el-descriptions-item label="Embedding 模式">{{ overview.knowledge.embedding_mode }}</el-descriptions-item>
            <el-descriptions-item label="LLM 状态">
              <el-tag size="small" :type="overview.knowledge.llm_configured ? 'success' : 'warning'">
                {{ overview.knowledge.llm_configured ? 'DeepSeek 在线' : '本地规则降级' }}
              </el-tag>
            </el-descriptions-item>
            <el-descriptions-item label="累计工具调用">{{ overview.total_tool_calls }}</el-descriptions-item>
            <el-descriptions-item label="平台商品 / 订单">
              {{ shopStats.product_count }} / {{ shopStats.order_count }}
            </el-descriptions-item>
            <el-descriptions-item label="平台注册用户">{{ shopStats.user_count }}</el-descriptions-item>
          </el-descriptions>
        </el-card>
      </el-col>
    </el-row>

    <!-- 调用与错误日志 -->
    <el-card shadow="never">
      <template #header>
        <div class="card-head">
          <span>调用与错误日志</span>
          <div class="filter-bar">
            <el-select v-model="filters.log_type" clearable placeholder="日志类型" size="small" style="width: 120px" @change="loadLogs(1)">
              <el-option label="对话 (chat)" value="chat" />
              <el-option label="知识检索 (rag)" value="rag" />
              <el-option label="意图识别 (intent)" value="intent" />
              <el-option label="Agent 调试 (test)" value="test" />
              <el-option label="数据分析 (analysis)" value="analysis" />
            </el-select>
            <el-select v-model="filters.status" clearable placeholder="状态" size="small" style="width: 110px" @change="loadLogs(1)">
              <el-option label="成功" value="success" />
              <el-option label="失败" value="error" />
            </el-select>
          </div>
        </div>
      </template>

      <el-table :data="logs" stripe style="width: 100%" v-loading="loadingLogs">
        <el-table-column prop="created_at" label="时间" width="170" />
        <el-table-column prop="log_type" label="类型" width="90" />
        <el-table-column prop="agent_type" label="Agent" width="110" />
        <el-table-column prop="endpoint" label="接口" width="190" />
        <el-table-column prop="mode" label="模式" width="90" />
        <el-table-column label="状态" width="80">
          <template #default="{ row }">
            <el-tag size="small" :type="row.status === 'success' ? 'success' : 'danger'">
              {{ row.status }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="latency_ms" label="耗时(ms)" width="95" />
        <el-table-column prop="tool_calls_count" label="工具" width="65" />
        <el-table-column prop="sources_count" label="引用" width="65" />
        <el-table-column prop="query_preview" label="请求摘要" min-width="200" show-overflow-tooltip />
      </el-table>

      <el-pagination
        v-model:current-page="page"
        :page-size="pageSize"
        :total="totalLogs"
        layout="total, prev, pager, next"
        style="margin-top: 16px; justify-content: flex-end"
        @current-change="loadLogs"
      />
    </el-card>
  </div>
</template>

<script setup>
import { nextTick, onBeforeUnmount, onMounted, reactive, ref } from 'vue'
import * as echarts from 'echarts'
import { ElMessage } from 'element-plus'
import { getStatistics } from '@/api/dashboard'
import { exportMonitorReport, getMonitorLogs, getMonitorOverview } from '@/api/monitor'

const loading = ref(false)
const loadingLogs = ref(false)
const agentChartRef = ref(null)
let chartInstance = null

const overview = reactive({
  total_conversations: 0,
  today_conversations: 0,
  avg_satisfaction: 0,
  agent_distribution: {},
  total_api_calls: 0,
  today_api_calls: 0,
  error_calls: 0,
  error_rate: 0,
  avg_latency_ms: 0,
  total_tool_calls: 0,
  knowledge: {
    knowledge_base_count: 0,
    total_documents: 0,
    total_chunks_db: 0,
    vector_store: 'chromadb',
    embedding_mode: 'local',
    llm_configured: false
  }
})

const shopStats = reactive({ product_count: 0, order_count: 0, user_count: 0 })
const filters = reactive({ log_type: '', status: '' })
const logs = ref([])
const totalLogs = ref(0)
const page = ref(1)
const pageSize = 15

const renderChart = () => {
  if (!agentChartRef.value) return
  if (!chartInstance) {
    chartInstance = echarts.init(agentChartRef.value)
  }
  const labels = { presales: '售前顾问', aftersales: '售后专员', techsupport: '技术支持', handoff: '人工转接' }
  const data = Object.entries(overview.agent_distribution).map(([k, v]) => ({
    name: labels[k] || k,
    value: v
  }))
  chartInstance.setOption({
    tooltip: { trigger: 'item' },
    legend: { bottom: 0 },
    series: [{
      type: 'pie',
      radius: ['42%', '70%'],
      data: data.length ? data : [{ name: '暂无对话', value: 0 }]
    }]
  })
}

const loadLogs = async (targetPage = page.value) => {
  page.value = targetPage
  loadingLogs.value = true
  try {
    const res = await getMonitorLogs({
      page: page.value,
      page_size: pageSize,
      log_type: filters.log_type || undefined,
      status: filters.status || undefined
    })
    logs.value = res.list || []
    totalLogs.value = res.total || 0
  } finally {
    loadingLogs.value = false
  }
}

const loadAll = async () => {
  loading.value = true
  try {
    const [mon, shop] = await Promise.all([
      getMonitorOverview(),
      getStatistics().catch(() => null)
    ])
    Object.assign(overview, mon)
    if (shop) Object.assign(shopStats, shop)
    await loadLogs(1)
    await nextTick()
    renderChart()
  } finally {
    loading.value = false
  }
}

const handleExport = async () => {
  try {
    const blob = await exportMonitorReport()
    const url = URL.createObjectURL(new Blob([blob], { type: 'text/csv;charset=utf-8' }))
    const link = document.createElement('a')
    link.href = url
    link.download = 'agent_monitor_report.csv'
    document.body.appendChild(link)
    link.click()
    link.remove()
    URL.revokeObjectURL(url)
  } catch {
    ElMessage.error('导出报表失败')
  }
}

onMounted(loadAll)
onBeforeUnmount(() => chartInstance?.dispose())
</script>

<style scoped>
.dashboard-page {
  padding: 20px;
  max-width: 1400px;
  margin: 0 auto;
}
.page-header,
.card-head {
  display: flex;
  justify-content: space-between;
  align-items: center;
}
.page-header {
  margin-bottom: 20px;
}
.header-left,
.header-actions,
.filter-bar {
  display: flex;
  align-items: center;
  gap: 10px;
}
.header-left h2 {
  margin: 0;
}
.kpi-row,
.chart-row {
  margin-bottom: 20px;
}
.chart-box {
  height: 240px;
}
</style>
