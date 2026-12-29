<template>
  <div class="login-page">
    <div class="bg-orb orb-1"></div>
    <div class="bg-orb orb-2"></div>

    <div class="login-shell">
      <!-- 左侧品牌展示区 -->
      <section class="brand-panel">
        <div class="brand-logo">
          <div class="logo-icon">
            <el-icon :size="26" color="#fff"><Service /></el-icon>
          </div>
          <div>
            <div class="logo-name">智途车影</div>
            <div class="logo-sub">ZhiTu Car Electronics</div>
          </div>
        </div>

        <h1 class="hero-title">全栈电商运营与<br />多 Agent 智能客服平台</h1>
        <p class="hero-desc">
          集车载行车记录仪在线商城、订单与售后履约、多智能体 RAG 客服协作、Text-to-SQL 数据洞察与 AEM 自动化评测闭环于一体。
        </p>

        <div class="feature-list">
          <div class="feature-item">
            <el-icon class="f-icon"><ChatDotRound /></el-icon>
            <div>
              <div class="f-title">售前 / 售后 / 技术多 Agent 协同</div>
              <div class="f-sub">知识库出处溯源、消息队列调度与实时业务工具调用</div>
            </div>
          </div>
          <div class="feature-item">
            <el-icon class="f-icon"><PieChart /></el-icon>
            <div>
              <div class="f-title">数据分析 Agent 自动洞察</div>
              <div class="f-sub">自然语言转只读 SQL、趋势相关性统计与 ECharts 可视化</div>
            </div>
          </div>
          <div class="feature-item">
            <el-icon class="f-icon"><Checked /></el-icon>
            <div>
              <div class="f-title">联动 AEM 自动化评测中台</div>
              <div class="f-sub">全链路 Trace 采集、满意度反馈闭环与 7 维质量打分</div>
            </div>
          </div>
        </div>
      </section>

      <!-- 右侧登录表单区 -->
      <section class="form-panel">
        <div class="form-head">
          <h2>欢迎登录</h2>
          <p>请输入账号与密码进入智途车影平台</p>
        </div>

        <el-form
          ref="loginFormRef"
          :model="loginForm"
          :rules="loginRules"
          label-width="0"
          class="login-form"
        >
          <el-form-item prop="username">
            <el-input
              v-model="loginForm.username"
              placeholder="请输入用户名"
              :prefix-icon="User"
              size="large"
              clearable
            />
          </el-form-item>

          <el-form-item prop="password">
            <el-input
              v-model="loginForm.password"
              type="password"
              placeholder="请输入密码"
              :prefix-icon="Lock"
              size="large"
              show-password
              @keyup.enter="handleLogin"
            />
          </el-form-item>

          <el-form-item>
            <el-button
              type="primary"
              size="large"
              class="login-button"
              :loading="loading"
              @click="handleLogin"
            >
              {{ loading ? '登录中...' : '立即登录' }}
            </el-button>
          </el-form-item>
        </el-form>

        <!-- 一键填入演示账户 -->
        <div class="demo-accounts">
          <div class="demo-title">快捷演示账户（点击一键填入）：</div>
          <div class="demo-grid">
            <div class="demo-card" @click="fillAccount('admin', 'admin123')">
              <div class="demo-role">
                <el-tag size="small" type="danger">管理员</el-tag>
                <span class="demo-user">admin</span>
              </div>
              <div class="demo-pwd">密码：admin123</div>
            </div>

            <div class="demo-card" @click="fillAccount('user1', '123456')">
              <div class="demo-role">
                <el-tag size="small" type="success">普通用户</el-tag>
                <span class="demo-user">user1</span>
              </div>
              <div class="demo-pwd">密码：123456</div>
            </div>

            <div class="demo-card" @click="fillAccount('ops_lead', 'staff123')">
              <div class="demo-role">
                <el-tag size="small" type="warning">运营主管</el-tag>
                <span class="demo-user">ops_lead</span>
              </div>
              <div class="demo-pwd">密码：staff123</div>
            </div>
          </div>
        </div>

        <div class="register-row">
          还没有买家账户？
          <el-link type="primary" @click="$router.push('/register')">立即注册</el-link>
        </div>
      </section>
    </div>
  </div>
</template>

<script setup>
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { Lock, User } from '@element-plus/icons-vue'
import { login } from '@/api/auth'
import { useUserStore } from '@/stores/user'

const router = useRouter()
const userStore = useUserStore()

const loginFormRef = ref(null)
const loading = ref(false)

const loginForm = reactive({
  username: '',
  password: ''
})

const loginRules = {
  username: [
    { required: true, message: '请输入用户名', trigger: 'blur' },
    { min: 3, max: 30, message: '用户名长度在 3 到 30 个字符', trigger: 'blur' }
  ],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' },
    { min: 6, message: '密码至少 6 位', trigger: 'blur' }
  ]
}

const fillAccount = (username, password) => {
  loginForm.username = username
  loginForm.password = password
  ElMessage.info(`已填入演示账号：${username}`)
}

