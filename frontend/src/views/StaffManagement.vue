<template>
  <div class="staff-page">
    <div class="page-header">
      <div>
        <h2>人员权限管理</h2>
        <span class="subtitle">管理系统管理员、企业运营/客服员工与普通买家账号权限，支持新增员工、授权/降级及账号注销</span>
      </div>
      <el-button type="primary" @click="openCreateDialog">
        <el-icon><Plus /></el-icon>
        <span>新增员工账号</span>
      </el-button>
    </div>

    <!-- 概览统计 -->
    <el-row :gutter="16" class="stats-row">
      <el-col :xs="12" :sm="6">
        <el-card shadow="never"><el-statistic title="平台总账号数" :value="stats.total" /></el-card>
      </el-col>
      <el-col :xs="12" :sm="6">
        <el-card shadow="never"><el-statistic title="在职管理员 / 运营员工" :value="stats.admin_count" /></el-card>
      </el-col>
      <el-col :xs="12" :sm="6">
        <el-card shadow="never"><el-statistic title="活跃普通用户" :value="stats.user_count" /></el-card>
      </el-col>
      <el-col :xs="12" :sm="6">
        <el-card shadow="never"><el-statistic title="已注销 / 停用账号" :value="stats.inactive_count" /></el-card>
      </el-col>
    </el-row>

    <el-card shadow="never">
      <!-- 搜索筛选栏 -->
      <div class="filter-bar">
        <el-input
          v-model="filters.keyword"
          placeholder="搜索用户名 / 昵称岗位 / 邮箱 / 手机号"
          prefix-icon="Search"
          clearable
          style="width: 300px"
          @keyup.enter="handleSearch"
          @clear="handleSearch"
        />
        <el-select v-model="filters.role" placeholder="按角色筛选" clearable style="width: 150px" @change="handleSearch">
          <el-option label="管理员（运营/员工）" value="admin" />
          <el-option label="普通用户（买家）" value="user" />
        </el-select>
        <el-select v-model="filters.status" placeholder="按状态筛选" clearable style="width: 140px" @change="handleSearch">
          <el-option label="正常启用" value="active" />
          <el-option label="已注销停用" value="inactive" />
        </el-select>
        <el-button type="primary" @click="handleSearch">查询</el-button>
      </div>

      <!-- 账号列表 -->
      <el-table :data="users" v-loading="loading" stripe style="width: 100%">
        <el-table-column prop="id" label="ID" width="68" />
        <el-table-column label="用户名" width="150">
          <template #default="{ row }">
            <span class="uname">{{ row.username }}</span>
            <el-tag v-if="row.id === currentUserId" size="small" type="info" style="margin-left: 6px">当前</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="nickname" label="姓名 / 岗位" min-width="150" />
        <el-table-column prop="phone" label="手机号" width="130" />
        <el-table-column prop="email" label="邮箱" min-width="180" />
        <el-table-column label="角色权限" width="130">
          <template #default="{ row }">
            <el-tag :type="row.role === 'admin' ? 'danger' : 'success'" effect="light">
              {{ row.role === 'admin' ? '管理员权限' : '普通用户' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="账号状态" width="110">
          <template #default="{ row }">
            <el-tag :type="row.status === 'active' ? 'success' : 'info'">
              {{ row.status === 'active' ? '正常' : '已注销' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="280" fixed="right">
          <template #default="{ row }">
            <el-button
              v-if="row.role === 'user'"
              type="primary"
              link
              size="small"
              :disabled="row.id === currentUserId || row.status !== 'active'"
              @click="handleToggleRole(row, 'admin')"
            >
              授予管理权限
            </el-button>
            <el-button
              v-else
              type="warning"
              link
              size="small"
              :disabled="row.id === currentUserId"
              @click="handleToggleRole(row, 'user')"
            >
              收回管理权限
            </el-button>

            <el-button
              v-if="row.status === 'active'"
              type="danger"
              link
              size="small"
              :disabled="row.id === currentUserId"
              @click="handleToggleStatus(row, 'inactive')"
            >
              注销账号
            </el-button>
            <el-button
              v-else
              type="success"
              link
              size="small"
              @click="handleToggleStatus(row, 'active')"
            >
              恢复启用
            </el-button>

            <el-button type="info" link size="small" @click="handleResetPwd(row)">
              重置密码
            </el-button>
          </template>
        </el-table-column>
      </el-table>

      <div class="pagination">
        <el-pagination
          v-model:current-page="page"
          v-model:page-size="pageSize"
          :page-sizes="[10, 20, 50]"
          :total="total"
          layout="total, sizes, prev, pager, next"
          @size-change="loadUsers"
          @current-change="loadUsers"
        />
      </div>
    </el-card>

    <!-- 新增员工弹窗 -->
    <el-dialog v-model="createVisible" title="新增员工 / 人员账号" width="500px">
      <el-form ref="createFormRef" :model="createForm" :rules="createRules" label-width="95px">
        <el-form-item label="登录用户名" prop="username">
          <el-input v-model="createForm.username" placeholder="如 cs_wang（3-30位字母/数字/下划线）" />
        </el-form-item>
        <el-form-item label="姓名 / 岗位" prop="nickname">
          <el-input v-model="createForm.nickname" placeholder="如 王敏（售后客服）" />
        </el-form-item>
        <el-form-item label="初始密码" prop="password">
          <el-input v-model="createForm.password" type="password" show-password placeholder="至少 6 位" />
        </el-form-item>
        <el-form-item label="角色权限" prop="role">
          <el-radio-group v-model="createForm.role">
            <el-radio value="admin">管理员（运营 / 客服后台权限）</el-radio>
            <el-radio value="user">普通用户（前台商城权限）</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="手机号">
          <el-input v-model="createForm.phone" placeholder="选填" />
        </el-form-item>
        <el-form-item label="邮箱">
          <el-input v-model="createForm.email" placeholder="选填" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="createVisible = false">取消</el-button>
        <el-button type="primary" :loading="creating" @click="submitCreate">确认创建</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { useUserStore } from '@/stores/user'
import {
  createAdminUser,
  getAdminUsers,
  resetUserPassword,
  updateUserRole,
  updateUserStatus
} from '@/api/users'

const userStore = useUserStore()
const currentUserId = computed(() => userStore.userInfo?.id)

const loading = ref(false)
const users = ref([])
const total = ref(0)
const page = ref(1)
const pageSize = ref(20)
const stats = ref({ total: 0, admin_count: 0, user_count: 0, inactive_count: 0 })
const filters = reactive({ keyword: '', role: '', status: '' })

const createVisible = ref(false)
const creating = ref(false)
const createFormRef = ref(null)
const createForm = reactive({
  username: '',
  nickname: '',
  password: '',
  role: 'admin',
  phone: '',
  email: ''
})

const createRules = {
  username: [
    { required: true, message: '请输入登录用户名', trigger: 'blur' },
    { min: 3, max: 30, message: '长度 3-30 个字符', trigger: 'blur' }
  ],
  nickname: [{ required: true, message: '请输入姓名或岗位', trigger: 'blur' }],
  password: [
    { required: true, message: '请输入初始密码', trigger: 'blur' },
    { min: 6, message: '密码至少 6 位', trigger: 'blur' }
  ]
}

const loadUsers = async () => {
  loading.value = true
  try {
    const params = { page: page.value, page_size: pageSize.value }
    if (filters.keyword.trim()) params.keyword = filters.keyword.trim()
    if (filters.role) params.role = filters.role
    if (filters.status) params.status = filters.status
    const res = await getAdminUsers(params)
    users.value = res.list || []
    total.value = res.total || 0
    if (res.stats) stats.value = res.stats
  } finally {
    loading.value = false
  }
}

const handleSearch = () => {
  page.value = 1
  loadUsers()
}

const openCreateDialog = () => {
  Object.assign(createForm, { username: '', nickname: '', password: '', role: 'admin', phone: '', email: '' })
  createVisible.value = true
}

const submitCreate = async () => {
  if (!createFormRef.value) return
  await createFormRef.value.validate(async valid => {
    if (!valid) return
    creating.value = true
    try {
      await createAdminUser({
        username: createForm.username.trim(),
        nickname: createForm.nickname.trim(),
        password: createForm.password,
        role: createForm.role,
        phone: createForm.phone.trim() || null,
        email: createForm.email.trim() || null
      })
      ElMessage.success('员工账号创建成功')
      createVisible.value = false
      await loadUsers()
    } finally {
      creating.value = false
    }
  })
}

const handleToggleRole = async (row, targetRole) => {
  const label = targetRole === 'admin' ? '授予管理员权限' : '收回管理员权限（降级为普通用户）'
  await ElMessageBox.confirm(`确认对账号「${row.username}（${row.nickname || '-'}）」执行「${label}」吗？`, '权限变更确认', {
    type: 'warning'
  })
  await updateUserRole(row.id, targetRole)
  ElMessage.success('权限已更新')
  await loadUsers()
}

const handleToggleStatus = async (row, targetStatus) => {
  const isDeactivate = targetStatus === 'inactive'
  const msg = isDeactivate
    ? `确认注销（停用）账号「${row.username}」吗？注销后该账号将无法登录，现有登录态立即失效。`
    : `确认恢复启用账号「${row.username}」吗？`
  await ElMessageBox.confirm(msg, isDeactivate ? '注销账号确认' : '恢复启用确认', {
    type: isDeactivate ? 'error' : 'info'
  })
  await updateUserStatus(row.id, targetStatus)
  ElMessage.success(isDeactivate ? '账号已注销停用' : '账号已恢复启用')
  await loadUsers()
}

const handleResetPwd = async row => {
  const { value } = await ElMessageBox.prompt(`请输入「${row.username}」的新密码（至少 6 位）`, '重置密码', {
    inputType: 'password',
    inputPattern: /^.{6,64}$/,
    inputErrorMessage: '密码长度需在 6 到 64 位之间'
  })
  await resetUserPassword(row.id, value)
  ElMessage.success('密码重置成功')
}

onMounted(loadUsers)
</script>

<style scoped>
.staff-page {
  padding: 20px 24px;
  max-width: 1400px;
  margin: 0 auto;
}
.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}
.page-header h2 {
  margin: 0 0 4px 0;
  font-size: 20px;
  color: #1f2937;
}
.subtitle {
  font-size: 13px;
  color: #909399;
}
.stats-row {
  margin-bottom: 18px;
}
.filter-bar {
  display: flex;
  flex-wrap: wrap;
  gap: 12px;
  margin-bottom: 16px;
}
.uname {
  font-weight: 600;
  color: #1f2937;
}
.pagination {
  margin-top: 18px;
  display: flex;
  justify-content: flex-end;
}
</style>
