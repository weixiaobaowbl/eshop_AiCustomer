<template>
  <div class="home-dashboard">
    <div class="welcome-section">
      <h2>欢迎回来，{{ userStore.userInfo?.nickname || userStore.userInfo?.username }}！</h2>
      <p>
        {{
          userStore.isAdmin
            ? '智途车影车载电器运营管理中心 · 支持商品/订单/售后管理、多 Agent 智能客服与数据分析'
            : '欢迎选购智途车影行车记录仪及原装配件，随时体验售前/售后/技术支持多 Agent 智能客服'
        }}
      </p>
    </div>

    <!-- 管理员视图：统计卡片 + 后台快捷入口 -->
    <template v-if="userStore.isAdmin">
      <el-row :gutter="20" class="stats-cards">
        <el-col :xs="12" :sm="6" v-for="card in statCards" :key="card.label">
          <el-card shadow="hover" class="stat-card">
            <div class="stat-content">
              <el-icon :size="38" :color="card.color"><component :is="card.icon" /></el-icon>
              <div class="stat-info">
                <div class="stat-number">{{ statistics[card.key] }}</div>
                <div class="stat-label">{{ card.label }}</div>
              </div>
            </div>
          </el-card>
        </el-col>
      </el-row>

      <el-row :gutter="20" class="quick-access">
        <el-col :xs="24" :md="6">
          <el-card shadow="hover" class="access-card">
            <template #header><span class="card-title">智能客服工作台</span></template>
            <p>支持售前/售后/技术多 Agent 切换、消息队列与知识库出处溯源，对话自动落库</p>
            <el-button type="primary" @click="$router.push('/chat')">
              进入客服 <el-icon><ArrowRight /></el-icon>
            </el-button>
          </el-card>
        </el-col>
        <el-col :xs="24" :md="6">
          <el-card shadow="hover" class="access-card">
            <template #header><span class="card-title">数据分析 Agent</span></template>
            <p>自然语言转只读 SQL、销售趋势与相关性分析、自动生成 ECharts 图表与运营报告</p>
            <el-button type="success" @click="$router.push('/analysis')">
              进入分析 <el-icon><ArrowRight /></el-icon>
            </el-button>
          </el-card>
        </el-col>
        <el-col :xs="24" :md="6">
          <el-card shadow="hover" class="access-card">
            <template #header><span class="card-title">Agent 与知识库配置</span></template>
            <p>统一管理 4 大专业 Agent 参数、工具权限、RAG 知识库文档与向量索引</p>
            <el-button type="warning" @click="$router.push('/agents')">
              前往配置 <el-icon><ArrowRight /></el-icon>
            </el-button>
          </el-card>
        </el-col>
        <el-col :xs="24" :md="6">
          <el-card shadow="hover" class="access-card">
            <template #header><span class="card-title">人员权限管理</span></template>
            <p>创建企业运营与客服员工账号、授予/回收管理员权限或一键注销离职账号</p>
            <el-button type="info" @click="$router.push('/staff-permissions')">
              管理权限 <el-icon><ArrowRight /></el-icon>
            </el-button>
          </el-card>
        </el-col>
      </el-row>
    </template>

    <!-- 普通用户视图：买家快捷入口 -->
    <template v-else>
      <el-row :gutter="20" class="quick-access">
        <el-col :xs="24" :md="8">
          <el-card shadow="hover" class="access-card">
            <template #header><span class="card-title">智能客服</span></template>
            <p>体验多 Agent 协作：售前选购对比、实时订单物流查询、售后申请与故障排查（附出处引用）</p>
            <el-button type="primary" @click="$router.push('/chat')">
              开始对话 <el-icon><ArrowRight /></el-icon>
            </el-button>
          </el-card>
        </el-col>
        <el-col :xs="24" :md="8">
          <el-card shadow="hover" class="access-card">
            <template #header><span class="card-title">商品浏览</span></template>
            <p>浏览 4K 迷你记录仪、10 寸流媒体后视镜、网约车多镜头全景机与原装配件</p>
            <el-button type="success" @click="$router.push('/products')">
              逛逛商城 <el-icon><ArrowRight /></el-icon>
            </el-button>
          </el-card>
        </el-col>
        <el-col :xs="24" :md="8">
          <el-card shadow="hover" class="access-card">
            <template #header><span class="card-title">我的订单与售后</span></template>
            <p>查看个人订单进度、快递物流节点，或在线发起退货退款与换新申请</p>
            <el-button type="info" @click="$router.push('/orders')">
              查看订单 <el-icon><ArrowRight /></el-icon>
            </el-button>
          </el-card>
        </el-col>
      </el-row>
    </template>
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { useUserStore } from '@/stores/user'
import { getStatistics } from '@/api/dashboard'

const userStore = useUserStore()
const statistics = ref({ product_count: 0, order_count: 0, user_count: 0, agent_count: 4 })

const statCards = [
  { key: 'product_count', label: '在售商品数', color: '#409EFF', icon: 'GoodsFilled' },
  { key: 'order_count', label: '累计订单数', color: '#67C23A', icon: 'Document' },
  { key: 'user_count', label: '平台账号数', color: '#E6A23C', icon: 'User' },
  { key: 'agent_count', label: '专业 Agent 数', color: '#F56C6C', icon: 'ChatDotRound' }
]

onMounted(async () => {
  if (userStore.isAdmin) {
    try {
      statistics.value = await getStatistics()
    } catch (error) {
      console.error('加载统计数据失败', error)
    }
  }
})
</script>

<style scoped>
.home-dashboard {
  padding: 24px;
}
.welcome-section {
  margin-bottom: 24px;
}
.welcome-section h2 {
  margin: 0 0 8px 0;
  font-size: 24px;
  color: #303133;
  font-weight: 600;
}
.welcome-section p {
  margin: 0;
  color: #909399;
  font-size: 14px;
}
.stats-cards {
  margin-bottom: 24px;
}
.stat-content {
  display: flex;
  align-items: center;
  gap: 16px;
}
.stat-number {
  font-size: 28px;
  font-weight: 600;
  color: #303133;
  line-height: 1;
  margin-bottom: 8px;
}
.stat-label {
  font-size: 14px;
  color: #909399;
}
.access-card {
  height: 100%;
  margin-bottom: 16px;
}
.card-title {
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}
.access-card p {
  color: #606266;
  font-size: 14px;
  line-height: 1.6;
  min-height: 66px;
  margin-bottom: 16px;
}
</style>
