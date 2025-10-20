// src/components/chat/ChatArea.tsx
'use client'

import React, { useEffect, useRef } from 'react'
import { ChatMessage } from '@/lib/chat-store'

interface ChatAreaProps {
  messages: ChatMessage[]
  loading: boolean
}

export default function ChatArea({ messages, loading }: ChatAreaProps) {
  const endRef = useRef<HTMLDivElement>(null)

  useEffect(() => {
    endRef.current?.scrollIntoView({ behavior: 'smooth' })
  }, [messages])

  return (
    <div className="flex-1 overflow-y-auto chat-container px-4 py-6 sm:px-6">
      {messages.length === 0 ? (
        <div className="flex flex-col items-center justify-center h-full text-center">
          <div className="mb-4 text-5xl">👋</div>
          <h2 className="text-2xl font-bold text-secondary dark:text-light mb-2">
            Welcome to Dental AI
          </h2>
          <p className="text-gray-600 dark:text-gray-400 max-w-md">
            Chat with our AI assistant to schedule appointments, ask questions about dental services, or get information about your next visit.
          </p>
        </div>
      ) : (
        <div className="space-y-4 max-w-4xl mx-auto">
          {messages.map((message) => (
            <div
              key={message.id}
              className={`flex ${
                message.sender === 'user' ? 'justify-end' : 'justify-start'
              }`}
            >
              <div
                className={`max-w-xs sm:max-w-md md:max-w-lg px-4 py-3 rounded-lg ${
                  message.sender === 'user'
                    ? 'bg-primary text-white rounded-br-none'
                    : 'bg-gray-200 dark:bg-gray-700 text-secondary dark:text-light rounded-bl-none'
                }`}
              >
                <p className="text-sm sm:text-base break-words">{message.content}</p>
                <span className="text-xs opacity-70 mt-1 block">
                  {message.timestamp.toLocaleTimeString([], {
                    hour: '2-digit',
                    minute: '2-digit',
                  })}
                </span>
              </div>
            </div>
          ))}
          {loading && (
            <div className="flex justify-start">
              <div className="bg-gray-200 dark:bg-gray-700 px-4 py-3 rounded-lg">
                <div className="flex gap-2">
                  <div className="w-2 h-2 bg-gray-400 rounded-full animate-bounce"></div>
                  <div className="w-2 h-2 bg-gray-400 rounded-full animate-bounce delay-100"></div>
                  <div className="w-2 h-2 bg-gray-400 rounded-full animate-bounce delay-200"></div>
                </div>
              </div>
            </div>
          )}
        </div>
      )}
      <div ref={endRef} />
    </div>
  )
}
