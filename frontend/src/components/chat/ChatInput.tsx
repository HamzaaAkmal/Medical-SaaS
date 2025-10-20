// src/components/chat/ChatInput.tsx
'use client'

import React, { useState } from 'react'
import { FiSend } from 'react-icons/fi'

interface ChatInputProps {
  onSendMessage: (message: string) => void
  isLoading: boolean
}

export default function ChatInput({ onSendMessage, isLoading }: ChatInputProps) {
  const [input, setInput] = useState('')

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    if (input.trim() && !isLoading) {
      onSendMessage(input.trim())
      setInput('')
    }
  }

  return (
    <form
      onSubmit={handleSubmit}
      className="px-4 py-4 sm:px-6 border-t border-gray-200 dark:border-gray-700 bg-white dark:bg-secondary/50"
    >
      <div className="max-w-4xl mx-auto flex gap-2 sm:gap-3">
        <input
          type="text"
          value={input}
          onChange={(e) => setInput(e.target.value)}
          placeholder="Ask me anything... (appointments, services, etc.)"
          disabled={isLoading}
          className="input-base flex-1 text-sm sm:text-base"
        />
        <button
          type="submit"
          disabled={isLoading || !input.trim()}
          className="btn-primary px-4 py-3 flex items-center gap-2 whitespace-nowrap"
        >
          <FiSend size={18} />
          <span className="hidden sm:inline">Send</span>
        </button>
      </div>
      <p className="text-xs text-gray-500 dark:text-gray-400 mt-2 text-center">
        Powered by AI • HIPAA Compliant
      </p>
    </form>
  )
}
