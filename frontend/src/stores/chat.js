/**
 * 聊天状态管理
 */
import { defineStore } from 'pinia'
import { ref } from 'vue'

export const useChatStore = defineStore('chat', () => {
  // 状态
  const conversations = ref([])
  const currentConversationId = ref(null)
  const messages = ref([])
  const currentAgent = ref(null)

  // 操作
  function setConversations(list) {
    conversations.value = list
  }

  function setCurrentConversation(id) {
    currentConversationId.value = id
  }

  function setMessages(msgs) {
    messages.value = msgs
  }

  function addMessage(message) {
    messages.value.push(message)
  }

  function setCurrentAgent(agent) {
    currentAgent.value = agent
  }

  function clearMessages() {
    messages.value = []
  }

  return {
    conversations,
    currentConversationId,
    messages,
    currentAgent,
    setConversations,
    setCurrentConversation,
    setMessages,
    addMessage,
    setCurrentAgent,
    clearMessages
  }
})
