import request from '@/api/request'

// 获取浏览记录
export const getBrowsingHistory = (params) => {
  return request.get('/user-behavior/browsing/list', { params })
}

// 获取收藏列表
export const getFavorites = (params) => {
  return request.get('/user-behavior/favorites/list', { params })
}

// 获取搜索历史
export const getSearchHistory = (params) => {
  return request.get('/user-behavior/search/list', { params })
}

// 获取用户行为统计
export const getBehaviorStats = () => {
  return request.get('/user-behavior/stats/overview')
}
