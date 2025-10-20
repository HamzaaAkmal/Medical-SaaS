// src/types/index.ts

export interface AuthenticatedRequest extends Express.Request {
  userId?: string
  token?: string
  user?: {
    uid: string
    email?: string
  }
}

export interface ChatbotRequest {
  message: string
  sessionId: string
  userId: string
}

export interface ChatbotResponse {
  reply: string
  sessionId: string
  confidence?: number
  metadata?: Record<string, any>
}

export interface TokenRequest {
  userId: string
}

export interface TokenResponse {
  token: string
  expiresIn: number
}

export interface ChatSession {
  id: string
  userId: string
  title?: string
  createdAt: Date
  updatedAt: Date
  messageCount: number
}

export interface ChatMessageDto {
  id: string
  sender: 'user' | 'bot'
  content: string
  timestamp: Date
  sessionId: string
}

export interface ErrorResponse {
  error: string
  code: string
  timestamp: Date
  path: string
  requestId: string
}
