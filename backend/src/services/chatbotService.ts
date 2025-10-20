// src/services/chatbotService.ts
import axios from 'axios'
import logger from '@/config/logger'

interface ChatbotServiceResponse {
  reply: string
  confidence?: number
  metadata?: Record<string, any>
}

class ChatbotService {
  private serviceUrl: string
  private apiKey: string

  constructor() {
    this.serviceUrl = process.env.LANGCHAIN_SERVICE_URL || 'http://localhost:8000'
    this.apiKey = process.env.LANGCHAIN_API_KEY || ''
  }

  /**
   * Send message to LangChain microservice and get response
   */
  async processMessage(
    message: string,
    sessionId: string,
    userId: string,
    context?: Record<string, any>
  ): Promise<ChatbotServiceResponse> {
    try {
      logger.debug(`Processing message for user ${userId}`, { message, sessionId })

      const response = await axios.post(
        `${this.serviceUrl}/api/chat`,
        {
          message,
          session_id: sessionId,
          user_id: userId,
          context,
        },
        {
          headers: {
            Authorization: `Bearer ${this.apiKey}`,
            'Content-Type': 'application/json',
          },
          timeout: 30000,
        }
      )

      logger.debug('Chatbot response received', { sessionId, confidence: response.data.confidence })

      return {
        reply: response.data.reply || 'I could not process your message.',
        confidence: response.data.confidence,
        metadata: response.data.metadata,
      }
    } catch (error) {
      logger.error('Chatbot service error:', error)
      throw new Error('Failed to get response from chatbot service')
    }
  }

  /**
   * Get session history
   */
  async getSessionHistory(sessionId: string): Promise<any[]> {
    try {
      const response = await axios.get(
        `${this.serviceUrl}/api/session/${sessionId}`,
        {
          headers: {
            Authorization: `Bearer ${this.apiKey}`,
          },
          timeout: 10000,
        }
      )
      return response.data.messages || []
    } catch (error) {
      logger.error('Failed to fetch session history:', error)
      return []
    }
  }

  /**
   * Clear session
   */
  async clearSession(sessionId: string): Promise<boolean> {
    try {
      await axios.delete(`${this.serviceUrl}/api/session/${sessionId}`, {
        headers: {
          Authorization: `Bearer ${this.apiKey}`,
        },
      })
      logger.debug(`Session cleared: ${sessionId}`)
      return true
    } catch (error) {
      logger.error('Failed to clear session:', error)
      return false
    }
  }

  /**
   * Health check
   */
  async healthCheck(): Promise<boolean> {
    try {
      const response = await axios.get(`${this.serviceUrl}/health`, {
        timeout: 5000,
      })
      return response.status === 200
    } catch (error) {
      logger.warn('Chatbot service health check failed')
      return false
    }
  }
}

export default new ChatbotService()
