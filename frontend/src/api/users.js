/**
 * 管理员人员与权限管理 API（对接 backend 8000 /api/users/admin/*）
 */
import request from './request'

export const getAdminUsers = (params) => request.get('/users/admin/list', { params })

export const createAdminUser = (data) => request.post('/users/admin/create', data)

export const updateUserRole = (userId, role) => request.put(`/users/admin/${userId}/role`, { role })

export const updateUserStatus = (userId, status) => request.put(`/users/admin/${userId}/status`, { status })

export const resetUserPassword = (userId, new_password) =>
  request.put(`/users/admin/${userId}/reset-password`, { new_password })
