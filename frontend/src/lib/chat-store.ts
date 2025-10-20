// src/lib/chat-store.ts
import { create } from 'zustand'

export interface ChatMessage {
  id: string
  sender: 'user' | 'bot'
  content: string
  timestamp: Date
  sessionId: string
}

interface ChatStore {
  messages: ChatMessage[]
  loading: boolean
  sessionId: string | null
  addMessage: (message: ChatMessage) => void
  setMessages: (messages: ChatMessage[]) => void
  setLoading: (loading: boolean) => void
  setSessionId: (sessionId: string) => void
  clearChat: () => void
}

export const useChatStore = create<ChatStore>((set) => ({
  messages: [],
  loading: false,
  sessionId: null,
  addMessage: (message) =>
    set((state) => ({
      messages: [...state.messages, message],
    })),
  setMessages: (messages) => set({ messages }),
  setLoading: (loading) => set({ loading }),
  setSessionId: (sessionId) => set({ sessionId }),
  clearChat: () => set({ messages: [], sessionId: null }),
}))
