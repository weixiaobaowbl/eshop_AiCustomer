<template>
  <div class="chart-wrapper">
    <div ref="chartRef" class="chart-canvas" />
  </div>
</template>

<script setup>
import { ref, watch, onMounted, onBeforeUnmount, nextTick } from 'vue'
import * as echarts from 'echarts'

const props = defineProps({
  chart: {
    type: Object,
    required: true
  }
})

const chartRef = ref(null)
let instance = null

const renderChart = async () => {
  await nextTick()
  if (!chartRef.value || !props.chart?.option) return

  if (!instance) {
    instance = echarts.init(chartRef.value)
  }
  const option = typeof props.chart.option === 'string'
    ? JSON.parse(props.chart.option)
    : props.chart.option
  instance.setOption(option, true)
}

const handleResize = () => {
  instance?.resize()
}

watch(() => props.chart, renderChart, { deep: true })

onMounted(() => {
  renderChart()
  window.addEventListener('resize', handleResize)
})

onBeforeUnmount(() => {
  window.removeEventListener('resize', handleResize)
  instance?.dispose()
  instance = null
})
</script>

<style scoped>
.chart-wrapper {
  margin-top: 12px;
  padding: 14px;
  background: #fff;
  border: 1px solid #ebeef5;
  border-radius: 8px;
}
.chart-canvas {
  width: 100%;
  height: 360px;
}
</style>
