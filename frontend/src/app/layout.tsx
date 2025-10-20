// src/app/layout.tsx
'use client'

import React, { useEffect } from 'react'
import type { Metadata } from 'next'
import '@/globals.css'
import { ThemeProvider } from 'next-themes'
import { onAuthStateChanged } from 'firebase/auth'
import { auth } from '@/lib/firebase'
import { useAuthStore } from '@/lib/auth-store'

// export const metadata: Metadata = {
//   title: 'Dental SaaS AI Chatbot',
//   description: 'AI-powered appointment scheduling for dental practices',
//   viewport: 'width=device-width, initial-scale=1, maximum-scale=1',
// }

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  const setUser = useAuthStore((state) => state.setUser)
  const setLoading = useAuthStore((state) => state.setLoading)

  useEffect(() => {
    const unsubscribe = onAuthStateChanged(auth, async (user) => {
      setUser(user)
      if (user) {
        const token = await user.getIdToken()
        localStorage.setItem('firebaseToken', token)
      } else {
        localStorage.removeItem('firebaseToken')
      }
      setLoading(false)
    })

    return () => unsubscribe()
  }, [setUser, setLoading])

  return (
    <html lang="en" suppressHydrationWarning>
      <head />
      <body className="bg-light dark:bg-dark text-secondary dark:text-light transition-colors">
        <ThemeProvider attribute="class" defaultTheme="light" enableSystem>
          <div className="min-h-screen flex flex-col">
            {children}
          </div>
        </ThemeProvider>
      </body>
    </html>
  )
}
