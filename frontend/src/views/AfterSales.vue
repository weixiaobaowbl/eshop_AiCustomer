<template>
  <div class="after-sales-container">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>{{ userStore.isAdmin ? '售后管理' : '我的售后' }}</span>
        </div>
      </template>

      <!-- 筛选栏 -->
      <div class="filter-bar">
        <el-radio-group v-model="typeFilter" @change="loadAfterSales" style="margin-right: 16px">
          <el-radio-button value="">全部类型</el-radio-button>
          <el-radio-button value="return_refund">退货退款</el-radio-button>
          <el-radio-button value="exchange">换货</el-radio-button>
        </el-radio-group>
        <el-radio-group v-model="statusFilter" @change="loadAfterSales">
          <el-radio-button value="">全部状态</el-radio-button>
          <el-radio-button value="pending">待处理</el-radio-button>
          <el-radio-button value="processing">处理中</el-radio-button>
          <el-radio-button value="approved">已通过</el-radio-button>
          <el-radio-button value="rejected">已拒绝</el-radio-button>
          <el-radio-button value="completed">已完成</el-radio-button>
          <el-radio-button value="cancelled">已取消</el-radio-button>
        </el-radio-group>
      </div>

      <!-- 空状态 -->
      <el-empty v-if="afterSales.length === 0" description="暂无售后记录" />

      <!-- 售后列表 -->
      <div v-else class="after-sales-list">
        <el-card
          v-for="item in afterSales"
          :key="item.id"
          class="after-sale-item"
          shadow="hover"
          @click="showDetail(item)"
        >
          <div class="as-header">
            <div class="as-info">
              <span class="as-no">售后单号：{{ item.after_sale_no }}</span>
              <span class="as-time">申请时间：{{ formatTime(item.applied_at) }}</span>
            </div>
            <div class="as-tags">
              <el-tag :type="getTypeTagType(item.type)" size="small">{{ item.type_label }}</el-tag>
              <el-tag :type="getStatusTagType(item.status)" size="large">{{ item.status_label }}</el-tag>
            </div>
          </div>

          <div class="as-content">
            <div class="as-detail">
              <span class="label">关联订单：</span>
              <span>{{ item.order_no }}</span>
            </div>
            <div class="as-detail">
              <span class="label">售后原因：</span>
              <span>{{ item.reason }}</span>
            </div>
            <div class="as-detail" v-if="item.refund_amount > 0">
              <span class="label">退款金额：</span>
              <span class="refund-amount">¥{{ item.refund_amount.toFixed(2) }}</span>
            </div>
            <div class="as-detail" v-if="item.admin_remark">
              <span class="label">处理备注：</span>
              <span>{{ item.admin_remark }}</span>
            </div>
          </div>

          <div class="as-actions" @click.stop>
            <el-button
              v-if="!userStore.isAdmin && item.status === 'pending'"
              size="small"
              type="danger"
              @click="handleCancel(item.id)"
            >
              取消申请
            </el-button>
            <el-button
              v-if="userStore.isAdmin && (item.status === 'pending' || item.status === 'processing')"
              size="small"
              type="success"
              @click="showProcessDialog(item)"
            >
              处理
            </el-button>
            <el-button
              v-if="userStore.isAdmin && item.status === 'approved'"
              size="small"
              type="primary"
              @click="handleComplete(item.id)"
            >
              确认完成
            </el-button>
          </div>
        </el-card>

        <!-- 分页 -->
        <el-pagination
          v-model:current-page="currentPage"
          v-model:page-size="pageSize"
          :total="total"
          :page-sizes="[10, 20, 50]"
          layout="total, sizes, prev, pager, next"
          @current-change="loadAfterSales"
          @size-change="loadAfterSales"
          class="pagination"
        />
      </div>
    </el-card>

    <!-- 详情对话框 -->
    <el-dialog v-model="detailVisible" title="售后详情" width="600px">
      <div v-if="currentDetail" class="detail-content">
        <el-descriptions :column="2" border>
          <el-descriptions-item label="售后单号" :span="2">{{ currentDetail.after_sale_no }}</el-descriptions-item>
          <el-descriptions-item label="售后类型">{{ currentDetail.type_label }}</el-descriptions-item>
          <el-descriptions-item label="状态">
            <el-tag :type="getStatusTagType(currentDetail.status)">{{ currentDetail.status_label }}</el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="关联订单">{{ currentDetail.order_no }}</el-descriptions-item>
          <el-descriptions-item label="退款金额">
            <span class="refund-amount" v-if="currentDetail.refund_amount > 0">¥{{ currentDetail.refund_amount.toFixed(2) }}</span>
            <span v-else>-</span>
          </el-descriptions-item>
          <el-descriptions-item label="售后原因" :span="2">{{ currentDetail.reason }}</el-descriptions-item>
          <el-descriptions-item label="详细描述" :span="2">{{ currentDetail.description || '-' }}</el-descriptions-item>
          <el-descriptions-item label="申请时间">{{ formatTime(currentDetail.applied_at) }}</el-descriptions-item>
          <el-descriptions-item label="处理时间">{{ currentDetail.processed_at ? formatTime(currentDetail.processed_at) : '-' }}</el-descriptions-item>
          <el-descriptions-item label="处理备注" :span="2">{{ currentDetail.admin_remark || '-' }}</el-descriptions-item>
        </el-descriptions>
      </div>
    </el-dialog>

    <!-- 处理对话框 -->
    <el-dialog v-model="processVisible" title="处理售后" width="500px">
      <el-form :model="processForm" label-width="100px">
        <el-form-item label="操作">
          <el-radio-group v-model="processForm.action">
            <el-radio value="approve">通过</el-radio>
            <el-radio value="reject">拒绝</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="备注">
          <el-input
            v-model="processForm.admin_remark"
            type="textarea"
            :rows="3"
            placeholder="请输入处理备注"
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="processVisible = false">取消</el-button>
        <el-button type="primary" @click="handleProcess">确认</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { getAfterSales, getAfterSaleDetail, cancelAfterSale, processAfterSale, completeAfterSale } from '@/api/afterSales'