const handleLogin = async () => {
  if (!loginFormRef.value) return
  await loginFormRef.value.validate(async (valid) => {
    if (!valid) return

    loading.value = true
    try {
      const data = await login(loginForm.username.trim(), loginForm.password)
      userStore.setToken(data.token)
      userStore.setUserInfo(data.user)
      ElMessage.success('登录成功')
      router.push('/')
    } catch (error) {
      ElMessage.error(error.message || '登录失败，请检查用户名和密码')
    } finally {
      loading.value = false
    }
  })
}
</script>

<style scoped>
.login-page {
  position: relative;
  min-height: 100vh;
  display: flex;
  justify-content: center;
  align-items: center;
  padding: 24px;
  overflow: hidden;
  background: radial-gradient(circle at 15% 20%, #1e3a8a 0%, #0f172a 55%, #020617 100%);
}

.bg-orb {
  position: absolute;
  border-radius: 50%;
  filter: blur(80px);
  opacity: 0.35;
  pointer-events: none;
}

.orb-1 {
  width: 420px;
  height: 420px;
  background: #38bdf8;
  top: -120px;
  left: -80px;
}

.orb-2 {
  width: 380px;
  height: 380px;
  background: #6366f1;
  bottom: -100px;
  right: -80px;
}

.login-shell {
  position: relative;
  z-index: 2;
  width: 100%;
  max-width: 960px;
  display: grid;
  grid-template-columns: 1.08fr 0.92fr;
  background: #ffffff;
  border-radius: 18px;
  overflow: hidden;
  box-shadow: 0 24px 60px rgba(0, 0, 0, 0.38);
}

.brand-panel {
  padding: 44px 40px;
  color: #f8fafc;
  background: linear-gradient(155deg, #1d4ed8 0%, #1e293b 65%, #0f172a 100%);
  display: flex;
  flex-direction: column;
  justify-content: space-between;
}

.brand-logo {
  display: flex;
  align-items: center;
  gap: 12px;
}

.logo-icon {
  width: 46px;
  height: 46px;
  border-radius: 12px;
  background: rgba(56, 189, 248, 0.22);
  border: 1px solid rgba(125, 211, 252, 0.45);
  display: flex;
  align-items: center;
  justify-content: center;
}

.logo-name {
  font-size: 20px;
  font-weight: 700;
  letter-spacing: 0.5px;
}

.logo-sub {
  font-size: 12px;
  color: #93c5fd;
}

.hero-title {
  margin: 28px 0 14px;
  font-size: 28px;
  line-height: 1.35;
  font-weight: 700;
}

.hero-desc {
  margin: 0 0 28px;
  font-size: 14px;
  line-height: 1.7;
  color: #cbd5e1;
}

.feature-list {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.feature-item {
  display: flex;
  gap: 12px;
  align-items: flex-start;
  padding: 12px 14px;
  border-radius: 10px;
  background: rgba(255, 255, 255, 0.06);
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.f-icon {
  font-size: 20px;
  color: #38bdf8;
  margin-top: 2px;
}

.f-title {
  font-size: 14px;
  font-weight: 600;
  margin-bottom: 3px;
}

.f-sub {
  font-size: 12px;
  color: #94a3b8;
  line-height: 1.4;
}

.form-panel {
  padding: 44px 38px;
  display: flex;
  flex-direction: column;
  justify-content: center;
}

.form-head h2 {
  margin: 0 0 6px;
  font-size: 24px;
  color: #111827;
}

.form-head p {
  margin: 0 0 26px;
  font-size: 13px;
  color: #6b7280;
}

.login-form :deep(.el-input__wrapper) {
  border-radius: 10px;
  padding-top: 4px;
  padding-bottom: 4px;
}

.login-button {
  width: 100%;
  height: 44px;
  border-radius: 10px;
  font-size: 15px;
  font-weight: 600;
  margin-top: 6px;
  background: linear-gradient(135deg, #2563eb 0%, #3b82f6 100%);
  border: none;
}

.demo-accounts {
  margin-top: 14px;
  padding: 14px;
  background: #f8fafc;
  border: 1px solid #e2e8f0;
  border-radius: 10px;
}

.demo-title {
  font-size: 12px;
  font-weight: 600;
  color: #475569;
  margin-bottom: 10px;
}

.demo-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 8px;
}

.demo-card {
  padding: 8px 10px;
  background: #fff;
  border: 1px solid #e2e8f0;
  border-radius: 8px;
  cursor: pointer;
  transition: all 0.18s;
}

.demo-card:hover {
  border-color: #3b82f6;
  box-shadow: 0 2px 8px rgba(59, 130, 246, 0.16);
  transform: translateY(-1px);
}

.demo-role {
  display: flex;
  align-items: center;
  gap: 5px;
  margin-bottom: 4px;
}

.demo-user {
  font-size: 12px;
  font-weight: 600;
  color: #1f2937;
}

.demo-pwd {
  font-size: 11px;
  color: #64748b;
}

.register-row {
  margin-top: 20px;
  text-align: center;
  font-size: 13px;
  color: #6b7280;
}

@media (max-width: 820px) {
  .login-shell {
    grid-template-columns: 1fr;
    max-width: 460px;
  }
  .brand-panel {
    display: none;
  }
}
</style>
