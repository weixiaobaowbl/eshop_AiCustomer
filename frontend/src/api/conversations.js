import request from '@/api/request'

// 获取对话列表
export const getConversations = (params) => {
  return request.get('/conversations/list', { params })
}

// 获取对话详情
export const getConversationDetail = (id) => {
  return request.get(`/conversations/${id}`)
}

// 获取对话统计
export const getConversationStats = () => {
  return request.get('/conversations/stats/overview')
}
