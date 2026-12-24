<template>
  <div class="knowledge-container">
    <!-- 知识库列表视图 -->
    <div v-if="currentView === 'list'">
      <div class="page-header">
        <div class="header-left">
          <el-button @click="$router.push('/')" icon="ArrowLeft">返回首页</el-button>
          <h2>📚 知识库管理</h2>
        </div>
        <div class="header-actions">
          <el-button type="success" @click="openTestDialog(null)">全局检索 / 问答</el-button>
          <el-button type="primary" @click="openKbDialog()">新建知识库</el-button>
        </div>
      </div>

      <div class="search-bar">
        <el-input
          v-model="searchQuery"
          placeholder="搜索知识库名称或描述..."
          prefix-icon="Search"
          clearable
        />
      </div>

      <div class="knowledge-cards">
        <div v-for="kb in filteredKnowledgeBases" :key="kb.id" class="knowledge-card">
          <div class="card-header">
            <div class="card-icon">{{ kbIcon(kb.type) }}</div>
            <div class="card-title">
              <h3>{{ kb.name }}</h3>
              <span class="doc-count">文档: {{ kb.document_count }} 个 · 分块: {{ kb.total_chunks }}</span>
            </div>
          </div>

          <div class="card-body">
            <p class="description">{{ kb.description || '暂无描述' }}</p>
            <div class="meta-info">
              <span>ID: {{ kb.id }} · 占用: {{ formatFileSize(kb.storage_bytes || 0) }}</span>
              <span>更新于: {{ kb.updated_at }}</span>
            </div>
          </div>

          <div class="card-footer">
            <el-button type="primary" size="small" @click="viewDocuments(kb)">查看文档</el-button>
            <el-button type="success" size="small" @click="openTestDialog(kb)">检索/问答</el-button>
            <el-button size="small" @click="openKbDialog(kb)">编辑</el-button>
            <el-button type="danger" size="small" plain @click="handleDeleteKb(kb)">删除</el-button>
          </div>
        </div>
      </div>

      <el-card class="stats-section">
        <div class="stats-header">
          <h3>统计信息</h3>
          <el-tag size="small" type="info">
            存储: {{ stats.vector_store || 'chromadb' }} · 向量: {{ stats.embedding_mode }} · LLM: {{ stats.llm_configured ? 'DeepSeek 已配置' : '本地降级模式' }}
          </el-tag>
        </div>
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
            <div class="stat-value">{{ stats.total_chunks_db }}</div>
            <div class="stat-label">向量块数</div>
          </div>
          <div class="stat-item">
            <div class="stat-value">{{ formatFileSize(stats.storage_bytes || 0) }}</div>
            <div class="stat-label">存储占用</div>
          </div>
        </div>
      </el-card>
    </div>

    <!-- 文档列表视图 -->
    <div v-if="currentView === 'documents'">
      <div class="page-header">
        <div class="header-left">
          <el-button @click="backToList" icon="ArrowLeft">返回知识库</el-button>
          <h2>{{ currentKnowledgeBase?.name }} &gt; 文档列表</h2>
        </div>
        <div class="header-actions">
          <el-button type="success" @click="openTestDialog(currentKnowledgeBase)">检索/问答测试</el-button>
          <el-button type="primary" @click="openUploadDialog">上传文档</el-button>
        </div>
      </div>

      <el-card>
        <el-table :data="documents" stripe style="width: 100%" v-loading="loadingDocs">
          <el-table-column prop="name" label="文档名称" min-width="260" />
          <el-table-column prop="file_size" label="大小" width="110">
            <template #default="{ row }">{{ formatFileSize(row.file_size) }}</template>
          </el-table-column>
          <el-table-column prop="chunk_count" label="分块数" width="90" />
          <el-table-column prop="updated_at" label="更新时间" width="175" />
          <el-table-column prop="status" label="状态" width="100">
            <template #default="{ row }">
              <el-tag :type="row.status === 'completed' ? 'success' : 'warning'">
                {{ row.status === 'completed' ? '已完成' : '处理中' }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column label="操作" width="230" fixed="right">
            <template #default="{ row }">
              <el-button type="primary" size="small" link @click="viewDocumentContent(row)">查看</el-button>
              <el-button type="warning" size="small" link @click="openMoveDialog(row)">移动</el-button>
              <el-button type="danger" size="small" link @click="handleDeleteDocument(row)">删除</el-button>
            </template>
          </el-table-column>
        </el-table>
      </el-card>
    </div>

    <!-- 文档内容视图 -->
    <div v-if="currentView === 'content'">
      <div class="page-header">
        <div class="header-left">
          <el-button @click="currentView = 'documents'" icon="ArrowLeft">返回文档列表</el-button>
          <h2>{{ currentDocument?.name }}</h2>
        </div>
      </div>

      <el-card>
        <el-descriptions :column="3" border>
          <el-descriptions-item label="文档名称">{{ currentDocument?.name }}</el-descriptions-item>
          <el-descriptions-item label="所属知识库">{{ currentKnowledgeBase?.name }}</el-descriptions-item>
          <el-descriptions-item label="分块数量">{{ currentDocument?.chunks?.length || 0 }}</el-descriptions-item>
        </el-descriptions>

        <el-divider />
        <h3>文档内容</h3>
        <div class="content-preview"><pre>{{ currentDocument?.content }}</pre></div>

        <el-divider />
        <h3>文档分块（共 {{ currentDocument?.chunks?.length || 0 }} 块）</h3>
        <el-collapse>
          <el-collapse-item
            v-for="(chunk, idx) in currentDocument?.chunks || []"
            :key="idx"
            :title="`块 ${idx + 1}（${chunk.length} 字）`"
            :name="idx"
          >
            <pre class="chunk-pre">{{ chunk }}</pre>
          </el-collapse-item>
        </el-collapse>
      </el-card>
    </div>

    <!-- 新建/编辑知识库弹窗 -->
    <el-dialog v-model="kbDialogVisible" :title="kbEditing ? '编辑知识库' : '新建知识库'" width="500px">
      <el-form :model="kbForm" label-width="90px">
        <el-form-item label="知识库 ID" required>
          <el-input v-model="kbForm.id" :disabled="kbEditing" placeholder="如 faq_promo（字母/数字/下划线）" />
        </el-form-item>
        <el-form-item label="名称" required>
          <el-input v-model="kbForm.name" placeholder="请输入知识库名称" />
        </el-form-item>
        <el-form-item label="分类类型">
          <el-select v-model="kbForm.type" style="width: 100%">
            <el-option label="产品知识库" value="product" />
            <el-option label="售后知识库" value="aftersales" />
            <el-option label="技术知识库" value="technical" />
            <el-option label="自定义" value="custom" />
          </el-select>
        </el-form-item>
        <el-form-item label="描述">
          <el-input v-model="kbForm.description" type="textarea" :rows="3" placeholder="请输入用途说明" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="kbDialogVisible = false">取消</el-button>
        <el-button type="primary" :loading="savingKb" @click="submitKbForm">保存</el-button>
      </template>
    </el-dialog>

    <!-- 批量上传文档弹窗 -->
    <el-dialog v-model="uploadDialogVisible" title="上传文档（支持批量）" width="540px">
      <el-upload
        drag
        multiple
        :auto-upload="false"
        accept=".pdf,.txt,.md,.docx"
        :file-list="uploadFileList"
        :on-change="handleFileChange"
        :on-remove="handleFileRemove"
      >
        <div class="upload-hint">将文件拖到此处，或 <em>点击选择文件</em></div>
        <template #tip>
          <div class="el-upload__tip">支持 PDF / TXT / Markdown(.md) / Word(.docx)，单文件最大 50MB</div>
        </template>
      </el-upload>
      <template #footer>
        <el-button @click="uploadDialogVisible = false">取消</el-button>
        <el-button type="primary" :loading="uploading" @click="submitUpload">开始上传并向量化</el-button>
      </template>
    </el-dialog>

    <!-- 移动文档弹窗 -->
    <el-dialog v-model="moveDialogVisible" title="移动文档到其他知识库" width="460px">
      <el-form label-width="100px">
        <el-form-item label="文档名称">{{ movingDoc?.name }}</el-form-item>
        <el-form-item label="目标知识库">
          <el-select v-model="targetKbId" placeholder="请选择目标知识库" style="width: 100%">
            <el-option
              v-for="kb in moveTargetOptions"
              :key="kb.id"
              :label="kb.name"
              :value="kb.id"
            />
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="moveDialogVisible = false">取消</el-button>
        <el-button type="primary" :loading="moving" @click="submitMove">确认移动</el-button>
      </template>
    </el-dialog>

    <KnowledgeTestDialog v-model:visible="testDialogVisible" :knowledge-base="testingKb" />
  </div>
</template>

<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import KnowledgeTestDialog from '@/components/KnowledgeTestDialog.vue'
import {
  createKnowledgeBase,
  deleteDocument,
  deleteKnowledgeBase,
  getDocumentContent,
  getDocuments,
  getKnowledgeBases,
  getKnowledgeStats,
  moveDocument,
  updateKnowledgeBase,
  uploadDocuments
} from '@/api/knowledge'

const MAX_SIZE_BYTES = 50 * 1024 * 1024

const currentView = ref('list')
const knowledgeBases = ref([])
const searchQuery = ref('')
const currentKnowledgeBase = ref(null)
const documents = ref([])
const loadingDocs = ref(false)
const currentDocument = ref(null)
const stats = ref({
  knowledge_base_count: 0,
  total_documents: 0,
  total_chunks_db: 0,
  storage_bytes: 0,
  embedding_mode: 'local',
  llm_configured: false
})

const kbDialogVisible = ref(false)
const kbEditing = ref(false)
const savingKb = ref(false)
const kbForm = reactive({ id: '', name: '', description: '', type: 'custom' })

const uploadDialogVisible = ref(false)
const uploadFileList = ref([])
const uploading = ref(false)

const moveDialogVisible = ref(false)
const movingDoc = ref(null)
const targetKbId = ref('')
const moving = ref(false)

const testDialogVisible = ref(false)
const testingKb = ref(null)

const filteredKnowledgeBases = computed(() => {
  const q = searchQuery.value.trim().toLowerCase()
  if (!q) return knowledgeBases.value
  return knowledgeBases.value.filter(
    kb => kb.name.toLowerCase().includes(q) || (kb.description || '').toLowerCase().includes(q)
  )
})

const moveTargetOptions = computed(() =>
  knowledgeBases.value.filter(kb => kb.id !== currentKnowledgeBase.value?.id)
)

const kbIcon = type => {
  const map = { product: '📱', aftersales: '🔧', technical: '💻' }
  return map[type] || '📚'
}

const formatFileSize = bytes => {
  if (!bytes) return '0 B'
  const units = ['B', 'KB', 'MB', 'GB']
  const i = Math.floor(Math.log(bytes) / Math.log(1024))
  return `${(bytes / Math.pow(1024, i)).toFixed(i === 0 ? 0 : 1)} ${units[i]}`
}

const loadOverview = async () => {
  const [kbList, statsData] = await Promise.all([getKnowledgeBases(), getKnowledgeStats()])
  knowledgeBases.value = kbList
  stats.value = statsData
}

const viewDocuments = async kb => {
  currentKnowledgeBase.value = kb
  currentView.value = 'documents'
  loadingDocs.value = true
  try {
    documents.value = await getDocuments(kb.id)
  } finally {
    loadingDocs.value = false
  }
}

const viewDocumentContent = async doc => {
  currentDocument.value = await getDocumentContent(doc.knowledge_base_id, doc.name)
  currentView.value = 'content'
}

const backToList = async () => {
  currentView.value = 'list'
  currentKnowledgeBase.value = null
  await loadOverview()
}

const openKbDialog = (kb = null) => {
  kbEditing.value = Boolean(kb)
  kbForm.id = kb?.id || ''
  kbForm.name = kb?.name || ''
  kbForm.description = kb?.description || ''
  kbForm.type = kb?.type || 'custom'
  kbDialogVisible.value = true
}

const submitKbForm = async () => {
  if (!kbForm.id.trim() || !kbForm.name.trim()) {
    ElMessage.warning('请填写知识库 ID 和名称')
    return
  }
  savingKb.value = true
  try {
    if (kbEditing.value) {
      await updateKnowledgeBase(kbForm.id, {
        name: kbForm.name,
        description: kbForm.description,
        type: kbForm.type
      })
      ElMessage.success('知识库已更新')
    } else {
      await createKnowledgeBase({ ...kbForm })
      ElMessage.success('知识库创建成功')
    }
    kbDialogVisible.value = false
    await loadOverview()
  } finally {
    savingKb.value = false
  }
}

const handleDeleteKb = async kb => {
  await ElMessageBox.confirm(`确认删除知识库「${kb.name}」及其所有文档和向量吗？`, '删除确认', {
    type: 'warning'
  })
  await deleteKnowledgeBase(kb.id)
  ElMessage.success('知识库已删除')
  await loadOverview()
}

const openUploadDialog = () => {
  uploadFileList.value = []
  uploadDialogVisible.value = true
}

const handleFileChange = (file, fileList) => {
  if (file.size > MAX_SIZE_BYTES) {
    ElMessage.warning(`文件 ${file.name} 超过 50MB 限制`)
    uploadFileList.value = fileList.filter(item => item.uid !== file.uid)
    return
  }
  uploadFileList.value = fileList
}

const handleFileRemove = (_file, fileList) => {
  uploadFileList.value = fileList
}

const submitUpload = async () => {
  if (!uploadFileList.value.length) {
    ElMessage.warning('请先选择要上传的文档')
    return
  }
  uploading.value = true
  try {
    const rawFiles = uploadFileList.value.map(item => item.raw)
    const res = await uploadDocuments(currentKnowledgeBase.value.id, rawFiles)
    const okCount = res.uploaded?.length || 0
    const failCount = res.failed?.length || 0
    ElMessage.success(`上传完成：成功 ${okCount} 个${failCount ? `，失败 ${failCount} 个` : ''}`)
    uploadDialogVisible.value = false
    documents.value = await getDocuments(currentKnowledgeBase.value.id)
  } finally {
    uploading.value = false
  }
}

const handleDeleteDocument = async doc => {
  await ElMessageBox.confirm(`确认删除文档「${doc.name}」及其向量索引吗？`, '删除确认', {
    type: 'warning'
  })
  await deleteDocument(doc.knowledge_base_id, doc.name)
  ElMessage.success('文档已删除')
  documents.value = await getDocuments(currentKnowledgeBase.value.id)
}

const openMoveDialog = doc => {
  movingDoc.value = doc
  targetKbId.value = ''
  moveDialogVisible.value = true
}

const submitMove = async () => {
  if (!targetKbId.value) {
    ElMessage.warning('请选择目标知识库')
    return
  }
  moving.value = true
  try {
    await moveDocument(currentKnowledgeBase.value.id, movingDoc.value.name, targetKbId.value)
    ElMessage.success('文档移动成功')
    moveDialogVisible.value = false
    documents.value = await getDocuments(currentKnowledgeBase.value.id)
  } finally {
    moving.value = false
  }
}

const openTestDialog = kb => {
  testingKb.value = kb
  testDialogVisible.value = true
}

onMounted(loadOverview)
</script>

<style scoped>
.knowledge-container {
  padding: 20px;
  max-width: 1400px;
  margin: 0 auto;
}
.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 24px;
}
.header-left,
.header-actions {
  display: flex;
  align-items: center;
  gap: 12px;
}
.page-header h2 {
  margin: 0;
  font-size: 22px;
  color: #303133;
}
.search-bar {
  margin-bottom: 24px;
  max-width: 460px;
}
.knowledge-cards {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(360px, 1fr));
  gap: 20px;
  margin-bottom: 24px;
}
.knowledge-card {
  border: 1px solid #e4e7ed;
  border-radius: 8px;
  padding: 20px;
  background: #fff;
  transition: box-shadow 0.2s;
}
.knowledge-card:hover {
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
}
.card-header {
  display: flex;
  align-items: center;
  gap: 14px;
  margin-bottom: 12px;
}
.card-icon {
  font-size: 36px;
}
.card-title h3 {
  margin: 0 0 4px 0;
  font-size: 17px;
}
.doc-count {
  font-size: 13px;
  color: #909399;
}
.description {
  color: #606266;
  font-size: 14px;
  line-height: 1.6;
  margin: 0 0 10px 0;
  min-height: 44px;
}
.meta-info {
  display: flex;
  flex-direction: column;
  gap: 4px;
  font-size: 12px;
  color: #909399;
  margin-bottom: 14px;
}
.card-footer {
  display: flex;
  gap: 8px;
  flex-wrap: wrap;
}
.stats-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}
.stats-header h3 {
  margin: 0;
}
.stats-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
  gap: 16px;
}
.stat-item {
  text-align: center;
  padding: 18px;
  background: #f5f7fa;
  border-radius: 8px;
}
.stat-value {
  font-size: 28px;
  font-weight: 700;
  color: #409eff;
  margin-bottom: 6px;
}
.stat-label {
  font-size: 13px;
  color: #909399;
}
.content-preview,
.chunk-pre {
  background: #f5f7fa;
  padding: 16px;
  border-radius: 6px;
  max-height: 360px;
  overflow-y: auto;
  white-space: pre-wrap;
  word-break: break-word;
  font-size: 13px;
  line-height: 1.6;
}
.content-preview pre {
  margin: 0;
  white-space: pre-wrap;
}
.upload-hint {
  padding: 24px 0;
  color: #606266;
}
.upload-hint em {
  color: #409eff;
  font-style: normal;
}
</style>
