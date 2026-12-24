<template>
  <el-dialog
    :model-value="visible"
    :title="`检索与 RAG 问答测试${knowledgeBase ? ' - ' + knowledgeBase.name : ''}`"
    width="78%"
    top="5vh"
    @update:model-value="$emit('update:visible', $event)"
  >
    <el-tabs v-model="activeTab">
      <el-tab-pane label="向量检索测试" name="search">
        <el-form :model="searchForm" label-width="110px">
          <el-form-item label="测试问题">
            <el-input
              v-model="searchForm.query"
              type="textarea"
              :rows="2"
              placeholder="例如：iPhone 15 Pro 电池容量是多少？ / 如何退货？ / 设备报错 code 123"
            />
          </el-form-item>
          <el-row :gutter="16">
            <el-col :span="8">
              <el-form-item label="Top-K">
                <el-input-number v-model="searchForm.topK" :min="1" :max="20" />
              </el-form-item>
            </el-col>
            <el-col :span="8">
              <el-form-item label="检索策略">
                <el-select v-model="searchForm.searchType">
                  <el-option label="相似度检索 (Similarity)" value="similarity" />
                  <el-option label="多样性检索 (MMR)" value="mmr" />
                </el-select>
              </el-form-item>
            </el-col>
            <el-col :span="8">
              <el-form-item label="相似度阈值">
                <el-slider v-model="searchForm.threshold" :min="0" :max="1" :step="0.05" />
              </el-form-item>
            </el-col>
          </el-row>
          <el-form-item>
            <el-button type="primary" :loading="searching" @click="performSearch">
              开始检索
            </el-button>
          </el-form-item>
        </el-form>

        <div v-if="searchResults.length > 0" class="results-list">
          <h4>检索结果（共 {{ searchResults.length }} 条，耗时 {{ searchTime }}s）</h4>
          <el-card v-for="(item, idx) in searchResults" :key="item.chunk_id" class="result-card">
            <div class="result-top">
              <span class="result-rank">#{{ idx + 1 }}</span>
              <el-tag :type="item.score >= 0.7 ? 'success' : item.score >= 0.45 ? 'warning' : 'info'">
                相似度: {{ (item.score * 100).toFixed(1) }}%
              </el-tag>
              <span class="meta-text">{{ item.knowledge_base_name }} / {{ item.document_name }}</span>
            </div>
            <pre class="snippet-pre">{{ item.content }}</pre>
          </el-card>
        </div>
        <el-empty v-else-if="searchDone" description="未检索到满足阈值的结果，可尝试调低相似度阈值" />
      </el-tab-pane>

      <el-tab-pane label="RAG 问答生成" name="ask">
        <el-form :model="askForm" label-width="110px">
          <el-form-item label="提问内容">
            <el-input
              v-model="askForm.query"
              type="textarea"
              :rows="2"
              placeholder="输入问题，系统将先检索知识库再生成带引用来源的回答"
            />
          </el-form-item>
          <el-form-item>
            <el-button type="success" :loading="asking" @click="performAsk">
              生成回答
            </el-button>
          </el-form-item>
        </el-form>

        <div v-if="askResult" class="ask-result">
          <el-card>
            <template #header>
              <div class="result-top">
                <span>AI 回答</span>
                <el-tag size="small" :type="askResult.mode === 'llm' ? 'success' : 'info'">
                  {{ askResult.mode === 'llm' ? 'DeepSeek LLM 生成' : '本地知识库摘要模式' }}
                </el-tag>
              </div>
            </template>
            <div class="answer-text">{{ askResult.answer }}</div>
            <el-divider v-if="askResult.sources?.length" />
            <div v-if="askResult.sources?.length">
              <div class="source-title">引用来源：</div>
              <el-tag
                v-for="src in askResult.sources"
                :key="src.chunk_id"
                class="source-tag"
                effect="plain"
              >
                {{ src.knowledge_base_name }} / {{ src.document_name }} ({{ (src.score * 100).toFixed(0) }}%)
              </el-tag>
            </div>
          </el-card>
        </div>
      </el-tab-pane>
    </el-tabs>
  </el-dialog>
</template>

<script setup>
import { reactive, ref, watch } from 'vue'
import { ElMessage } from 'element-plus'
import { askKnowledge, searchKnowledge } from '@/api/knowledge'

const props = defineProps({
  visible: Boolean,
  knowledgeBase: { type: Object, default: null }
})
defineEmits(['update:visible'])

const activeTab = ref('search')
const searching = ref(false)
const searchDone = ref(false)
const searchTime = ref('0.00')
const searchResults = ref([])
const searchForm = reactive({
  query: '',
  topK: 4,
  threshold: 0.35,
  searchType: 'similarity'
})

const asking = ref(false)
const askResult = ref(null)
const askForm = reactive({ query: '' })

watch(
  () => props.visible,
  val => {
    if (val) {
      searchResults.value = []
      searchDone.value = false
      askResult.value = null
    }
  }
)

const performSearch = async () => {
  if (!searchForm.query.trim()) {
    ElMessage.warning('请输入测试问题')
    return
  }
  searching.value = true
  searchDone.value = true
  const start = Date.now()
  try {
    searchResults.value = await searchKnowledge(
      searchForm.query.trim(),
      props.knowledgeBase?.id || null,
      searchForm.topK,
      searchForm.threshold,
      searchForm.searchType
    )
    searchTime.value = ((Date.now() - start) / 1000).toFixed(2)
  } finally {
    searching.value = false
  }
}

const performAsk = async () => {
  if (!askForm.query.trim()) {
    ElMessage.warning('请输入提问内容')
    return
  }
  asking.value = true
  try {
    askResult.value = await askKnowledge({
      query: askForm.query.trim(),
      knowledge_base_id: props.knowledgeBase?.id || null,
      top_k: 4,
      threshold: 0.3
    })
  } finally {
    asking.value = false
  }
}
</script>

<style scoped>
.result-card {
  margin-bottom: 12px;
}
.result-top {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 8px;
}
.result-rank {
  font-weight: 700;
  color: #409eff;
}
.meta-text {
  font-size: 13px;
  color: #909399;
}
.snippet-pre {
  margin: 0;
  white-space: pre-wrap;
  word-break: break-word;
  background: #f5f7fa;
  padding: 12px;
  border-radius: 6px;
  font-size: 13px;
  line-height: 1.5;
  max-height: 220px;
  overflow-y: auto;
}
.answer-text {
  white-space: pre-wrap;
  line-height: 1.7;
  color: #303133;
}
.source-title {
  font-size: 13px;
  color: #606266;
  margin-bottom: 8px;
}
.source-tag {
  margin-right: 8px;
  margin-bottom: 6px;
}
</style>
