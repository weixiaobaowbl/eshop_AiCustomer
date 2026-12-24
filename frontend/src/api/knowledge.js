/**
 * 知识库与 RAG 问答相关 API（对接 backend-agent 8001 端口）
 */
import agentRequest from './agentRequest'

export function getKnowledgeBases() {
  return agentRequest.get('/knowledge/')
}

export function createKnowledgeBase(data) {
  return agentRequest.post('/knowledge/', data)
}

export function updateKnowledgeBase(knowledgeBaseId, data) {
  return agentRequest.put(`/knowledge/${knowledgeBaseId}`, data)
}

export function deleteKnowledgeBase(knowledgeBaseId) {
  return agentRequest.delete(`/knowledge/${knowledgeBaseId}`)
}

export function getDocuments(knowledgeBaseId) {
  return agentRequest.get(`/knowledge/${knowledgeBaseId}/documents`)
}

export function getDocumentContent(knowledgeBaseId, documentName) {
  return agentRequest.get(
    `/knowledge/${knowledgeBaseId}/documents/${encodeURIComponent(documentName)}/content`
  )
}

export function uploadDocuments(knowledgeBaseId, files) {
  const formData = new FormData()
  for (const file of files) {
    formData.append('files', file)
  }
  return agentRequest.post(`/knowledge/${knowledgeBaseId}/documents/upload`, formData)
}

export function deleteDocument(knowledgeBaseId, documentName) {
  return agentRequest.delete(
    `/knowledge/${knowledgeBaseId}/documents/${encodeURIComponent(documentName)}`
  )
}

export function moveDocument(knowledgeBaseId, documentName, targetKnowledgeBaseId) {
  return agentRequest.post(
    `/knowledge/${knowledgeBaseId}/documents/${encodeURIComponent(documentName)}/move`,
    { target_knowledge_base_id: targetKnowledgeBaseId }
  )
}

export function searchKnowledge(
  query,
  knowledgeBaseId = null,
  topK = 4,
  threshold = 0.35,
  searchType = 'similarity'
) {
  return agentRequest.post('/knowledge/search', null, {
    params: {
      query,
      knowledge_base_id: knowledgeBaseId || undefined,
      top_k: topK,
      threshold,
      search_type: searchType
    }
  })
}

export function askKnowledge(payload) {
  return agentRequest.post('/knowledge/ask', payload)
}

export function getKnowledgeStats() {
  return agentRequest.get('/knowledge/stats')
}
