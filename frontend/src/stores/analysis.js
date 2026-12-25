/**
 * 电商数据分析 Agent 状态管理
 */
import { defineStore } from 'pinia'
import { ref } from 'vue'
import { getAnalysisPresets, getAnalysisSchema, streamAnalysis } from '@/api/analysis'

export const useAnalysisStore = defineStore('analysis', () => {
  const messages = ref([])
  const presets = ref([])
  const schema = ref([])
  const isLoading = ref(false)

  async function loadMeta() {
    if (presets.value.length && schema.value.length) return
    const [presetRes, schemaRes] = await Promise.all([
      getAnalysisPresets().catch(() => []),
      getAnalysisSchema().catch(() => [])
    ])
    presets.value = Array.isArray(presetRes) ? presetRes : []
    schema.value = Array.isArray(schemaRes) ? schemaRes : []
  }

  function clearMessages() {
    messages.value = []
  }

  function _buildHistory() {
    return messages.value
      .filter((m) => !m.isError && (m.content || m.report))
      .slice(-6)
      .map((m) => ({
        role: m.role,
        content: m.role === 'user' ? m.content : `${m.content || ''}\nSQL: ${m.sql || ''}`
      }))
  }

  async function sendQuestion(question) {
    const trimmed = question.trim()
    if (!trimmed || isLoading.value) return

    const history = _buildHistory()
    messages.value.push({
      id: Date.now(),
      role: 'user',
      content: trimmed,
      timestamp: Date.now()
    })

    const assistantMsg = {
      id: Date.now() + 1,
      role: 'assistant',
      content: '',
      progress: '正在启动分析...',
      sql: '',
      columns: [],
      data: [],
      chart: null,
      trend: null,
      correlation: null,
      report: '',
      mode: '',
      latency_ms: 0,
      isError: false,
      timestamp: Date.now()
    }
    messages.value.push(assistantMsg)
    const reactiveMsg = messages.value[messages.value.length - 1]

    isLoading.value = true
    try {
      await streamAnalysis(
        { question: trimmed, history },
        {
          onProgress: (p) => {
            reactiveMsg.progress = p.message || ''
          },
          onPayload: (payload) => {
            reactiveMsg.content = payload.answer || ''
            reactiveMsg.sql = payload.sql || ''
            reactiveMsg.columns = payload.columns || []
            reactiveMsg.data = payload.data || []
            reactiveMsg.chart = payload.chart || null
            reactiveMsg.trend = payload.trend || null
            reactiveMsg.correlation = payload.correlation || null
          },
          onDelta: (text) => {
            reactiveMsg.report += text
          },
          onDone: (meta) => {
            reactiveMsg.progress = ''
            reactiveMsg.mode = meta.mode || ''
            reactiveMsg.latency_ms = meta.latency_ms || 0
          },
          onError: (errText) => {
            reactiveMsg.progress = ''
            reactiveMsg.isError = true
            reactiveMsg.content = errText || '数据分析失败'
          }
        }
      )
    } catch (error) {
      reactiveMsg.progress = ''
      reactiveMsg.isError = true
      reactiveMsg.content = error.message || '数据分析请求失败'
    } finally {
      reactiveMsg.progress = ''
      isLoading.value = false
    }
  }

  return {
    messages,
    presets,
    schema,
    isLoading,
    loadMeta,
    clearMessages,
    sendQuestion
  }
})
