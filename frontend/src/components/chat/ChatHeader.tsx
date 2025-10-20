// src/components/chat/ChatHeader.tsx
'use client'

import React from 'react'
import { User } from 'firebase/auth'
import { FiMenu, FiPlus, FiLogOut, FiMoon, FiSun } from 'react-icons/fi'
import { useTheme } from 'next-themes'

interface ChatHeaderProps {
  user: User | null
  onMenuClick: () => void
  onNewChat: () => void
  onSignOut: () => void
}

export default function ChatHeader({
  user,
  onMenuClick,
  onNewChat,
  onSignOut,
}: ChatHeaderProps) {
  const { theme, setTheme } = useTheme()

  return (
    <header className="flex items-center justify-between px-4 py-4 sm:px-6 bg-white dark:bg-secondary/50 border-b border-gray-200 dark:border-gray-700 shadow-sm">
      {/* Left: Menu & Logo */}
      <div className="flex items-center gap-3">
        <button
          onClick={onMenuClick}
          className="p-2 hover:bg-gray-100 dark:hover:bg-secondary rounded-lg transition-colors md:hidden"
          title="Toggle sessions"
        >
          <FiMenu size={20} />
        </button>
        <h1 className="text-lg sm:text-xl font-bold gradient-text">
          Dental AI Chat
        </h1>
      </div>

      {/* Right: Actions */}
      <div className="flex items-center gap-2 sm:gap-3">
        {/* Theme Toggle */}
        <button
          onClick={() => setTheme(theme === 'dark' ? 'light' : 'dark')}
          className="p-2 hover:bg-gray-100 dark:hover:bg-secondary rounded-lg transition-colors"
          title="Toggle theme"
        >
          {theme === 'dark' ? <FiSun size={20} /> : <FiMoon size={20} />}
        </button>

        {/* New Chat */}
        <button
          onClick={onNewChat}
          className="hidden sm:flex items-center gap-2 px-3 py-2 bg-primary text-white rounded-lg hover:bg-blue-600 transition-colors"
        >
          <FiPlus size={18} />
          <span>New Chat</span>
        </button>

        <button
          onClick={onNewChat}
          className="sm:hidden p-2 hover:bg-gray-100 dark:hover:bg-secondary rounded-lg transition-colors"
          title="New chat"
        >
          <FiPlus size={20} />
        </button>

        {/* User Email & Sign Out */}
        <div className="flex items-center gap-2">
          <span className="hidden sm:block text-sm text-gray-600 dark:text-gray-400 truncate max-w-[200px]">
            {user?.email}
          </span>
          <button
            onClick={onSignOut}
            className="p-2 hover:bg-red-100 dark:hover:bg-red-900/20 rounded-lg transition-colors text-red-600 dark:text-red-400"
            title="Sign out"
          >
            <FiLogOut size={20} />
          </button>
        </div>
      </div>
    </header>
  )
}
