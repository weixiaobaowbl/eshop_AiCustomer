/**
 * Agent 系统监控与日志 API（对接 backend-agent 8001 端口）
 */
import agentRequest from './agentRequest'

const AGENT_API_BASE = import.meta.env.VITE_AGENT_API_BASE || 'http://localhost:8001/api'

export function getMonitorOverview() {
  return agentRequest.get('/monitor/overview')
}

export function getMonitorLogs(params = {}) {
  return agentRequest.get('/monitor/logs', { params })
}

export function getMonitorExportUrl() {
  return `${AGENT_API_BASE}/monitor/export`
}
