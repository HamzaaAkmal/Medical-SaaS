// src/components/chat/ChatPage.tsx
'use client'

import React, { useEffect, useRef, useState } from 'react'
import { signOut } from 'firebase/auth'
import { auth, db } from '@/lib/firebase'
import { useAuthStore } from '@/lib/auth-store'
import { useChatStore } from '@/lib/chat-store'
import { apiClient } from '@/lib/api-client'
import ChatHeader from './ChatHeader'
import ChatArea from './ChatArea'
import ChatInput from './ChatInput'
import SessionsList from './SessionsList'
import toast from 'react-hot-toast'
import { v4 as uuidv4 } from 'uuid'

export default function ChatPage() {
  const user = useAuthStore((state) => state.user)
  const messages = useChatStore((state) => state.messages)
  const addMessage = useChatStore((state) => state.addMessage)
  const setLoading = useChatStore((state) => state.setLoading)
  const loading = useChatStore((state) => state.loading)
  const sessionId = useChatStore((state) => state.sessionId)
  const setSessionId = useChatStore((state) => state.setSessionId)
  const [showSessions, setShowSessions] = useState(false)

  const handleSendMessage = async (content: string) => {
    if (!content.trim() || !user) return

    // Create session if doesn't exist
    if (!sessionId) {
      const newSessionId = uuidv4()
      setSessionId(newSessionId)
    }

    // Add user message
    const userMessage = {
      id: uuidv4(),
      sender: 'user' as const,
      content,
      timestamp: new Date(),
      sessionId: sessionId || uuidv4(),
    }

    addMessage(userMessage)

    setLoading(true)
    try {
      const response = await apiClient.chatbotRespond(
        content,
        sessionId || uuidv4(),
        user.uid
      )

      const botMessage = {
        id: uuidv4(),
        sender: 'bot' as const,
        content: response.reply || 'Sorry, I could not process your request.',
        timestamp: new Date(),
        sessionId: sessionId || uuidv4(),
      }

      addMessage(botMessage)
    } catch (error: any) {
      toast.error('Failed to get response from chatbot')
      console.error(error)
    } finally {
      setLoading(false)
    }
  }

  const handleNewChat = () => {
    useChatStore.setState({ messages: [], sessionId: null })
    setShowSessions(false)
  }

  const handleSignOut = async () => {
    try {
      await signOut(auth)
      useChatStore.setState({ messages: [], sessionId: null })
      toast.success('Signed out successfully')
    } catch (error) {
      toast.error('Failed to sign out')
    }
  }

  return (
    <div className="flex flex-col md:flex-row h-screen bg-light dark:bg-dark overflow-hidden">
      {/* Sessions Panel - Mobile: Overlay, Desktop: Sidebar */}
      {showSessions && (
        <div className="md:hidden fixed inset-0 bg-black/50 z-40" onClick={() => setShowSessions(false)} />
      )}
      
      <div
        className={`
          fixed md:static md:w-64 h-screen md:h-auto
          bg-white dark:bg-secondary/50 border-r border-gray-200 dark:border-gray-700
          transition-transform duration-300 z-50 md:z-auto
          ${showSessions ? 'translate-x-0' : '-translate-x-full md:translate-x-0'}
          overflow-y-auto flex flex-col
        `}
      >
        <SessionsList onSelectSession={() => setShowSessions(false)} />
      </div>

      {/* Main Chat Area */}
      <div className="flex-1 flex flex-col overflow-hidden w-full">
        <ChatHeader
          user={user}
          onMenuClick={() => setShowSessions(!showSessions)}
          onNewChat={handleNewChat}
          onSignOut={handleSignOut}
        />

        <ChatArea messages={messages} loading={loading} />

        <ChatInput
          onSendMessage={handleSendMessage}
          isLoading={loading}
        />
      </div>
    </div>
  )
}
