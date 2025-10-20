// src/components/chat/SessionsList.tsx
'use client'

import React, { useState, useEffect } from 'react'
import { useChatStore } from '@/lib/chat-store'
import { useAuthStore } from '@/lib/auth-store'
import { FiTrash2, FiClock } from 'react-icons/fi'

interface SessionsListProps {
  onSelectSession: () => void
}

export default function SessionsList({ onSelectSession }: SessionsListProps) {
  const [sessions, setSessions] = useState<any[]>([])
  const [loading, setLoading] = useState(false)
  const currentSessionId = useChatStore((state) => state.sessionId)
  const user = useAuthStore((state) => state.user)

  useEffect(() => {
    if (!user) return

    setLoading(true)
    // TODO: Fetch sessions from API
    // For now, we'll show placeholder
    setSessions([])
    setLoading(false)
  }, [user])

  const handleSelectSession = (sessionId: string) => {
    useChatStore.setState({ sessionId })
    onSelectSession()
  }

  const handleDeleteSession = (e: React.MouseEvent, sessionId: string) => {
    e.stopPropagation()
    // TODO: Delete session via API
    setSessions(sessions.filter((s) => s.id !== sessionId))
  }

  return (
    <div className="flex flex-col h-full bg-white dark:bg-secondary/50 border-r border-gray-200 dark:border-gray-700">
      {/* Header */}
      <div className="p-4 border-b border-gray-200 dark:border-gray-700">
        <h3 className="font-semibold text-secondary dark:text-light">
          Chat History
        </h3>
      </div>

      {/* Sessions List */}
      <div className="flex-1 overflow-y-auto">
        {loading ? (
          <div className="p-4 text-center text-gray-500 dark:text-gray-400">
            Loading...
          </div>
        ) : sessions.length === 0 ? (
          <div className="p-4 text-center text-gray-500 dark:text-gray-400 text-sm">
            No chat history yet. Start a new conversation!
          </div>
        ) : (
          <div className="space-y-2 p-4">
            {sessions.map((session) => (
              <div
                key={session.id}
                onClick={() => handleSelectSession(session.id)}
                className={`p-3 rounded-lg cursor-pointer transition-colors group ${
                  currentSessionId === session.id
                    ? 'bg-primary text-white'
                    : 'hover:bg-gray-100 dark:hover:bg-secondary text-secondary dark:text-light'
                }`}
              >
                <div className="flex items-start justify-between gap-2">
                  <div className="flex-1 min-w-0">
                    <p className="font-medium truncate text-sm">
                      {session.title || 'New Chat'}
                    </p>
                    <div className="flex items-center gap-1 text-xs opacity-70 mt-1">
                      <FiClock size={12} />
                      {new Date(session.createdAt).toLocaleDateString()}
                    </div>
                  </div>
                  <button
                    onClick={(e) => handleDeleteSession(e, session.id)}
                    className="opacity-0 group-hover:opacity-100 transition-opacity p-1 hover:bg-red-500/20 rounded"
                  >
                    <FiTrash2 size={16} />
                  </button>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>

      {/* Footer */}
      <div className="p-4 border-t border-gray-200 dark:border-gray-700 text-xs text-gray-500 dark:text-gray-400">
        <p>Your conversations are securely stored.</p>
      </div>
    </div>
  )
}
