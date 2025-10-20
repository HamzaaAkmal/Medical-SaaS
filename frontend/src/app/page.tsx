// src/app/page.tsx
'use client'

import React, { useEffect } from 'react'
import { useRouter } from 'next/navigation'
import { useAuthStore } from '@/lib/auth-store'
import LoginPage from '@/components/auth/LoginPage'
import ChatPage from '@/components/chat/ChatPage'

export default function Home() {
  const user = useAuthStore((state) => state.user)
  const loading = useAuthStore((state) => state.loading)
  const router = useRouter()

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-light dark:bg-dark">
        <div className="text-center">
          <div className="inline-block animate-spin rounded-full h-12 w-12 border-b-2 border-primary"></div>
          <p className="mt-4 text-secondary dark:text-light">Loading...</p>
        </div>
      </div>
    )
  }

  return user ? <ChatPage /> : <LoginPage />
}
