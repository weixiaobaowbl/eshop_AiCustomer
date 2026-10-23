/**
 * 聊天相关 API
 */
import request from './request'

// 发送消息
export function sendMessage(conversationId, message) {
  return request({
    url: '/chat/send',
    method: 'post',
    data: {
      conversation_id: conversationId,
      message: message
    }
  })
}

// 获取会话列表
export function getConversations() {
  return request({
    url: '/chat/conversations',
    method: 'get'
  })
}

// 获取会话详情
export function getConversationDetail(conversationId) {
  return request({
    url: `/chat/conversations/${conversationId}`,
    method: 'get'
  })
}

// 创建新会话
export function createConversation() {
  return request({
    url: '/chat/conversations',
    method: 'post'
  })
}

// 删除会话
export function deleteConversation(conversationId) {
  return request({
    url: `/chat/conversations/${conversationId}`,
    method: 'delete'
  })
}
