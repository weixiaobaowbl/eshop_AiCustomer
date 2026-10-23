/**
 * 支付相关 API
 */
import request from './request'

// 创建支付记录
export function createPayment(data) {
  return request({
    url: '/payments/create',
    method: 'post',
    data
  })
}

// 确认支付
export function confirmPayment(id) {
  return request({
    url: `/payments/${id}/confirm`,
    method: 'post'
  })
}

// 查询订单支付记录
export function getPaymentByOrder(orderId) {
  return request({
    url: `/payments/order/${orderId}`,
    method: 'get'
  })
}

// 获取支付列表（管理员）
export function getPayments(params = {}) {
  return request({
    url: '/payments/list',
    method: 'get',
    params
  })
}
