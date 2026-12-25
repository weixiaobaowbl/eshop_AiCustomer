<template>
  <div class="table-wrapper">
    <el-table :data="paginatedRows" border stripe size="small" max-height="320" style="width: 100%">
      <el-table-column
        v-for="col in resolvedColumns"
        :key="col"
        :prop="col"
        :label="col"
        sortable
        show-overflow-tooltip
        min-width="110"
      />
    </el-table>
    <div class="table-footer" v-if="data.length > pageSize">
      <el-pagination
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        :total="data.length"
        :page-sizes="[10, 20, 50]"
        layout="total, sizes, prev, pager, next"
        size="small"
      />
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'

const props = defineProps({
  data: {
    type: Array,
    required: true
  },
  columns: {
    type: Array,
    default: () => []
  }
})

const currentPage = ref(1)
const pageSize = ref(10)

const resolvedColumns = computed(() => {
  if (props.columns.length) return props.columns
  return props.data.length ? Object.keys(props.data[0]) : []
})

const paginatedRows = computed(() => {
  const start = (currentPage.value - 1) * pageSize.value
  return props.data.slice(start, start + pageSize.value)
})
</script>

<style scoped>
.table-wrapper {
  margin-top: 12px;
  background: #fff;
  border-radius: 8px;
  overflow: hidden;
}
.table-footer {
  display: flex;
  justify-content: flex-end;
  padding: 8px 12px;
  border: 1px solid #ebeef5;
  border-top: none;
}
</style>
