<template>
  <el-dialog
    :model-value="visible"
    title="Agent 调试与意图路由测试"
    width="740px"
    @close="$emit('update:visible', false)"
  >
    <el-tabs v-model="activeTab">
      <el-tab-pane label="单 Agent 调试" name="agent">
        <div class="test-bar">
          <el-select v-model="targetAgentType" style="width: 170px">
            <el-option v-for="a in agents" :key="a.type" :label="a.name" :value="a.type" />
          </el-select>
          <el-input
            v-model="testMessage"
            placeholder="输入测试问题，按 Enter 执行..."
            @keyup.enter="runAgentTest"
          />
          <el-button type="primary" :loading="testingAgent" @click="runAgentTest">运行测试</el-button>
        </div>

        <div v-if="agentResult" class="result-panel">
          <div class="result-meta">
            <el-tag type="primary">{{ agentResult.agent_name }}</el-tag>
            <el-tag type="info">模式：{{ agentResult.mode }}</el-tag>
            <el-tag type="success">耗时：{{ agentResult.latency_ms }} ms</el-tag>
          </div>

          <el-card shadow="never" class="reply-card">
            <div class="section-label">回复内容</div>
            <div class="markdown-body" v-html="renderMarkdown(agentResult.reply)" />
          </el-card>

          <div v-if="agentResult.tool_calls?.length" class="detail-block">
            <div class="section-label">工具调用过程 ({{ agentResult.tool_calls.length }})</div>
            <div v-for="(call, idx) in agentResult.tool_calls" :key="idx" class="detail-item">
              <div class="detail-head">
                <strong>{{ call.tool_name }}</strong>
                <el-tag size="small" :type="call.success ? 'success' : 'danger'">
                  {{ call.success ? '成功' : '失败' }}
                </el-tag>
              </div>
              <div class="code-line">入参：{{ JSON.stringify(call.args) }}</div>
              <div class="code-line" v-if="call.success">
                输出：{{ JSON.stringify(call.data).slice(0, 300) }}
              </div>
              <div class="err-line" v-else>错误：{{ call.error }}</div>
            </div>
          </div>

          <div v-if="agentResult.sources?.length" class="detail-block">
            <div class="section-label">知识库检索命中 ({{ agentResult.sources.length }})</div>
            <div v-for="src in agentResult.sources" :key="src.chunk_id" class="detail-item">
              <div class="detail-head">
                <span>{{ src.knowledge_base_name }} / {{ src.document_name }}</span>
                <el-tag size="small" type="success">{{ (src.score * 100).toFixed(1) }}%</el-tag>
              </div>
              <div class="snippet">{{ src.content.slice(0, 220) }}...</div>
            </div>
          </div>
        </div>
      </el-tab-pane>

      <el-tab-pane label="路由意图测试" name="intent">
        <div class="test-bar">
          <el-select v-model="previousAgent" clearable placeholder="上一轮 Agent（可选）" style="width: 180px">
            <el-option v-for="a in agents" :key="a.type" :label="a.name" :value="a.type" />
          </el-select>
          <el-input
            v-model="intentMessage"
            placeholder="输入任意用户问题测试路由分类..."
            @keyup.enter="runIntentTest"
          />
          <el-button type="success" :loading="testingIntent" @click="runIntentTest">检测意图</el-button>
        </div>

        <el-descriptions v-if="intentResult" :column="2" border style="margin-top: 16px">
          <el-descriptions-item label="目标意图">{{ intentResult.intent }}</el-descriptions-item>
          <el-descriptions-item label="置信度">{{ (intentResult.confidence * 100).toFixed(0) }}%</el-descriptions-item>
          <el-descriptions-item label="分类模式">{{ intentResult.mode }}</el-descriptions-item>
          <el-descriptions-item label="耗时">{{ intentResult.latency_ms }} ms</el-descriptions-item>
          <el-descriptions-item label="判定依据" :span="2">{{ intentResult.reason }}</el-descriptions-item>
        </el-descriptions>
      </el-tab-pane>
    </el-tabs>
  </el-dialog>
</template>

<script setup>
import { ref, watch } from 'vue'
import MarkdownIt from 'markdown-it'
import { detectIntent, testSingleAgent } from '@/api/agents'

const props = defineProps({
  visible: Boolean,
  agents: { type: Array, default: () => [] },
  initialAgentType: { type: String, default: 'presales' },
  initialTab: { type: String, default: 'agent' }
})

defineEmits(['update:visible'])

const md = new MarkdownIt({ html: false, linkify: true, breaks: true })
const activeTab = ref('agent')
const targetAgentType = ref('presales')
const testMessage = ref('')
const testingAgent = ref(false)
const agentResult = ref(null)

const previousAgent = ref('')
const intentMessage = ref('')
const testingIntent = ref(false)
const intentResult = ref(null)

watch(
  () => props.visible,
  open => {
    if (!open) return
    activeTab.value = props.initialTab || 'agent'
    targetAgentType.value = props.initialAgentType || 'presales'
  }
)

const renderMarkdown = text => md.render(text || '')

const runAgentTest = async () => {
  if (!testMessage.value.trim()) return
  testingAgent.value = true
  try {
    agentResult.value = await testSingleAgent(targetAgentType.value, testMessage.value.trim())
  } finally {
    testingAgent.value = false
  }
}

const runIntentTest = async () => {
  if (!intentMessage.value.trim()) return
  testingIntent.value = true
  try {
    intentResult.value = await detectIntent({
      message: intentMessage.value.trim(),
      previous_agent: previousAgent.value || undefined
    })
  } finally {
    testingIntent.value = false
  }
}
</script>

<style scoped>
.test-bar {
  display: flex;
  gap: 10px;
}
.result-panel {
  margin-top: 16px;
}
.result-meta {
  display: flex;
  gap: 8px;
  margin-bottom: 12px;
}
.reply-card {
  margin-bottom: 12px;
}
.section-label {
  font-size: 13px;
  font-weight: 600;
  color: #303133;
  margin-bottom: 8px;
}
.detail-block {
  margin-top: 12px;
}
.detail-item {
  padding: 10px;
  border-radius: 6px;
  background: #f5f7fa;
  margin-bottom: 8px;
  font-size: 12px;
}
.detail-head {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 4px;
}
.code-line {
  color: #606266;
  word-break: break-all;
}
.err-line {
  color: #f56c6c;
}
.snippet {
  color: #606266;
  line-height: 1.5;
}
</style>
