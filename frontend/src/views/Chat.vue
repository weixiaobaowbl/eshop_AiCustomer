<template>
  <div class="chat-page">
    <!-- 左侧历史会话栏 -->
    <aside class="chat-sidebar">
      <div class="sidebar-top">
        <el-button type="primary" style="width: 100%" @click="handleNewConversation">
          <el-icon><Plus /></el-icon>
          <span>新建对话</span>
        </el-button>
      </div>

      <div class="session-list" v-loading="loadingSessions">
        <div
          v-for="conv in conversations"
          :key="conv.id"
          :class="['session-item', { active: conv.id === currentConversationId }]"
          @click="selectConversation(conv)"
        >
          <div class="session-title" :title="conv.topic">{{ conv.topic || '新对话' }}</div>
          <div class="session-meta">
            <el-tag size="small" :type="agentTagType(conv.agent_type)">
              {{ agentLabel(conv.agent_type) }}
            </el-tag>
            <span class="session-count">{{ conv.message_count }} 条</span>
            <el-button
              type="danger"
              link
              size="small"
              @click.stop="handleDeleteConversation(conv)"
            >
              删除
            </el-button>
          </div>
        </div>
        <el-empty v-if="!loadingSessions && !conversations.length" description="暂无历史会话" :image-size="60" />
      </div>
    </aside>

    <!-- 右侧主聊天区 -->
    <main class="chat-main">
      <header class="chat-header">
        <div class="header-info">
          <h3>{{ currentConversation?.topic || '智能客服工作台' }}</h3>
          <el-tag v-if="activeAgentType" :type="agentTagType(activeAgentType)" size="small">
            当前：{{ agentLabel(activeAgentType) }}
          </el-tag>
          <el-tag v-if="messageQueue.length" type="warning" size="small" effect="plain">
            队列中 {{ messageQueue.length }} 条
          </el-tag>
        </div>

        <div class="header-controls">
          <span class="control-label">Agent 选择：</span>
          <el-select v-model="selectedAgent" size="small" style="width: 155px">
            <el-option label="智能路由（自动）" value="" />
            <el-option label="售前顾问 Agent" value="presales" />
            <el-option label="售后专员 Agent" value="aftersales" />
            <el-option label="技术支持 Agent" value="techsupport" />
          </el-select>

          <el-popover v-if="currentConversationId" placement="bottom" :width="230" trigger="click">
            <template #reference>
              <el-button size="small" plain type="primary">满意度评价</el-button>
            </template>
            <div class="rating-box">
              <div class="rating-label">为本次客服回答打分（同步上报 AEM）：</div>
              <el-rate v-model="currentRating" @change="handleRateConversation" />
            </div>
          </el-popover>
        </div>
      </header>

      <!-- 消息流 -->
      <div class="message-viewport" ref="viewportRef">
        <div v-if="!messages.length" class="welcome-panel">
          <h2>智途车影 · 多 Agent 智能客服</h2>
          <p>支持售前选购、订单售后、技术排查自动路由或手动指定 Agent，回答自动关联知识库出处并实时落库至「客服对话」</p>
          <div class="starter-grid">
            <el-card
              v-for="item in starterPrompts"
              :key="item.text"
              shadow="hover"
              class="starter-card"
              @click="quickSend(item.text)"
            >
              <el-tag size="small" :type="agentTagType(item.type)">{{ item.label }}</el-tag>
              <div class="starter-text">{{ item.text }}</div>
            </el-card>
          </div>
        </div>

        <div v-for="(msg, idx) in messages" :key="msg.id || idx" :class="['msg-row', msg.sender_type]">
          <div class="msg-bubble">
            <div class="msg-header">
              <span class="sender">{{ msg.sender_name }}</span>
              <el-tag v-if="msg.routing" size="small" effect="plain" type="info">
                {{ msg.routing.reason }}
              </el-tag>
              <span class="time">{{ msg.created_at }}</span>
            </div>

            <div class="msg-body markdown-body" v-html="renderMarkdown(msg.content)" />

            <!-- 显式引用出处卡片（默认展开，支持查看片段详情） -->
            <div v-if="msg.sources?.length" class="citations-box">
              <div class="citations-title">
                <el-icon><Document /></el-icon>
                <span>参考出处（共 {{ msg.sources.length }} 条知识库来源）</span>
              </div>
              <div class="citations-list">
                <div v-for="src in msg.sources" :key="src.chunk_id" class="citation-card">
                  <div class="citation-head">
                    <span class="citation-doc">《{{ src.document_name }}》</span>
                    <div class="citation-tags">
                      <el-tag size="small" effect="plain">{{ src.knowledge_base_name }}</el-tag>
                      <el-tag size="small" type="success">相关度 {{ (src.score * 100).toFixed(0) }}%</el-tag>
                    </div>
                  </div>
                  <div class="citation-snippet">{{ src.content.slice(0, 180) }}{{ src.content.length > 180 ? '...' : '' }}</div>
                </div>
              </div>
            </div>

            <!-- 工具调用折叠展示 -->
            <el-collapse v-if="msg.tool_calls?.length" class="extra-collapse">
              <el-collapse-item :title="`已调用 ${msg.tool_calls.length} 个业务工具`" name="tools">
                <div v-for="(call, cIdx) in msg.tool_calls" :key="cIdx" class="tool-item">
                  <div class="tool-head">
                    <strong>{{ call.tool_name }}</strong>
                    <el-tag size="small" :type="call.success ? 'success' : 'danger'">
                      {{ call.success ? '成功' : '失败' }}
                    </el-tag>
                    <span class="tool-args">参数: {{ JSON.stringify(call.args) }}</span>
                  </div>
                  <div v-if="!call.success" class="tool-error">{{ call.error }}</div>
                </div>
              </el-collapse-item>
            </el-collapse>

            <!-- 最新 Agent 回复快捷满意度反馈（联动 AEM 线上监控） -->
            <div
              v-if="msg.sender_type === 'agent' && idx === messages.length - 1 && !sending && currentConversationId"
              class="msg-feedback"
            >
              <span class="fb-hint">本次回答是否有帮助？</span>
              <el-button size="small" text type="success" @click="handleRateConversation(5)">满意</el-button>
              <el-button size="small" text type="danger" @click="handleRateConversation(1)">需改进（记入反馈）</el-button>
            </div>
          </div>
        </div>

        <div v-if="sending && !streamingActive" class="msg-row agent">
          <div class="msg-bubble typing">正在检索知识库并调度 Agent 处理...</div>
        </div>
      </div>

      <!-- 消息队列面板 -->
      <div v-if="messageQueue.length" class="queue-panel">
        <div class="queue-header">
          <div class="queue-title">
            <el-icon><List /></el-icon>
            <span>待发送消息队列（{{ messageQueue.length }} 条，按顺序自动发送）</span>
          </div>
          <div class="queue-actions">
            <el-button size="small" link type="primary" @click="toggleQueuePause">
              {{ queuePaused ? '继续队列' : '暂停队列' }}
            </el-button>
            <el-button size="small" link type="danger" @click="clearQueue">清空队列</el-button>
          </div>
        </div>
        <div class="queue-items">
          <div v-for="(item, qIdx) in messageQueue" :key="item.id" class="queue-item">
            <span class="queue-idx">#{{ qIdx + 1 }}</span>
            <el-tag size="small" :type="agentTagType(item.agentType)">
              {{ item.agentType ? agentLabel(item.agentType) : '自动路由' }}
            </el-tag>
            <span class="queue-text">{{ item.text }}</span>
            <el-button size="small" link type="danger" @click="removeQueueItem(item.id)">移除</el-button>
          </div>
        </div>
      </div>

      <!-- 底部输入区 -->
      <footer class="chat-input-bar">
        <el-input
          v-model="inputText"
          type="textarea"
          :rows="2"
          resize="none"
          placeholder="输入问题，按 Enter 发送（回答中按 Enter 自动加入消息队列），Shift + Enter 换行..."
          @keydown.enter.exact.prevent="handleSendOrEnqueue"
        />
        <div class="input-actions">
          <el-button plain @click="handleEnqueueOnly" :disabled="!inputText.trim()">
            加入队列
          </el-button>
          <el-button type="primary" :loading="sending && !inputText.trim()" @click="handleSendOrEnqueue">
            {{ sending ? '排队发送' : '发送' }}
          </el-button>
        </div>
      </footer>
    </main>
  </div>
