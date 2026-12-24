<template>
  <div class="chat-page">
    <!-- 左侧历史会话栏 -->
    <aside class="chat-sidebar">
      <div class="sidebar-top">
        <el-button type="primary" style="width: 100%" @click="handleNewConversation">
          + 新建对话
        </el-button>
        <el-button style="width: 100%; margin: 8px 0 0 0" @click="$router.push('/')">
          返回首页
        </el-button>
      </div>

      <div class="session-list" v-loading="loadingSessions">
        <div
          v-for="conv in conversations"
          :key="conv.id"
          :class="['session-item', { active: conv.id === currentConversationId }]"
          @click="selectConversation(conv)"
        >
          <div class="session-title">{{ conv.topic || '新对话' }}</div>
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
          <h3>{{ currentConversation?.topic || '智能客服对话' }}</h3>
          <el-tag v-if="activeAgentType" :type="agentTagType(activeAgentType)" size="small">
            当前：{{ agentLabel(activeAgentType) }}
          </el-tag>
        </div>

        <div class="header-controls">
          <el-select v-model="selectedAgent" size="small" style="width: 150px">
            <el-option label="智能路由（自动）" value="" />
            <el-option label="售前顾问 Agent" value="presales" />
            <el-option label="售后专员 Agent" value="aftersales" />
            <el-option label="技术支持 Agent" value="techsupport" />
          </el-select>

          <el-popover v-if="currentConversationId" placement="bottom" :width="220" trigger="click">
            <template #reference>
              <el-button size="small">满意度评价</el-button>
            </template>
            <div class="rating-box">
              <div class="rating-label">为本次客服服务评分：</div>
              <el-rate v-model="currentRating" @change="handleRateConversation" />
            </div>
          </el-popover>
        </div>
      </header>

      <!-- 消息流 -->
      <div class="message-viewport" ref="viewportRef">
        <div v-if="!messages.length" class="welcome-panel">
          <h2>🤖 电商多 Agent 智能客服</h2>
          <p>支持自动意图路由（售前咨询 / 售后服务 / 技术支持）、RAG 知识库检索、实时订单与商品查询</p>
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

            <!-- 工具调用折叠展示 -->
            <el-collapse v-if="msg.tool_calls?.length" class="extra-collapse">
              <el-collapse-item :title="`🔧 已调用 ${msg.tool_calls.length} 个业务工具`" name="tools">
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

            <!-- 知识库引用来源折叠展示 -->
            <el-collapse v-if="msg.sources?.length" class="extra-collapse">
              <el-collapse-item :title="`📚 引用知识库来源 (${msg.sources.length})`" name="sources">
                <div v-for="src in msg.sources" :key="src.chunk_id" class="source-item">
                  <div class="source-head">
                    <span>{{ src.knowledge_base_name }} / {{ src.document_name }}</span>
                    <el-tag size="small" type="success">{{ (src.score * 100).toFixed(0) }}%</el-tag>
                  </div>
                  <div class="source-snippet">{{ src.content.slice(0, 180) }}...</div>
                </div>
              </el-collapse-item>
            </el-collapse>
          </div>
        </div>

        <div v-if="sending && !streamingActive" class="msg-row agent">
          <div class="msg-bubble typing">正在检索知识库并调度 Agent 处理...</div>
        </div>
      </div>

      <!-- 底部输入区 -->
      <footer class="chat-input-bar">
        <el-input
          v-model="inputText"
          type="textarea"
          :rows="2"
          resize="none"
          placeholder="输入您的问题，按 Enter 发送，Shift + Enter 换行..."
          @keydown.enter.exact.prevent="handleSend"
        />
        <el-button type="primary" :loading="sending" @click="handleSend">发送</el-button>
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

const starterPrompts = [
  { type: 'presales', label: '售前咨询', text: '推荐一款适合学生的笔记本或平板，顺便查一下 iPhone 15 Pro 多少钱' },
  { type: 'aftersales', label: '售后查询', text: '我的订单什么时候发货？另外如何申请退货？' },
  { type: 'techsupport', label: '技术支持', text: '智能设备报错 code 123 怎么排查解决？' }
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
  await updateUserConversation(currentConversationId.value, { satisfaction_rating: score })
  ElMessage.success(`已评价 ${score} 星，感谢反馈！`)
}

const quickSend = text => {
  inputText.value = text
  handleSend()
}

const handleSend = async () => {
  const text = inputText.value.trim()
  if (!text || sending.value) return

  const nowStr = new Date().toLocaleTimeString('zh-CN', { hour12: false })
  messages.value.push({
    sender_type: 'customer',
    sender_name: userStore.userInfo?.nickname || userStore.userInfo?.username || '我',
    content: text,
    created_at: nowStr
  })
  inputText.value = ''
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
    if (selectedAgent.value) payload.agent_type = selectedAgent.value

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
  }
}

onMounted(loadConversations)
</script>

<style scoped>
.chat-page {
  display: flex;
  height: 100vh;
  background: #f5f7fa;
}
.chat-sidebar {
  width: 280px;
  background: #fff;
  border-right: 1px solid #e4e7ed;
  display: flex;
  flex-direction: column;
}
.sidebar-top {
  padding: 16px;
  border-bottom: 1px solid #ebeef5;
}
.session-list {
  flex: 1;
  overflow-y: auto;
  padding: 10px;
}
.session-item {
  padding: 12px;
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
}
.chat-header {
  height: 60px;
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
  gap: 12px;
}
.header-info h3 {
  margin: 0;
  font-size: 16px;
}
.message-viewport {
  flex: 1;
  overflow-y: auto;
  padding: 20px;
}
.welcome-panel {
  max-width: 780px;
  margin: 40px auto;
  text-align: center;
}
.welcome-panel p {
  color: #606266;
  margin-bottom: 24px;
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
  max-width: 76%;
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
.extra-collapse {
  margin-top: 10px;
}
.tool-item,
.source-item {
  padding: 8px;
  background: #f5f7fa;
  border-radius: 6px;
  margin-bottom: 6px;
  font-size: 12px;
}
.tool-head,
.source-head {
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
.source-snippet {
  color: #606266;
  line-height: 1.5;
}
.typing {
  color: #909399;
  font-style: italic;
}
.chat-input-bar {
  background: #fff;
  border-top: 1px solid #e4e7ed;
  padding: 14px 20px;
  display: flex;
  gap: 12px;
  align-items: flex-end;
}
.rating-box {
  text-align: center;
}
.rating-label {
  font-size: 13px;
  margin-bottom: 8px;
}
</style>