import { useUserStore } from '@/stores/user'

const userStore = useUserStore()

const afterSales = ref([])
const typeFilter = ref('')
const statusFilter = ref('')
const currentPage = ref(1)
const pageSize = ref(10)
const total = ref(0)

const detailVisible = ref(false)
const currentDetail = ref(null)

const processVisible = ref(false)
const processForm = ref({ id: null, action: 'approve', admin_remark: '' })

// 加载售后列表
const loadAfterSales = async () => {
  try {
    const params = {
      page: currentPage.value,
      pageSize: pageSize.value
    }
    if (typeFilter.value) params.type = typeFilter.value
    if (statusFilter.value) params.status_filter = statusFilter.value

    const res = await getAfterSales(params)
    afterSales.value = res.list
    total.value = res.total
  } catch (error) {
    ElMessage.error('加载售后列表失败')
  }
}

// 查看详情
const showDetail = async (item) => {
  try {
    const res = await getAfterSaleDetail(item.id)
    currentDetail.value = res
    detailVisible.value = true
  } catch (error) {
    ElMessage.error('加载详情失败')
  }
}

// 取消申请
const handleCancel = async (id) => {
  try {
    await ElMessageBox.confirm('确定要取消此售后申请吗？', '提示', {
      type: 'warning'
    })
    await cancelAfterSale(id)
    ElMessage.success('已取消')
    loadAfterSales()
  } catch (error) {
    if (error !== 'cancel') ElMessage.error('取消失败')
  }
}

// 显示处理对话框
const showProcessDialog = (item) => {
  processForm.value = { id: item.id, action: 'approve', admin_remark: '' }
  processVisible.value = true
}

// 处理售后
const handleProcess = async () => {
  try {
    await processAfterSale(processForm.value.id, {
      action: processForm.value.action,
      admin_remark: processForm.value.admin_remark
    })
    ElMessage.success('处理成功')
    processVisible.value = false
    loadAfterSales()
  } catch (error) {
    ElMessage.error('处理失败')
  }
}

// 完成售后
const handleComplete = async (id) => {
  try {
    await ElMessageBox.confirm('确认此售后已完成？', '提示', { type: 'info' })
    await completeAfterSale(id)
    ElMessage.success('售后已完成')
    loadAfterSales()
  } catch (error) {
    if (error !== 'cancel') ElMessage.error('操作失败')
  }
}

// 格式化时间
const formatTime = (time) => {
  if (!time) return '-'
  return new Date(time).toLocaleString('zh-CN')
}

// 类型标签颜色
const getTypeTagType = (type) => {
  return type === 'return_refund' ? 'warning' : 'primary'
}

// 状态标签颜色
const getStatusTagType = (status) => {
  const map = {
    pending: 'warning',
    processing: '',
    approved: 'success',
    rejected: 'danger',
    completed: 'success',
    cancelled: 'info'
  }
  return map[status] || 'info'
}

onMounted(() => {
  loadAfterSales()
})
</script>

<style scoped>
.card-header {
  font-size: 18px;
  font-weight: 600;
}

.filter-bar {
  margin-bottom: 20px;
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.after-sales-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.after-sale-item {
  cursor: pointer;
  transition: all 0.3s;
}

.after-sale-item:hover {
  transform: translateX(4px);
}

.as-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.as-info {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.as-no {
  font-weight: 500;
  color: #303133;
}

.as-time {
  font-size: 12px;
  color: #909399;
}

.as-tags {
  display: flex;
  gap: 8px;
}

.as-content {
  background: #f5f7fa;
  padding: 12px;
  border-radius: 6px;
  margin-bottom: 12px;
}

.as-detail {
  font-size: 14px;
  margin-bottom: 6px;
}

.as-detail:last-child {
  margin-bottom: 0;
}

.as-detail .label {
  color: #909399;
}

.refund-amount {
  color: #f56c6c;
  font-weight: 600;
}

.as-actions {
  display: flex;
  justify-content: flex-end;
  gap: 8px;
}

.pagination {
  margin-top: 20px;
  display: flex;
  justify-content: center;
}

.detail-content {
  padding: 10px 0;
}
</style>
