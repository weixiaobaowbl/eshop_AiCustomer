/**
 * 商品相关 API
 */
import request from './request'

// 获取商品列表
export function getProducts(params = {}) {
  return request({
    url: '/products/list',
    method: 'get',
    params
  })
}

// 获取商品详情
export function getProduct(id) {
  return request({
    url: `/products/${id}`,
    method: 'get'
  })
}

// 创建商品
export function createProduct(data) {
  return request({
    url: '/products/',
    method: 'post',
    data
  })
}

// 更新商品
export function updateProduct(id, data) {
  return request({
    url: `/products/${id}`,
    method: 'put',
    data
  })
}

// 删除商品
export function deleteProduct(id) {
  return request({
    url: `/products/${id}`,
    method: 'delete'
  })
}

// 获取所有分类
export function getCategories() {
  return request({
    url: '/products/categories/all',
    method: 'get'
  })
}
