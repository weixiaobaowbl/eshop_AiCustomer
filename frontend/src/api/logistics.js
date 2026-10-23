import request from '@/api/request'

// 根据订单获取物流
export const getLogisticsByOrder = (orderId) => {
  return request.get(`/logistics/order/${orderId}`)
}

// 获取物流列表
export const getLogisticsList = (params) => {
  return request.get('/logistics/list', { params })
}

// 获取物流统计
export const getLogisticsStats = () => {
  return request.get('/logistics/stats/overview')
}
