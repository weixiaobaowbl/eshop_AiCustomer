<template>
  <el-dialog
    :model-value="visible"
    :title="`配置 ${agent?.name || 'Agent'}`"
    width="640px"
    @close="$emit('update:visible', false)"
  >
    <el-form :model="form" label-width="110px">
      <el-form-item label="显示名称">
        <el-input v-model="form.name" maxlength="60" />
      </el-form-item>

      <el-form-item label="启用状态">
        <el-switch v-model="form.enabled" active-text="启用" inactive-text="维护停用" />
      </el-form-item>

      <el-form-item label="角色描述">
        <el-input v-model="form.description" type="textarea" :rows="2" maxlength="300" />
      </el-form-item>

      <el-form-item v-if="agent?.type !== 'analysis'" label="绑定知识库">
        <el-select v-model="form.knowledge_base_id" clearable placeholder="不绑定知识库" style="width: 100%">
          <el-option
            v-for="kb in knowledgeBases"
            :key="kb.id"
            :label="`${kb.name} (${kb.id})`"
            :value="kb.id"
          />
        </el-select>
      </el-form-item>

      <el-form-item label="可用工具">
        <el-checkbox-group v-model="form.tools">
          <el-checkbox
            v-for="tool in allTools"
            :key="tool.name"
            :label="tool.name"
            :value="tool.name"
          >
            {{ tool.name }}
          </el-checkbox>
        </el-checkbox-group>
      </el-form-item>

      <el-row :gutter="16">
        <el-col :span="12">
          <el-form-item label="温度">
            <el-slider v-model="form.temperature" :min="0" :max="1.5" :step="0.1" show-input />
          </el-form-item>
        </el-col>
        <el-col :span="12">
          <el-form-item label="最大 Token">
            <el-input-number v-model="form.max_tokens" :min="128" :max="4096" :step="128" style="width: 100%" />
          </el-form-item>
        </el-col>
      </el-row>

      <el-row v-if="agent?.type !== 'analysis'" :gutter="16">
        <el-col :span="12">
          <el-form-item label="检索 Top-K">
            <el-input-number v-model="form.top_k" :min="1" :max="10" style="width: 100%" />
          </el-form-item>
        </el-col>
        <el-col :span="12">
          <el-form-item label="相似度阈值">
            <el-input-number v-model="form.threshold" :min="0" :max="1" :step="0.05" :precision="2" style="width: 100%" />
          </el-form-item>
        </el-col>
      </el-row>

      <el-form-item label="系统提示词">
        <el-input
          v-model="form.system_prompt"
          type="textarea"
          :rows="4"
          maxlength="2000"
          show-word-limit
        />
      </el-form-item>
    </el-form>

    <template #footer>
      <el-button @click="$emit('update:visible', false)">取消</el-button>
      <el-button type="primary" :loading="saving" @click="handleSave">保存并实时生效</el-button>
    </template>
  </el-dialog>
</template>

<script setup>
import { reactive, ref, watch } from 'vue'
import { ElMessage } from 'element-plus'
import { updateAgentConfig } from '@/api/agents'

const props = defineProps({
  visible: Boolean,
  agent: { type: Object, default: null },
  knowledgeBases: { type: Array, default: () => [] },
  allTools: { type: Array, default: () => [] }
})

const emit = defineEmits(['update:visible', 'saved'])
const saving = ref(false)

const form = reactive({
  name: '',
  description: '',
  enabled: true,
  knowledge_base_id: '',
  tools: [],
  temperature: 0.3,
  max_tokens: 1024,
  top_k: 3,
  threshold: 0.28,
  system_prompt: ''
})

watch(
  () => props.agent,
  val => {
    if (!val) return
    form.name = val.name || ''
    form.description = val.description || ''
    form.enabled = val.enabled !== false
    form.knowledge_base_id = val.knowledge_base_id || ''
    form.tools = [...(val.tools || [])]
    form.temperature = val.temperature ?? 0.3
    form.max_tokens = val.max_tokens ?? 1024
    form.top_k = val.top_k ?? 3
    form.threshold = val.threshold ?? 0.28
    form.system_prompt = val.system_prompt || ''
  },
  { immediate: true }
)

const handleSave = async () => {
  if (!props.agent) return
  saving.value = true
  try {
    await updateAgentConfig(props.agent.type, { ...form })
    ElMessage.success('Agent 配置已实时生效')
    emit('saved')
    emit('update:visible', false)
  } finally {
    saving.value = false
  }
}
</script>
