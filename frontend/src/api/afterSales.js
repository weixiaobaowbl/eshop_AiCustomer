/**
 * 售后相关 API
 */
import request from './request'

// 申请售后
export function applyAfterSale(data) {
  return request({
    url: '/after-sales/apply',
    method: 'post',
    data
  })
}

// 获取售后列表
export function getAfterSales(params = {}) {
  return request({
    url: '/after-sales/list',
    method: 'get',
    params
  })
}

// 获取售后详情
export function getAfterSaleDetail(id) {
  return request({
    url: `/after-sales/${id}`,
    method: 'get'
  })
}

// 处理售后（管理员）
export function processAfterSale(id, data) {
  return request({
    url: `/after-sales/${id}/process`,
    method: 'put',
    data
  })
}

// 完成售后（管理员）
export function completeAfterSale(id) {
  return request({
    url: `/after-sales/${id}/complete`,
    method: 'put'
  })
}

// 取消售后
export function cancelAfterSale(id) {
  return request({
    url: `/after-sales/${id}/cancel`,
    method: 'post'
  })
}
