/**
 * 电商数据分析 Agent API（对接 backend-agent 8001 端口，仅管理员）
 */
import agentRequest, { AGENT_API_BASE } from './agentRequest'

export function getAnalysisPresets() {
  return agentRequest.get('/analysis/presets')
}

export function getAnalysisSchema() {
  return agentRequest.get('/analysis/schema')
}

export function queryAnalysis(payload) {
  return agentRequest.post('/analysis/query', payload)
}

/**
 * SSE 流式数据分析
 * @param {object} payload - { question, history? }
 * @param {object} handlers - { onProgress?, onPayload?, onDelta?, onDone?, onError? }
 */
export async function streamAnalysis(payload, handlers = {}) {
  const token = localStorage.getItem('token')
  const response = await fetch(`${AGENT_API_BASE}/analysis/stream`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {})
    },
    body: JSON.stringify(payload)
  })

  if (!response.ok) {
    let detail = `请求失败 (${response.status})`
    try {
      const errBody = await response.json()
      detail = errBody.detail || errBody.message || detail
    } catch {
      // 忽略非 JSON 错误体
    }
    if (response.status === 401) {
      localStorage.removeItem('token')
      window.location.href = '/login'
    }
    throw new Error(detail)
  }

  const reader = response.body.getReader()
  const decoder = new TextDecoder('utf-8')
  let buffer = ''

  while (true) {
    const { done, value } = await reader.read()
    if (done) break
    buffer += decoder.decode(value, { stream: true })

    const blocks = buffer.split('\n\n')
    buffer = blocks.pop() || ''
    for (const block of blocks) {
      dispatchBlock(block, handlers)
    }
  }
  if (buffer.trim()) {
    dispatchBlock(buffer, handlers)
  }
}

function dispatchBlock(block, handlers) {
  let eventName = 'message'
  const dataLines = []
  for (const line of block.split('\n')) {
    if (line.startsWith('event:')) eventName = line.slice(6).trim()
    else if (line.startsWith('data:')) dataLines.push(line.slice(5).trim())
  }
  if (!dataLines.length) return

  const data = JSON.parse(dataLines.join('\n'))
  if (eventName === 'progress') handlers.onProgress?.(data)
  else if (eventName === 'payload') handlers.onPayload?.(data)
  else if (eventName === 'delta') handlers.onDelta?.(data.text || '')
  else if (eventName === 'done') handlers.onDone?.(data)
  else if (eventName === 'error') handlers.onError?.(data.message || '数据分析失败')
}
