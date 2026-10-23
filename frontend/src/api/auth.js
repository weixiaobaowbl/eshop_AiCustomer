/**
 * 认证相关 API
 */
import request from './request'

// 用户登录
// python 的 request 和这个写法一样
export function login(username, password) {
  return request({     //这里发数据到后端去
    url: '/auth/login',  // url
    method: 'post',      //请求方法
    data: {              //data
      username,
      password
    }
  })
}

// 用户注册
export function register(data) {
  return request({
    url: '/auth/register',
    method: 'post',
    data
  })
}

// 获取当前用户信息
export function getUserInfo() {
  return request({
    url: '/auth/info',
    method: 'get'
  })
}

// 退出登录
export function logout() {
  // 清除本地存储的 token
  localStorage.removeItem('token')
  localStorage.removeItem('userInfo')
  return Promise.resolve()
}
