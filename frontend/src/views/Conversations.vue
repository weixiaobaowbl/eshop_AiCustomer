<template>
  <div class="conversations-container">
    <el-card class="box-card">
      <template #header>
        <div class="card-header">
          <span>客服对话记录</span>
          <div>
            <el-select v-model="filterAgentType" placeholder="Agent类型" clearable style="width: 150px; margin-right: 10px">
              <el-option label="售前咨询" value="presales" />
              <el-option label="售后处理" value="aftersales" />
              <el-option label="技术支持" value="techsupport" />
            </el-select>
            <el-select v-model="filterStatus" placeholder="状态" clearable style="width: 120px">
              <el-option label="进行中" value="active" />
              <el-option label="已结束" value="closed" />
              <el-option label="已转接" value="transferred" />
            </el-select>
          </div>
        </div>
      </template>

      <!-- 统计卡片 -->
      <el-row :gutter="20" style="margin-bottom: 20px">
        <el-col :span="6">
          <el-statistic title="总对话数" :value="stats.total" />
        </el-col>
        <el-col :span="6">
          <el-statistic title="平均满意度" :value="stats.avg_rating" :precision="2" />
        </el-col>
        <el-col :span="4">
          <el-statistic title="售前" :value="stats.presales" />
        </el-col>
        <el-col :span="4">
          <el-statistic title="售后" :value="stats.aftersales" />
        </el-col>
        <el-col :span="4">
          <el-statistic title="技术支持" :value="stats.techsupport" />
        </el-col>
      </el-row>

      <!-- 对话列表 -->
      <el-table :data="conversations" style="width: 100%" v-loading="loading">
        <el-table-column prop="conversation_no" label="对话编号" width="180" />
        <el-table-column prop="user_name" label="用户" width="120" />
        <el-table-column prop="agent_type" label="Agent类型" width="120">
          <template #default="{ row }">
            <el-tag :type="getAgentTypeTag(row.agent_type)">
              {{ getAgentTypeText(row.agent_type) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="topic" label="主题" min-width="200" />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="getStatusTag(row.status)">
              {{ getStatusText(row.status) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="satisfaction_rating" label="满意度" width="100">
          <template #default="{ row }">
            <span v-if="row.satisfaction_rating">
              {{ row.satisfaction_rating }}星
            </span>
            <span v-else>-</span>
          </template>
        </el-table-column>
        <el-table-column prop="message_count" label="消息数" width="80" />
        <el-table-column prop="started_at" label="开始时间" width="180" />
        <el-table-column label="操作" width="100" fixed="right">
          <template #default="{ row }">
            <el-button type="primary" link @click="viewDetail(row)">详情</el-button>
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

    <!-- 对话详情对话框 -->
    <el-dialog v-model="dialogVisible" title="对话详情" width="800px">
      <div v-if="currentConversation">
        <el-descriptions :column="2" border>
          <el-descriptions-item label="对话编号">{{ currentConversation.conversation_no }}</el-descriptions-item>
          <el-descriptions-item label="用户">{{ currentConversation.user_name }}</el-descriptions-item>
          <el-descriptions-item label="Agent类型">
            <el-tag :type="getAgentTypeTag(currentConversation.agent_type)">
              {{ getAgentTypeText(currentConversation.agent_type) }}
            </el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="状态">
            <el-tag :type="getStatusTag(currentConversation.status)">
              {{ getStatusText(currentConversation.status) }}
            </el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="主题" :span="2">{{ currentConversation.topic }}</el-descriptions-item>
          <el-descriptions-item label="满意度">{{ currentConversation.satisfaction_rating }}星</el-descriptions-item>
          <el-descriptions-item label="消息数">{{ currentConversation.message_count }}</el-descriptions-item>
          <el-descriptions-item label="开始时间">{{ currentConversation.started_at }}</el-descriptions-item>
          <el-descriptions-item label="结束时间">{{ currentConversation.ended_at || '-' }}</el-descriptions-item>
        </el-descriptions>

        <div style="margin-top: 20px">
          <h4>对话记录</h4>
          <div class="message-list">
            <div v-for="msg in messages" :key="msg.id" :class="['message-item', msg.sender_type]">
              <div class="message-header">
                <span class="sender-name">{{ msg.sender_name }}</span>
                <span class="message-time">{{ msg.created_at }}</span>
              </div>
              <div class="message-content">{{ msg.content }}</div>
            </div>
          </div>
        </div>
      </div>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted, watch } from 'vue'
import { getConversations, getConversationDetail, getConversationStats } from '@/api/conversations'

const loading = ref(false)
const conversations = ref([])
const total = ref(0)
const currentPage = ref(1)
const pageSize = ref(10)
const filterAgentType = ref('')
const filterStatus = ref('')
const stats = ref({
  total: 0,
  avg_rating: 0,
  presales: 0,
  aftersales: 0,
  techsupport: 0
})

const dialogVisible = ref(false)
const currentConversation = ref(null)
const messages = ref([])

const loadConversations = async () => {
  loading.value = true
  try {
    const params = {
      page: currentPage.value,
      page_size: pageSize.value
    }
    if (filterAgentType.value) params.agent_type = filterAgentType.value
    if (filterStatus.value) params.status = filterStatus.value

    const res = await getConversations(params)
    conversations.value = res.list
    total.value = res.total
  } catch (error) {
    console.error('加载对话列表失败:', error)
  } finally {
    loading.value = false
  }
}

const loadStats = async () => {
  try {
    const res = await getConversationStats()
    stats.value = res
  } catch (error) {
    console.error('加载统计数据失败:', error)
  }
}

const viewDetail = async (row) => {
  try {
    const res = await getConversationDetail(row.id)
    currentConversation.value = res.conversation
    messages.value = res.messages
    dialogVisible.value = true
  } catch (error) {
    console.error('加载对话详情失败:', error)
  }
}

const getAgentTypeText = (type) => {
  const map = {
    presales: '售前咨询',
    aftersales: '售后处理',
    techsupport: '技术支持'
  }
  return map[type] || type
}

const getAgentTypeTag = (type) => {
  const map = {
    presales: 'success',
    aftersales: 'warning',
    techsupport: 'danger'
  }
  return map[type] || 'info'
}

const getStatusText = (status) => {
  const map = {
    active: '进行中',
    closed: '已结束',
    transferred: '已转接'
  }
  return map[status] || status
}

const getStatusTag = (status) => {
  const map = {
    active: 'success',
    closed: 'info',
    transferred: 'warning'
  }
  return map[status] || 'info'
}

const handleSizeChange = () => {
  currentPage.value = 1
  loadConversations()
}

const handleCurrentChange = () => {
  loadConversations()
}

watch([filterAgentType, filterStatus], () => {
  currentPage.value = 1
  loadConversations()
})

onMounted(() => {
  loadConversations()
  loadStats()
})
</script>

<style scoped>
.conversations-container {
  padding: 20px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.message-list {
  max-height: 400px;
  overflow-y: auto;
  border: 1px solid #eee;
  border-radius: 4px;
  padding: 10px;
}

.message-item {
  margin-bottom: 15px;
  padding: 10px;
  border-radius: 4px;
}

.message-item.customer {
  background: #f0f9ff;
}

.message-item.agent {
  background: #f0f0f0;
}

.message-item.system {
  background: #fff7e6;
}

.message-header {
  display: flex;
  justify-content: space-between;
  margin-bottom: 5px;
  font-size: 12px;
  color: #666;
}

.sender-name {
  font-weight: bold;
}

.message-content {
  font-size: 14px;
  line-height: 1.6;
  white-space: pre-wrap;
  word-break: break-word;
}
</style>
