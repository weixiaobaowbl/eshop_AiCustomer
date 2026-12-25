/**
 * Agent 系统监控与日志 API（对接 backend-agent 8001 端口）
 */
import agentRequest from './agentRequest'

export function getMonitorOverview() {
  return agentRequest.get('/monitor/overview')
}

export function getMonitorLogs(params = {}) {
  return agentRequest.get('/monitor/logs', { params })
}

export async function exportMonitorReport() {
  const blob = await agentRequest.get('/monitor/export', { responseType: 'blob' })
  return blob
}
