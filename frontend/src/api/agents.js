/**
 * 多 Agent 智能客服、配置管理与 SSE 流式对话 API（对接 backend-agent 8001 端口）
 */
import agentRequest from './agentRequest'

const AGENT_API_BASE = import.meta.env.VITE_AGENT_API_BASE || 'http://localhost:8001/api'

export function sendAgentMessage(payload) {
  return agentRequest.post('/agents/chat', payload)
}

/**
 * SSE 流式对话请求
 * @param {object} payload - { message, conversation_id?, agent_type? }
 * @param {object} handlers - { onMeta?, onSources?, onToolCalls?, onDelta?, onDone?, onError? }
 */
export async function streamAgentMessage(payload, handlers = {}) {
  const token = localStorage.getItem('token')
  const response = await fetch(`${AGENT_API_BASE}/agents/chat/stream`, {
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
      dispatchSseBlock(block, handlers)
    }
  }
  if (buffer.trim()) {
    dispatchSseBlock(buffer, handlers)
  }
}

function dispatchSseBlock(block, handlers) {
  let eventName = 'message'
  const dataLines = []
  for (const line of block.split('\n')) {
    if (line.startsWith('event:')) {
      eventName = line.slice(6).trim()
    } else if (line.startsWith('data:')) {
      dataLines.push(line.slice(5).trim())
    }
  }
  if (!dataLines.length) return

  const data = JSON.parse(dataLines.join('\n'))
  if (eventName === 'meta') handlers.onMeta?.(data)
  else if (eventName === 'sources') handlers.onSources?.(data)
  else if (eventName === 'tool_calls') handlers.onToolCalls?.(data)
  else if (eventName === 'delta') handlers.onDelta?.(data.text || '')
  else if (eventName === 'done') handlers.onDone?.(data)
  else if (eventName === 'error') handlers.onError?.(data.message || '流式生成失败')
}

export function detectIntent(payload) {
  return agentRequest.post('/agents/intent', payload)
}

export function getAgentsList() {
  return agentRequest.get('/agents/list')
}

export function updateAgentConfig(agentType, payload) {
  return agentRequest.put(`/agents/${agentType}`, payload)
}

export function resetAgentConfig(agentType) {
  return agentRequest.post(`/agents/${agentType}/reset`)
}

export function testSingleAgent(agentType, message) {
  return agentRequest.post(`/agents/${agentType}/test`, { message })
}

export function getAgentTools(agentType = null) {
  return agentRequest.get('/agents/tools', {
    params: agentType ? { agent_type: agentType } : undefined
  })
}

export function getUserConversations(limit = 50) {
  return agentRequest.get('/conversations/', { params: { limit } })
}

export function createUserConversation(payload = {}) {
  return agentRequest.post('/conversations/', payload)
}

export function getUserConversationDetail(conversationId) {
  return agentRequest.get(`/conversations/${conversationId}`)
}

export function updateUserConversation(conversationId, payload) {
  return agentRequest.put(`/conversations/${conversationId}`, payload)
}

export function deleteUserConversation(conversationId) {
  return agentRequest.delete(`/conversations/${conversationId}`)
}