</template>

<script setup>
import { nextTick, onMounted, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import MarkdownIt from 'markdown-it'
import {
  deleteUserConversation,
  getUserConversationDetail,
  getUserConversations,
  streamAgentMessage,
  updateUserConversation
} from '@/api/agents'
import { useUserStore } from '@/stores/user'

const md = new MarkdownIt({ html: false, linkify: true, breaks: true })
const userStore = useUserStore()

const conversations = ref([])
const loadingSessions = ref(false)
const currentConversationId = ref(null)
const currentConversation = ref(null)
const messages = ref([])
const selectedAgent = ref('')
const activeAgentType = ref('')
const currentRating = ref(0)
const inputText = ref('')
const sending = ref(false)
const streamingActive = ref(false)
const viewportRef = ref(null)

// 消息队列状态
const messageQueue = ref([])
const queuePaused = ref(false)
let queueSeq = 1

const starterPrompts = [
  { type: 'presales', label: '售前咨询', text: '推荐一款300元左右前后双摄行车记录仪，顺便查一下 M2 流媒体多少钱' },
  { type: 'aftersales', label: '售后查询', text: '签收后几天内支持无理由退换货？主机和降压线质保多久？' },
  { type: 'techsupport', label: '技术支持', text: '行车记录仪报错 code 123 怎么排查解决？' }
]

const renderMarkdown = text => md.render(text || '')

const agentLabel = type => {
  const map = {
    presales: '售前顾问',
    aftersales: '售后专员',
    techsupport: '技术支持',
    handoff: '人工转接'
  }
  return map[type] || '智能客服'
}

const agentTagType = type => {
  const map = {
    presales: 'success',
    aftersales: 'warning',
    techsupport: 'danger',
    handoff: 'info'
  }
  return map[type] || 'info'
}

const scrollToBottom = async () => {
  await nextTick()
  if (viewportRef.value) {
    viewportRef.value.scrollTop = viewportRef.value.scrollHeight
  }
}

const loadConversations = async () => {
  loadingSessions.value = true
  try {
    conversations.value = await getUserConversations()
  } finally {
    loadingSessions.value = false
  }
}

const selectConversation = async conv => {
  if (sending.value) {
    ElMessage.warning('当前正在生成回复，请稍候再切换会话')
    return
  }
  currentConversationId.value = conv.id
  currentConversation.value = conv
  activeAgentType.value = conv.agent_type
  currentRating.value = conv.satisfaction_rating || 0

  const detail = await getUserConversationDetail(conv.id)
  currentConversation.value = detail.conversation
  messages.value = detail.messages || []
  await scrollToBottom()
}

const handleNewConversation = () => {
  if (sending.value) {
    ElMessage.warning('请等待当前回复结束后新建对话')
    return
  }
  currentConversationId.value = null
  currentConversation.value = null
  messages.value = []
  activeAgentType.value = ''
  currentRating.value = 0
}

const handleDeleteConversation = async conv => {
  await ElMessageBox.confirm(`确认删除会话「${conv.topic}」吗？`, '删除确认', { type: 'warning' })
  await deleteUserConversation(conv.id)
  if (currentConversationId.value === conv.id) {
    handleNewConversation()
  }
  ElMessage.success('会话已删除')
  await loadConversations()
}

const handleRateConversation = async score => {
  if (!currentConversationId.value || !score) return
  currentRating.value = score
  await updateUserConversation(currentConversationId.value, { satisfaction_rating: score })
  ElMessage.success(`已评价 ${score} 星，反馈已记录！`)
}

const quickSend = text => {
  inputText.value = text
  handleSendOrEnqueue()
}

const enqueueMessage = (text, agentType = selectedAgent.value) => {
  messageQueue.value.push({
    id: queueSeq++,
    text,
    agentType
  })
}

const handleEnqueueOnly = () => {
  const text = inputText.value.trim()
  if (!text) return
  enqueueMessage(text)
  inputText.value = ''
  ElMessage.info('已加入待发送消息队列')
  if (!sending.value && !queuePaused.value) {
    drainQueue()
  }
}

const handleSendOrEnqueue = () => {
  const text = inputText.value.trim()
  if (!text) return
  inputText.value = ''
  if (sending.value || queuePaused.value || messageQueue.value.length > 0) {
    enqueueMessage(text)
    if (!sending.value && !queuePaused.value) {
      drainQueue()
    }
    return
  }
  dispatchSingleMessage(text, selectedAgent.value)
}

const removeQueueItem = id => {
  messageQueue.value = messageQueue.value.filter(item => item.id !== id)
}

const clearQueue = () => {
  messageQueue.value = []
}

const toggleQueuePause = () => {
  queuePaused.value = !queuePaused.value
  if (!queuePaused.value && !sending.value) {
    drainQueue()
  }
}

const drainQueue = async () => {
  if (sending.value || queuePaused.value || !messageQueue.value.length) return
  const nextItem = messageQueue.value.shift()
  await dispatchSingleMessage(nextItem.text, nextItem.agentType)
}

const dispatchSingleMessage = async (text, agentType) => {
  const nowStr = new Date().toLocaleTimeString('zh-CN', { hour12: false })
  messages.value.push({
    sender_type: 'customer',
    sender_name: userStore.userInfo?.nickname || userStore.userInfo?.username || '我',
    content: text,
    created_at: nowStr
  })
  sending.value = true
  streamingActive.value = false
  await scrollToBottom()

  const agentMsg = {
    id: null,
    sender_type: 'agent',
    sender_name: '智能客服',
    content: '',
    routing: null,
    sources: [],
    tool_calls: [],
    created_at: new Date().toLocaleTimeString('zh-CN', { hour12: false })
  }
  let pushed = false
  const ensurePushed = () => {
    if (!pushed) {
      messages.value.push(agentMsg)
      pushed = true
      streamingActive.value = true
    }
  }

  try {
    const payload = { message: text }
    if (currentConversationId.value) payload.conversation_id = currentConversationId.value
    if (agentType) payload.agent_type = agentType

    await streamAgentMessage(payload, {
      onMeta(meta) {
        ensurePushed()
        currentConversationId.value = meta.conversation_id
        activeAgentType.value = meta.agent_type
        agentMsg.sender_name = meta.agent_name || '智能客服'
        agentMsg.routing = meta.routing
      },
      onSources(sources) {
        ensurePushed()
        agentMsg.sources = sources || []
      },
      onToolCalls(toolCalls) {
        ensurePushed()
        agentMsg.tool_calls = toolCalls || []
      },
      onDelta(piece) {
        ensurePushed()
        agentMsg.content += piece
        scrollToBottom()
      },
      onDone(done) {
        ensurePushed()
        agentMsg.id = done.agent_message_id
        currentConversationId.value = done.conversation_id
        activeAgentType.value = done.agent_type
        currentConversation.value = {
          ...(currentConversation.value || {}),
          id: done.conversation_id,
          topic: done.topic,
          agent_type: done.agent_type,
          status: done.status
        }
      },
      onError(errMsg) {
        ElMessage.error(errMsg)
      }
    })
    await scrollToBottom()
    await loadConversations()
  } catch (err) {
    ElMessage.error(err.message || '发送消息失败')
  } finally {
    sending.value = false
    streamingActive.value = false
    if (!queuePaused.value && messageQueue.value.length > 0) {
      setTimeout(() => drainQueue(), 150)
    }
  }
}

onMounted(loadConversations)
</script>

<style scoped>
.chat-page {
  display: flex;
  height: 100%;
  width: 100%;
  background: #f5f7fa;
  overflow: hidden;
}
.chat-sidebar {
  width: 268px;
  flex-shrink: 0;
  background: #fff;
  border-right: 1px solid #e4e7ed;
  display: flex;
  flex-direction: column;
}
.sidebar-top {
  padding: 14px;
  border-bottom: 1px solid #ebeef5;
}
.session-list {
  flex: 1;
  overflow-y: auto;
  padding: 10px;
}
.session-item {
  padding: 11px 12px;
  border-radius: 8px;
  cursor: pointer;
  margin-bottom: 8px;
  border: 1px solid transparent;
  transition: background 0.15s;
}
.session-item:hover {
  background: #f5f7fa;
}
.session-item.active {
  background: #ecf5ff;
  border-color: #b3d8ff;
}
.session-title {
  font-size: 14px;
  font-weight: 500;
  color: #303133;
  margin-bottom: 6px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.session-meta {
  display: flex;
  align-items: center;
  justify-content: space-between;
  font-size: 12px;
  color: #909399;
}
.chat-main {
  flex: 1;
  display: flex;
  flex-direction: column;
  min-width: 0;
  height: 100%;
}
.chat-header {
  height: 56px;
  flex-shrink: 0;
  background: #fff;
  border-bottom: 1px solid #e4e7ed;
  padding: 0 20px;
  display: flex;
  justify-content: space-between;
  align-items: center;
}
.header-info,
.header-controls {
  display: flex;
  align-items: center;
  gap: 10px;
}
.header-info h3 {
  margin: 0;
  font-size: 15px;
  color: #1f2937;
}
.control-label {
  font-size: 13px;
  color: #606266;
}
.message-viewport {
  flex: 1;
  overflow-y: auto;
  padding: 20px;
}
.welcome-panel {
  max-width: 780px;
  margin: 32px auto;
  text-align: center;
}
.welcome-panel h2 {
  margin: 0 0 10px;
  color: #1f2937;
}
.welcome-panel p {
  color: #606266;
  margin-bottom: 24px;
  font-size: 14px;
}
.starter-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
  gap: 16px;
  text-align: left;
}
.starter-card {
  cursor: pointer;
}
.starter-text {
  margin-top: 10px;
  font-size: 14px;
  color: #303133;
  line-height: 1.5;
}
.msg-row {
  display: flex;
  margin-bottom: 16px;
}
.msg-row.customer {
  justify-content: flex-end;
}
.msg-row.agent {
  justify-content: flex-start;
}
.msg-bubble {
  max-width: 78%;
  padding: 14px 16px;
  border-radius: 10px;
  background: #fff;
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.06);
}
.msg-row.customer .msg-bubble {
  background: #ecf5ff;
}
.msg-header {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 12px;
  color: #909399;
  margin-bottom: 8px;
}
.sender {
  font-weight: 600;
  color: #303133;
}
.msg-body {
  font-size: 14px;
  line-height: 1.7;
  color: #303133;
  word-break: break-word;
}
.msg-body :deep(p) {
  margin: 0 0 8px 0;
}
.msg-body :deep(p:last-child) {
  margin-bottom: 0;
}
.citations-box {
  margin-top: 12px;
  padding: 10px 12px;
  background: #f0f9eb;
  border: 1px solid #d1edc4;
  border-radius: 8px;
}
.citations-title {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  font-weight: 600;
  color: #2f855a;
  margin-bottom: 8px;
}
.citations-list {
  display: flex;
  flex-direction: column;
  gap: 8px;
}
.citation-card {
  background: #fff;
  border: 1px solid #e1f3d8;
  border-radius: 6px;
  padding: 8px 10px;
  font-size: 12px;
}
.citation-head {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 8px;
  margin-bottom: 4px;
}
.citation-doc {
  font-weight: 600;
  color: #1f2937;
}
.citation-tags {
  display: flex;
  gap: 6px;
}
.citation-snippet {
  color: #606266;
  line-height: 1.5;
}
.extra-collapse {
  margin-top: 10px;
}
.tool-item {
  padding: 8px;
  background: #f5f7fa;
  border-radius: 6px;
  margin-bottom: 6px;
  font-size: 12px;
}
.tool-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  margin-bottom: 4px;
}
.tool-args {
  color: #606266;
  overflow: hidden;
  text-overflow: ellipsis;
}
.tool-error {
  color: #f56c6c;
}
.msg-feedback {
  margin-top: 8px;
  padding-top: 6px;
  border-top: 1px dashed #ebeef5;
  display: flex;
  align-items: center;
  gap: 6px;
}
.fb-hint {
  font-size: 12px;
  color: #909399;
}
.typing {
  color: #909399;
  font-style: italic;
}
.queue-panel {
  flex-shrink: 0;
  background: #fffbeb;
  border-top: 1px solid #fde68a;
  padding: 8px 20px;
}
.queue-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 6px;
}
.queue-title {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  font-weight: 600;
  color: #b45309;
}
.queue-items {
  display: flex;
  flex-direction: column;
  gap: 4px;
  max-height: 96px;
  overflow-y: auto;
}
.queue-item {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 12px;
  background: #fff;
  padding: 4px 10px;
  border-radius: 6px;
  border: 1px solid #fef3c7;
}
.queue-idx {
  font-weight: 700;
  color: #d97706;
}
.queue-text {
  flex: 1;
  color: #374151;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.chat-input-bar {
  flex-shrink: 0;
  background: #fff;
  border-top: 1px solid #e4e7ed;
  padding: 12px 20px;
  display: flex;
  gap: 12px;
  align-items: flex-end;
}
.input-actions {
  display: flex;
  gap: 8px;
  flex-shrink: 0;
}
.rating-box {
  text-align: center;
}
.rating-label {
  font-size: 12px;
  color: #606266;
  margin-bottom: 8px;
}
</style>
