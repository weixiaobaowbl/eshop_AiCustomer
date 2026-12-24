<template>
  <div class="agents-page" v-loading="loading">
    <div class="page-header">
      <div class="header-left">
        <el-button @click="$router.push('/')" icon="ArrowLeft">返回首页</el-button>
        <h2>🤖 Agent 管理与配置</h2>
      </div>
      <div class="header-actions">
        <el-button type="success" @click="openTest('presales', 'intent')">路由意图测试</el-button>
        <el-button @click="loadAll">刷新</el-button>
      </div>
    </div>

    <!-- 顶部统计概览 -->
    <el-row :gutter="16" class="summary-row">
      <el-col :span="6">
        <el-card shadow="never">
          <el-statistic title="已配置专业 Agent" :value="agents.length" />
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="never">
          <el-statistic title="已注册业务工具" :value="tools.length" />
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="never">
          <el-statistic title="可用知识库" :value="knowledgeBases.length" />
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="never">
          <div class="runtime-mode">
            <div class="runtime-title">编排引擎</div>
            <el-tag type="primary">LangGraph + Function Calling</el-tag>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <!-- Agent 卡片列表 -->
    <div class="agent-grid">
      <el-card v-for="agent in agents" :key="agent.type" class="agent-card" shadow="hover">
        <div class="card-top">
          <div>
            <h3>{{ agent.name }}</h3>
            <el-tag size="small" :type="agentTagType(agent.type)">{{ agent.type }}</el-tag>
          </div>
          <el-switch
            :model-value="agent.enabled"
            active-text="运行中"
            inactive-text="已停用"
            @change="val => toggleAgentEnabled(agent, val)"
          />
        </div>

        <p class="agent-desc">{{ agent.description }}</p>

        <el-descriptions :column="2" size="small" border>
          <el-descriptions-item label="绑定知识库">{{ kbName(agent.knowledge_base_id) }}</el-descriptions-item>
          <el-descriptions-item label="温度 / Token">{{ agent.temperature }} / {{ agent.max_tokens }}</el-descriptions-item>
          <el-descriptions-item label="RAG Top-K">{{ agent.top_k }}</el-descriptions-item>
          <el-descriptions-item label="相似度阈值">{{ agent.threshold }}</el-descriptions-item>
        </el-descriptions>

        <div class="tools-line">
          <span class="tools-label">已绑定工具：</span>
          <el-tag v-for="t in agent.tools" :key="t" size="small" effect="plain" style="margin: 2px 4px 2px 0">
            {{ t }}
          </el-tag>
          <span v-if="!agent.tools?.length" class="empty-tip">无</span>
        </div>

        <div class="card-actions">
          <el-button type="primary" size="small" @click="openConfig(agent)">编辑配置</el-button>
          <el-button type="success" size="small" @click="openTest(agent.type, 'agent')">单独测试</el-button>
          <el-button size="small" @click="handleReset(agent)">恢复默认</el-button>
        </div>
      </el-card>
    </div>

    <!-- 工具总览表 -->
    <el-card class="tools-card" shadow="never">
      <template #header>
        <div class="card-header">
          <span>🔧 已注册工具列表（LangChain StructuredTool）</span>
          <el-tag size="small" type="info">共 {{ tools.length }} 个</el-tag>
        </div>
      </template>
      <el-table :data="tools" stripe style="width: 100%">
        <el-table-column prop="name" label="工具名称" width="180" />
        <el-table-column prop="description" label="功能描述" min-width="260" />
        <el-table-column label="默认所属 Agent" width="160">
          <template #default="{ row }">
            <el-tag
              v-for="a in row.agents"
              :key="a"
              size="small"
              :type="agentTagType(a)"
              style="margin-right: 4px"
            >
              {{ a }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="入参说明" min-width="260">
          <template #default="{ row }">
            <div v-for="(desc, key) in row.parameters" :key="key" class="param-line">
              <code>{{ key }}</code>：{{ desc }}
            </div>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <AgentConfigDialog
      v-model:visible="configVisible"
      :agent="editingAgent"
      :knowledge-bases="knowledgeBases"
      :all-tools="tools"
      @saved="loadAll"
    />

    <AgentTestDialog
      v-model:visible="testVisible"
      :agents="agents"
      :initial-agent-type="testAgentType"
      :initial-tab="testTab"
    />
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { getAgentsList, getAgentTools, resetAgentConfig, updateAgentConfig } from '@/api/agents'
import { getKnowledgeBases } from '@/api/knowledge'
import AgentConfigDialog from '@/components/AgentConfigDialog.vue'
import AgentTestDialog from '@/components/AgentTestDialog.vue'

const loading = ref(false)
const agents = ref([])
const tools = ref([])
const knowledgeBases = ref([])

const configVisible = ref(false)
const editingAgent = ref(null)
const testVisible = ref(false)
const testAgentType = ref('presales')
const testTab = ref('agent')

const agentTagType = type => ({ presales: 'success', aftersales: 'warning', techsupport: 'danger' }[type] || 'info')

const kbName = id => {
  if (!id) return '未绑定'
  const found = knowledgeBases.value.find(kb => kb.id === id)
  return found ? found.name : id
}

const loadAll = async () => {
  loading.value = true
  try {
    const [agentList, toolList, kbList] = await Promise.all([
      getAgentsList(),
      getAgentTools(),
      getKnowledgeBases()
    ])
    agents.value = agentList || []
    tools.value = toolList || []
    knowledgeBases.value = kbList || []
  } finally {
    loading.value = false
  }
}

const openConfig = agent => {
  editingAgent.value = agent
  configVisible.value = true
}

const openTest = (agentType, tab) => {
  testAgentType.value = agentType
  testTab.value = tab
  testVisible.value = true
}

const toggleAgentEnabled = async (agent, enabled) => {
  await updateAgentConfig(agent.type, { enabled })
  agent.enabled = enabled
  ElMessage.success(`${agent.name} 已${enabled ? '启用' : '停用'}`)
}

const handleReset = async agent => {
  await ElMessageBox.confirm(`确认将「${agent.name}」恢复为默认配置吗？`, '恢复默认', { type: 'warning' })
  await resetAgentConfig(agent.type)
  ElMessage.success('已恢复默认配置')
  await loadAll()
}

onMounted(loadAll)
</script>

<style scoped>
.agents-page {
  padding: 20px;
  max-width: 1400px;
  margin: 0 auto;
}
.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}
.header-left,
.header-actions {
  display: flex;
  align-items: center;
  gap: 12px;
}
.header-left h2 {
  margin: 0;
}
.summary-row {
  margin-bottom: 20px;
}
.runtime-mode {
  display: flex;
  flex-direction: column;
  gap: 8px;
}
.runtime-title {
  font-size: 12px;
  color: #909399;
}
.agent-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(360px, 1fr));
  gap: 16px;
  margin-bottom: 20px;
}
.card-top {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  margin-bottom: 10px;
}
.card-top h3 {
  margin: 0 0 6px 0;
}
.agent-desc {
  color: #606266;
  font-size: 13px;
  line-height: 1.5;
  min-height: 40px;
  margin: 0 0 12px 0;
}
.tools-line {
  margin: 12px 0;
  font-size: 13px;
}
.tools-label {
  color: #606266;
  margin-right: 4px;
}
.empty-tip {
  color: #909399;
}
.card-actions {
  display: flex;
  gap: 8px;
  margin-top: 12px;
}
.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}
.param-line {
  font-size: 12px;
  color: #606266;
  line-height: 1.6;
}
</style>
