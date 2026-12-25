<template>
  <div class="analysis-page">
    <div class="page-header">
      <div class="header-left">
        <el-button @click="$router.push('/')">返回首页</el-button>
        <div>
          <h2>电商数据分析 Agent</h2>
          <span class="subtitle">自然语言转只读 SQL · 自动统计洞察 · ECharts 可视化 · Markdown 报告</span>
        </div>
      </div>
      <div class="header-actions">
        <el-button @click="schemaVisible = true">数据表结构</el-button>
        <el-button type="danger" plain :disabled="!store.messages.length" @click="store.clearMessages()">
          清空记录
        </el-button>
      </div>
    </div>

    <el-card class="chat-shell" body-style="display:flex;flex-direction:column;height:100%;padding:16px">
      <div class="messages-area" ref="scrollRef">
        <div v-if="!store.messages.length" class="empty-welcome">
          <h3>选择以下常用分析场景，或直接输入运营问题</h3>
          <div class="preset-grid">
            <el-tag
              v-for="item in store.presets"
              :key="item"
              size="large"
              effect="plain"
              class="preset-tag"
              @click="handlePreset(item)"
            >
              {{ item }}
            </el-tag>
          </div>
        </div>

        <AnalysisMessage v-for="msg in store.messages" :key="msg.id" :message="msg" />
      </div>

      <div class="quick-bar" v-if="store.messages.length && store.presets.length">
        <el-tag
          v-for="item in store.presets.slice(0, 4)"
          :key="item"
          size="small"
          effect="plain"
          class="preset-tag"
          @click="handlePreset(item)"
        >
          {{ item }}
        </el-tag>
      </div>

      <div class="input-bar">
        <el-input
          v-model="question"
          placeholder="例如：销售额最高的 10 个商品有哪些？支持连续追问..."
          :disabled="store.isLoading"
          size="large"
          @keyup.enter="handleSend"
        />
        <el-button type="primary" size="large" :loading="store.isLoading" @click="handleSend">
          开始分析
        </el-button>
      </div>
    </el-card>

    <el-dialog v-model="schemaVisible" title="支持分析的电商业务表（只读）" width="760px">
      <el-table :data="store.schema" border size="small">
        <el-table-column prop="table" label="表名" width="210" />
        <el-table-column prop="label" label="说明" width="130" />
        <el-table-column prop="key_fields" label="核心字段" />
      </el-table>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, watch, nextTick, onMounted } from 'vue'
import { useAnalysisStore } from '@/stores/analysis'
import AnalysisMessage from '@/components/analysis/AnalysisMessage.vue'

const store = useAnalysisStore()
const question = ref('')
const schemaVisible = ref(false)
const scrollRef = ref(null)

const scrollToBottom = async () => {
  await nextTick()
  if (scrollRef.value) {
    scrollRef.value.scrollTop = scrollRef.value.scrollHeight
  }
}

const handleSend = async () => {
  if (!question.value.trim() || store.isLoading) return
  const q = question.value
  question.value = ''
  await store.sendQuestion(q)
  await scrollToBottom()
}

const handlePreset = async (preset) => {
  if (store.isLoading) return
  await store.sendQuestion(preset)
  await scrollToBottom()
}

watch(() => store.messages.length, scrollToBottom)

onMounted(() => {
  store.loadMeta()
})
</script>

<style scoped>
.analysis-page {
  max-width: 1280px;
  margin: 0 auto;
  padding: 20px;
  height: 100vh;
  box-sizing: border-box;
  display: flex;
  flex-direction: column;
}
.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}
.header-left {
  display: flex;
  align-items: center;
  gap: 14px;
}
.header-left h2 {
  margin: 0;
  font-size: 20px;
  color: #303133;
}
.subtitle {
  font-size: 12px;
  color: #909399;
}
.header-actions {
  display: flex;
  gap: 10px;
}
.chat-shell {
  flex: 1;
  min-height: 0;
}
.messages-area {
  flex: 1;
  overflow-y: auto;
  padding-right: 6px;
}
.empty-welcome {
  text-align: center;
  padding: 60px 20px;
}
.empty-welcome h3 {
  margin: 0 0 20px;
  color: #606266;
  font-weight: 500;
}
.preset-grid {
  display: flex;
  flex-wrap: wrap;
  justify-content: center;
  gap: 10px;
  max-width: 820px;
  margin: 0 auto;
}
.preset-tag {
  cursor: pointer;
}
.preset-tag:hover {
  border-color: #409eff;
  color: #409eff;
}
.quick-bar {
  display: flex;
  gap: 8px;
  flex-wrap: wrap;
  padding: 8px 0;
  border-top: 1px solid #f0f2f5;
}
.input-bar {
  display: flex;
  gap: 10px;
  margin-top: 10px;
}
</style>
