<template>
  <div :class="['msg-row', message.role]">
    <el-avatar :size="36" :style="{ background: message.role === 'user' ? '#409EFF' : '#67C23A' }">
      {{ message.role === 'user' ? '管' : 'BI' }}
    </el-avatar>

    <div :class="['msg-card', { 'is-error': message.isError }]">
      <div v-if="message.progress" class="progress-line">
        <el-icon class="is-loading"><Loading /></el-icon>
        <span>{{ message.progress }}</span>
      </div>

      <div v-if="message.content" class="summary-text">{{ message.content }}</div>

      <div v-if="message.trend || message.correlation" class="insight-tags">
        <el-tag v-if="message.trend" type="success" effect="plain">
          趋势：{{ message.trend.trend_direction }}（均环比 {{ message.trend.avg_growth_rate }}%）
        </el-tag>
        <el-tag v-if="message.correlation" type="warning" effect="plain">
          相关性：{{ message.correlation.interpretation }}
        </el-tag>
      </div>

      <ChartRenderer v-if="message.chart" :chart="message.chart" />

      <DataTable v-if="message.data && message.data.length" :data="message.data" :columns="message.columns" />

      <div v-if="message.report" class="report-box markdown-body" v-html="renderedReport" />

      <el-collapse v-if="message.sql" class="sql-collapse">
        <el-collapse-item title="查看生成的只读 SQL">
          <pre class="sql-code"><code>{{ message.sql }}</code></pre>
        </el-collapse-item>
      </el-collapse>

      <div class="meta-bar" v-if="message.role === 'assistant' && !message.progress">
        <span v-if="message.mode">模式：{{ message.mode === 'llm' ? 'LLM Text-to-SQL' : '离线规则模板' }}</span>
        <span v-if="message.latency_ms">耗时：{{ message.latency_ms }} ms</span>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import MarkdownIt from 'markdown-it'
import { Loading } from '@element-plus/icons-vue'
import ChartRenderer from './ChartRenderer.vue'
import DataTable from './DataTable.vue'

const props = defineProps({
  message: {
    type: Object,
    required: true
  }
})

const md = new MarkdownIt({ html: false, linkify: true, breaks: true })

const renderedReport = computed(() => (props.message.report ? md.render(props.message.report) : ''))
</script>

<style scoped>
.msg-row {
  display: flex;
  gap: 12px;
  margin-bottom: 18px;
  align-items: flex-start;
}
.msg-row.user {
  flex-direction: row-reverse;
}
.msg-card {
  max-width: 82%;
  background: #f5f7fa;
  border-radius: 10px;
  padding: 14px 16px;
  color: #303133;
}
.msg-row.user .msg-card {
  background: #409eff;
  color: #fff;
}
.msg-card.is-error {
  background: #fef0f0;
  color: #f56c6c;
}
.progress-line {
  display: flex;
  align-items: center;
  gap: 8px;
  color: #409eff;
  font-size: 13px;
  margin-bottom: 8px;
}
.summary-text {
  font-size: 14px;
  line-height: 1.6;
  white-space: pre-wrap;
}
.insight-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-top: 10px;
}
.report-box {
  margin-top: 12px;
  padding: 14px 16px;
  background: #fff;
  border: 1px solid #ebeef5;
  border-radius: 8px;
  font-size: 14px;
  line-height: 1.7;
}
.report-box :deep(h3) {
  margin: 12px 0 6px;
  font-size: 15px;
  color: #303133;
}
.report-box :deep(h3:first-child) {
  margin-top: 0;
}
.report-box :deep(ul) {
  margin: 4px 0 8px;
  padding-left: 20px;
}
.sql-collapse {
  margin-top: 10px;
  background: #fff;
  border-radius: 6px;
  padding: 0 10px;
}
.sql-code {
  margin: 0;
  padding: 10px;
  background: #1e2430;
  color: #d8dee9;
  border-radius: 6px;
  font-size: 12px;
  overflow-x: auto;
}
.meta-bar {
  display: flex;
  gap: 14px;
  margin-top: 8px;
  font-size: 12px;
  color: #909399;
}
</style>
