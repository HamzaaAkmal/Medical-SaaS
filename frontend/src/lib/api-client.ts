// src/lib/api-client.ts
import axios, { AxiosInstance } from 'axios'

const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:3001'

class APIClient {
  private client: AxiosInstance

  constructor() {
    this.client = axios.create({
      baseURL: API_BASE_URL,
      timeout: 30000,
      headers: {
        'Content-Type': 'application/json',
      },
    })

    // Add interceptor for auth token
    this.client.interceptors.request.use(async (config) => {
      const token = localStorage.getItem('firebaseToken')
      if (token) {
        config.headers.Authorization = `Bearer ${token}`
      }
      return config
    })
  }

  async chatbotRespond(message: string, sessionId: string, userId: string) {
    const response = await this.client.post('/api/chatbot/respond', {
      message,
      sessionId,
      userId,
    })
    return response.data
  }

  async getToken(userId: string) {
    const response = await this.client.post('/api/chatbot/token', {
      userId,
    })
    return response.data
  }

  async getChatHistory(sessionId: string) {
    const response = await this.client.get(`/api/chat-history/${sessionId}`)
    return response.data
  }

  async getSessions(userId: string) {
    const response = await this.client.get(`/api/sessions/${userId}`)
    return response.data
  }
}

export const apiClient = new APIClient()
