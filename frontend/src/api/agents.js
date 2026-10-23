/**
 * Agent 相关 API
 */
import request from './request'

// 获取 Agent 列表
export function getAgents() {
  return request({
    url: '/agents/list',
    method: 'get'
  })
}

// 获取 Agent 配置
export function getAgentConfig(agentType) {
  return request({
    url: `/agents/${agentType}/config`,
    method: 'get'
  })
}

// 更新 Agent 配置
export function updateAgentConfig(agentType, data) {
  return request({
    url: `/agents/${agentType}/config`,
    method: 'put',
    data
  })
}

// 测试 Agent
export function testAgent(agentType, query) {
  return request({
    url: `/agents/${agentType}/test`,
    method: 'post',
    data: { query }
  })
}
