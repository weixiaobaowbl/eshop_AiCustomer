<template>
  <div class="knowledge-container">
    <!-- 知识库列表页面 -->
    <div v-if="currentView === 'list'" class="knowledge-list">
      <div class="page-header">
        <h2>📚 知识库管理</h2>
      </div>

      <!-- 搜索栏 -->
      <div class="search-bar">
        <el-input
          v-model="searchQuery"
          placeholder="搜索知识库..."
          prefix-icon="Search"
          clearable
          @input="filterKnowledgeBases"
        />
      </div>

      <!-- 知识库卡片列表 -->
      <div class="knowledge-cards">
        <div
          v-for="kb in filteredKnowledgeBases"
          :key="kb.id"
          class="knowledge-card"
        >
          <div class="card-header">
            <div class="card-icon">
              <span v-if="kb.type === 'product'">📱</span>
              <span v-else-if="kb.type === 'aftersales'">🔧</span>
              <span v-else-if="kb.type === 'technical'">💻</span>
              <span v-else>📚</span>
            </div>
            <div class="card-title">
              <h3>{{ kb.name }}</h3>
              <span class="doc-count">文档: {{ kb.document_count }} 个</span>
            </div>
          </div>

          <div class="card-body">
            <p class="description">{{ kb.description }}</p>
            <div class="meta-info">
              <span>创建时间: {{ kb.created_at }}</span>
              <span>最后更新: {{ kb.updated_at }}</span>
            </div>
          </div>

          <div class="card-footer">
            <el-button type="primary" size="small" @click="viewDocuments(kb.id)">
              查看文档
            </el-button>
            <el-button type="success" size="small" @click="openSearchTest(kb.id)">
              检索测试
            </el-button>
          </div>
        </div>
      </div>

      <!-- 统计信息 -->
      <div class="stats-section">
        <el-card>
          <h3>统计信息</h3>
          <div class="stats-grid">
            <div class="stat-item">
              <div class="stat-value">{{ stats.knowledge_base_count }}</div>
              <div class="stat-label">知识库总数</div>
            </div>
            <div class="stat-item">
              <div class="stat-value">{{ stats.total_documents }}</div>
              <div class="stat-label">文档总数</div>
            </div>
            <div class="stat-item">
              <div class="stat-value">{{ stats.total_chunks_file }}</div>
              <div class="stat-label">总块数</div>
            </div>
            <div class="stat-item">
              <div class="stat-value">{{ stats.total_chunks_db }}</div>
              <div class="stat-label">向量块数</div>
            </div>
          </div>
        </el-card>
      </div>
    </div>

    <!-- 文档列表页面 -->
    <div v-if="currentView === 'documents'" class="documents-list">
      <div class="page-header">
        <el-button @click="backToList" icon="ArrowLeft">返回</el-button>
        <h2>{{ currentKnowledgeBase?.name }} > 文档列表</h2>
      </div>

      <!-- 文档表格 -->
      <el-card>
        <el-table :data="documents" stripe style="width: 100%">
          <el-table-column prop="name" label="文档名称" min-width="300" />
          <el-table-column prop="file_size" label="大小" width="120">
            <template #default="scope">
              {{ formatFileSize(scope.row.file_size) }}
            </template>
          </el-table-column>
          <el-table-column prop="chunk_count" label="块数" width="100" />
          <el-table-column prop="status" label="状态" width="120">
            <template #default="scope">
              <el-tag :type="scope.row.status === 'completed' ? 'success' : 'warning'">
                {{ scope.row.status === 'completed' ? '已完成' : '处理中' }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column label="操作" width="150" fixed="right">
            <template #default="scope">
              <el-button
                type="primary"
                size="small"
                @click="viewDocumentContent(scope.row)"
              >
                查看内容
              </el-button>
            </template>
          </el-table-column>
        </el-table>
      </el-card>

      <!-- 统计信息 -->
      <div class="stats-section">
        <el-card>
          <h3>统计信息</h3>
          <div class="stats-grid">
            <div class="stat-item">
              <div class="stat-value">{{ documents.length }}</div>
              <div class="stat-label">文档总数</div>
            </div>
            <div class="stat-item">
              <div class="stat-value">{{ totalChunks }}</div>
              <div class="stat-label">总块数</div>
            </div>
            <div class="stat-item">
              <div class="stat-value">{{ formatFileSize(totalSize) }}</div>
              <div class="stat-label">存储空间</div>
            </div>
          </div>
        </el-card>
      </div>
    </div>

    <!-- 文档详情页面 -->
    <div v-if="currentView === 'content'" class="document-content">
      <div class="page-header">
        <el-button @click="backToDocuments" icon="ArrowLeft">返回</el-button>
        <h2>{{ currentDocument?.name }}</h2>
      </div>

      <el-card>
        <div class="document-meta">
          <el-descriptions :column="2" border>
            <el-descriptions-item label="文档名称">{{ currentDocument?.name }}</el-descriptions-item>
            <el-descriptions-item label="所属知识库">{{ currentKnowledgeBase?.name }}</el-descriptions-item>
            <el-descriptions-item label="块数">{{ currentDocument?.chunks?.length || 0 }}</el-descriptions-item>
            <el-descriptions-item label="文件大小">{{ formatFileSize(currentDocument?.content?.length * 2 || 0) }}</el-descriptions-item>
          </el-descriptions>
        </div>

        <el-divider />

        <div class="document-text">
          <h3>文档内容</h3>
          <div class="content-preview">
            <pre>{{ currentDocument?.content }}</pre>
          </div>
        </div>

        <el-divider />

        <div class="document-chunks">
          <h3>文档块列表 (共 {{ currentDocument?.chunks?.length || 0 }} 块)</h3>
          <el-collapse v-if="currentDocument?.chunks?.length > 0">
            <el-collapse-item
              v-for="(chunk, index) in currentDocument.chunks"
              :key="index"
              :title="`块 ${index + 1}`"
              :name="index"
            >
              <div class="chunk-content">
                <pre>{{ chunk }}</pre>
              </div>
            </el-collapse-item>
          </el-collapse>
        </div>
      </el-card>
    </div>

    <!-- 检索测试对话框 -->
    <el-dialog
      v-model="searchTestVisible"
      title="检索测试"
      width="80%"
      top="5vh"
    >
      <div class="search-test">
        <div class="search-form">
          <el-form :model="searchForm" label-width="120px">
            <el-form-item label="测试问题">
              <el-input
                v-model="searchForm.query"
                type="textarea"
                :rows="3"
                placeholder="输入测试问题..."
              />
            </el-form-item>
            <el-form-item label="Top-K">
              <el-input-number
                v-model="searchForm.topK"
                :min="1"
                :max="20"
              />
            </el-form-item>
            <el-form-item label="相似度阈值">
              <el-slider
                v-model="searchForm.threshold"
                :min="0"
                :max="1"
                :step="0.1"
                show-input
              />
            </el-form-item>
            <el-form-item>
              <el-button type="primary" @click="performSearch" :loading="searching">
                开始检索
              </el-button>
            </el-form-item>
          </el-form>
        </div>

        <el-divider v-if="searchResults.length > 0" />

        <div class="search-results" v-if="searchResults.length > 0">
          <h3>检索结果 (耗时 {{ searchTime }}秒)</h3>
          <div
            v-for="(result, index) in searchResults"
            :key="index"
            class="result-item"
          >
            <el-card>
              <div class="result-header">
                <span class="result-index">#{{ index + 1 }}</span>
                <el-tag :type="result.score > 0.9 ? 'danger' : result.score > 0.8 ? 'warning' : 'info'">
                  相似度: {{ (result.score * 100).toFixed(1) }}%
                </el-tag>
              </div>
              <div class="result-meta">
                <span>文档: {{ result.document_name }}</span>
                <span>知识库: {{ result.knowledge_base_name }}</span>
              </div>
              <div class="result-content">
                <pre>{{ result.content }}</pre>
              </div>
            </el-card>
          </div>
        </div>

        <div v-else-if="searchPerformed" class="no-results">
          <el-empty description="未找到相关结果" />
        </div>
      </div>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, computed, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import {
  getKnowledgeBases,
  getDocuments,
  getDocumentContent,
  searchKnowledge,
  getKnowledgeStats
} from '@/api/knowledge'

// 视图状态
const currentView = ref('list') // list, documents, content

// 知识库数据
const knowledgeBases = ref([])
const filteredKnowledgeBases = ref([])
const searchQuery = ref('')
const currentKnowledgeBase = ref(null)

// 文档数据
const documents = ref([])
const currentDocument = ref(null)

// 统计数据
const stats = ref({
  knowledge_base_count: 0,
  total_documents: 0,
  total_chunks_file: 0,
  total_chunks_db: 0
})

// 检索测试
const searchTestVisible = ref(false)
const searching = ref(false)
const searchPerformed = ref(false)
const searchForm = reactive({
  query: '',
  topK: 4,
  threshold: 0.7
})
const searchResults = ref([])
const searchTime = ref(0)

// 计算属性
const totalChunks = computed(() => {
  return documents.value.reduce((sum, doc) => sum + doc.chunk_count, 0)
})

const totalSize = computed(() => {
  return documents.value.reduce((sum, doc) => sum + doc.file_size, 0)
})

// 方法
const loadKnowledgeBases = async () => {
  try {
    const res = await getKnowledgeBases()
    knowledgeBases.value = res.data || res
    filteredKnowledgeBases.value = knowledgeBases.value
  } catch (error) {
    ElMessage.error('加载知识库列表失败')
    console.error(error)
  }
}

const loadStats = async () => {
  try {
    const res = await getKnowledgeStats()
    stats.value = res.data || res
  } catch (error) {
    console.error('加载统计信息失败', error)
  }
}

const filterKnowledgeBases = () => {
  if (!searchQuery.value) {
    filteredKnowledgeBases.value = knowledgeBases.value
    return
  }
  filteredKnowledgeBases.value = knowledgeBases.value.filter(kb =>
    kb.name.toLowerCase().includes(searchQuery.value.toLowerCase()) ||
    kb.description.toLowerCase().includes(searchQuery.value.toLowerCase())
  )
}

const viewDocuments = async (knowledgeBaseId) => {
  try {
    const res = await getDocuments(knowledgeBaseId)
    documents.value = res.data || res
    currentKnowledgeBase.value = knowledgeBases.value.find(kb => kb.id === knowledgeBaseId)
    currentView.value = 'documents'
  } catch (error) {
    ElMessage.error('加载文档列表失败')
    console.error(error)
  }
}

const viewDocumentContent = async (document) => {
  try {
    const res = await getDocumentContent(document.knowledge_base_id, document.name)
    currentDocument.value = res.data || res
    currentView.value = 'content'
  } catch (error) {
    ElMessage.error('加载文档内容失败')
    console.error(error)
  }
}

const backToList = () => {
  currentView.value = 'list'
  currentKnowledgeBase.value = null
  documents.value = []
}

const backToDocuments = () => {
  currentView.value = 'documents'
  currentDocument.value = null
}

const openSearchTest = (knowledgeBaseId) => {
  currentKnowledgeBase.value = knowledgeBases.value.find(kb => kb.id === knowledgeBaseId)
  searchTestVisible.value = true
  searchResults.value = []
  searchPerformed.value = false
  searchForm.query = ''
}

const performSearch = async () => {
  if (!searchForm.query.trim()) {
    ElMessage.warning('请输入测试问题')
    return
  }

  searching.value = true
  searchPerformed.value = true
  const startTime = Date.now()

  try {
    const res = await searchKnowledge(
      searchForm.query,
      currentKnowledgeBase.value?.id,
      searchForm.topK,
      searchForm.threshold
    )
    searchResults.value = res.data || res
    searchTime.value = ((Date.now() - startTime) / 1000).toFixed(2)
  } catch (error) {
    ElMessage.error('检索失败')
    console.error(error)
  } finally {
    searching.value = false
  }
}

const formatFileSize = (bytes) => {
  if (bytes === 0) return '0 B'
  const k = 1024
  const sizes = ['B', 'KB', 'MB', 'GB']
  const i = Math.floor(Math.log(bytes) / Math.log(k))
  return Math.round(bytes / Math.pow(k, i) * 100) / 100 + ' ' + sizes[i]
}

// 生命周期
onMounted(() => {
  loadKnowledgeBases()
  loadStats()
})
</script>

<style scoped>
.knowledge-container {
  padding: 20px;
  max-width: 1400px;
  margin: 0 auto;
}

.page-header {
  display: flex;
  align-items: center;
  gap: 20px;
  margin-bottom: 30px;
}

.page-header h2 {
  margin: 0;
  font-size: 24px;
  color: #303133;
}

.search-bar {
  margin-bottom: 30px;
  max-width: 500px;
}

.knowledge-cards {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
  gap: 20px;
  margin-bottom: 30px;
}

.knowledge-card {
  border: 1px solid #e4e7ed;
  border-radius: 8px;
  padding: 20px;
  background: white;
  transition: all 0.3s;
}

.knowledge-card:hover {
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
  transform: translateY(-2px);
}

.card-header {
  display: flex;
  align-items: center;
  gap: 15px;
  margin-bottom: 15px;
}

.card-icon {
  font-size: 40px;
}

.card-title {
  flex: 1;
}

.card-title h3 {
  margin: 0 0 5px 0;
  font-size: 18px;
  color: #303133;
}

.doc-count {
  font-size: 14px;
  color: #909399;
}

.card-body {
  margin-bottom: 15px;
}

.description {
  color: #606266;
  font-size: 14px;
  line-height: 1.6;
  margin-bottom: 10px;
}

.meta-info {
  display: flex;
  flex-direction: column;
  gap: 5px;
  font-size: 12px;
  color: #909399;
}

.card-footer {
  display: flex;
  gap: 10px;
}

.stats-section {
  margin-top: 30px;
}

.stats-section h3 {
  margin-bottom: 20px;
  font-size: 18px;
  color: #303133;
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 20px;
}

.stat-item {
  text-align: center;
  padding: 20px;
  background: #f5f7fa;
  border-radius: 8px;
}

.stat-value {
  font-size: 32px;
  font-weight: bold;
  color: #409eff;
  margin-bottom: 10px;
}

.stat-label {
  font-size: 14px;
  color: #909399;
}

.documents-list .el-table {
  margin-top: 20px;
}

.document-meta {
  margin-bottom: 20px;
}

.document-text h3 {
  margin-bottom: 15px;
  font-size: 18px;
  color: #303133;
}

.content-preview {
  max-height: 400px;
  overflow-y: auto;
  background: #f5f7fa;
  padding: 20px;
  border-radius: 8px;
}

.content-preview pre {
  margin: 0;
  white-space: pre-wrap;
  word-wrap: break-word;
  font-family: 'Courier New', monospace;
  font-size: 14px;
  line-height: 1.6;
}

.document-chunks h3 {
  margin-bottom: 15px;
  font-size: 18px;
  color: #303133;
}

.chunk-content {
  background: #f5f7fa;
  padding: 15px;
  border-radius: 8px;
}

.chunk-content pre {
  margin: 0;
  white-space: pre-wrap;
  word-wrap: break-word;
  font-family: 'Courier New', monospace;
  font-size: 13px;
  line-height: 1.5;
}

.search-test .search-form {
  margin-bottom: 20px;
}

.search-results h3 {
  margin-bottom: 15px;
  font-size: 18px;
  color: #303133;
}

.result-item {
  margin-bottom: 15px;
}

.result-header {
  display: flex;
  align-items: center;
  gap: 15px;
  margin-bottom: 10px;
}

.result-index {
  font-size: 20px;
  font-weight: bold;
  color: #409eff;
}

.result-meta {
  display: flex;
  gap: 20px;
  margin-bottom: 10px;
  font-size: 14px;
  color: #909399;
}

.result-content {
  background: #f5f7fa;
  padding: 15px;
  border-radius: 8px;
  max-height: 300px;
  overflow-y: auto;
}

.result-content pre {
  margin: 0;
  white-space: pre-wrap;
  word-wrap: break-word;
  font-family: 'Courier New', monospace;
  font-size: 13px;
  line-height: 1.5;
}

.no-results {
  margin-top: 30px;
}
</style>
