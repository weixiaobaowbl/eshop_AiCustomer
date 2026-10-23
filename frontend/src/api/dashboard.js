/**
 * 统计数据 API
 */
import request from './request'

// 获取首页统计数据
export function getStatistics() {
  return request({
    url: '/dashboard/statistics',
    method: 'get'
  })
}
