/**
 * 订单相关 API
 */
import request from './request'

// 获取购物车
export function getCart() {
  return request({
    url: '/orders/cart/list',
    method: 'get'
  })
}

// 添加到购物车
export function addToCart(data) {
  return request({
    url: '/orders/cart/add',
    method: 'post',
    data
  })
}

// 更新购物车商品数量
export function updateCartItem(id, data) {
  return request({
    url: `/orders/cart/${id}`,
    method: 'put',
    data
  })
}

// 删除购物车商品
export function deleteCartItem(id) {
  return request({
    url: `/orders/cart/${id}`,
    method: 'delete'
  })
}

// 获取地址列表
export function getAddresses() {
  return request({
    url: '/orders/addresses',
    method: 'get'
  })
}

// 创建订单
export function createOrder(data) {
  return request({
    url: '/orders/checkout',
    method: 'post',
    data
  })
}

// 获取订单列表
export function getOrders(params = {}) {
  return request({
    url: '/orders/orders/list',
    method: 'get',
    params
  })
}

// 获取订单详情
export function getOrder(id) {
  return request({
    url: `/orders/orders/${id}`,
    method: 'get'
  })
}

// 取消订单
export function cancelOrder(id) {
  return request({
    url: `/orders/orders/${id}/cancel`,
    method: 'post'
  })
}

// 更新订单状态（管理员）
export function updateOrderStatus(id, data) {
  return request({
    url: `/orders/orders/${id}/status`,
    method: 'put',
    data
  })
}
