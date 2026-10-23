/**
 * 知识库相关 API
 */
import request from './request'

// 获取知识库列表
export function getKnowledgeBases() {
  return request({
    url: '/knowledge/',
    method: 'get'
  })
}

// 获取知识库的文档列表
export function getDocuments(knowledgeBaseId) {
  return request({
    url: `/knowledge/${knowledgeBaseId}/documents`,
    method: 'get'
  })
}

// 获取文档内容
export function getDocumentContent(knowledgeBaseId, documentName) {
  return request({
    url: `/knowledge/${knowledgeBaseId}/documents/${encodeURIComponent(documentName)}/content`,
    method: 'get'
  })
}

// 检索知识库
export function searchKnowledge(query, knowledgeBaseId = null, topK = 4, threshold = 0.7) {
  return request({
    url: '/knowledge/search',
    method: 'post',
    params: {
      query,
      knowledge_base_id: knowledgeBaseId,
      top_k: topK,
      threshold
    }
  })
}

// 获取知识库统计信息
export function getKnowledgeStats() {
  return request({
    url: '/knowledge/stats',
    method: 'get'
  })
}
