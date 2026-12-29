/**
 * Agent 系统 API 客户端（Port 8001）
 */
import axios from 'axios'
import { ElMessage } from 'element-plus'

export const AGENT_API_BASE = import.meta.env.VITE_AGENT_API_BASE || '/agent-api'

const agentRequest = axios.create({
  baseURL: AGENT_API_BASE,
  timeout: 60000
})

agentRequest.interceptors.request.use(
  config => {
    const token = localStorage.getItem('token')
    if (token) {
      config.headers.Authorization = `Bearer ${token}`
    }
    return config
  },
  error => Promise.reject(error)
)

agentRequest.interceptors.response.use(
  response => {
    const res = response.data
    if (res && typeof res.code !== 'undefined') {
      if (res.code === 200) {
        return res.data
      }
      ElMessage.error(res.message || '请求失败')
      return Promise.reject(new Error(res.message || '请求失败'))
    }
    return res
  },
  error => {
    const detail = error.response?.data?.detail || error.response?.data?.message
    if (error.response?.status === 401) {
      ElMessage.error(detail || '登录状态已失效，请重新登录')
      localStorage.removeItem('token')
      localStorage.removeItem('userInfo')
      window.location.href = '/login'
    } else if (detail) {
      ElMessage.error(detail)
    } else if (error.request) {
      ElMessage.error('无法连接 Agent 服务（8001 端口），请确认服务已启动')
    } else {
      ElMessage.error(error.message || '请求失败')
    }
    return Promise.reject(error)
  }
)

export default agentRequest
