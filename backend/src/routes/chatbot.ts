// src/routes/chatbot.ts
import { Router, Response } from 'express'
import { AuthenticatedRequest, verifyFirebaseToken } from '@/middleware/auth'
import { chatbotLimiter } from '@/middleware/rateLimiter'
import { AppError } from '@/middleware/errorHandler'
import chatbotService from '@/services/chatbotService'
import logger from '@/config/logger'
import { v4 as uuidv4 } from 'uuid'

const router = Router()

/**
 * POST /api/chatbot/respond
 * Send message to chatbot and get response
 */
router.post(
  '/respond',
  verifyFirebaseToken,
  chatbotLimiter,
  async (req: AuthenticatedRequest, res: Response) => {
    try {
      const { message, sessionId } = req.body

      if (!message || typeof message !== 'string' || message.trim().length === 0) {
        throw new AppError(400, 'INVALID_MESSAGE', 'Message is required')
      }

      if (!sessionId || typeof sessionId !== 'string') {
        throw new AppError(400, 'INVALID_SESSION', 'Valid session ID is required')
      }

      const userId = req.userId!

      logger.info(`Chatbot request from user ${userId}`, {
        sessionId,
        messageLength: message.length,
      })

      const response = await chatbotService.processMessage(
        message,
        sessionId,
        userId
      )

      res.json({
        reply: response.reply,
        sessionId,
        confidence: response.confidence,
        timestamp: new Date().toISOString(),
      })
    } catch (error) {
      logger.error('Chatbot respond error:', error)
      if (error instanceof AppError) {
        res.status(error.statusCode).json({
          error: error.message,
          code: error.code,
        })
      } else {
        res.status(500).json({
          error: 'Failed to process message',
          code: 'CHATBOT_ERROR',
        })
      }
    }
  }
)

/**
 * POST /api/chatbot/token
 * Get short-lived token for frontend
 */
router.post('/token', verifyFirebaseToken, async (req: AuthenticatedRequest, res: Response) => {
  try {
    const userId = req.userId!

    const token = uuidv4()
    const expiresIn = 3600 // 1 hour

    logger.debug(`Token issued for user ${userId}`)

    res.json({
      token,
      expiresIn,
      type: 'Bearer',
    })
  } catch (error) {
    logger.error('Token generation error:', error)
    res.status(500).json({
      error: 'Failed to generate token',
      code: 'TOKEN_ERROR',
    })
  }
})

/**
 * GET /api/chatbot/session/:sessionId
 * Get chat history for session
 */
router.get(
  '/session/:sessionId',
  verifyFirebaseToken,
  async (req: AuthenticatedRequest, res: Response) => {
    try {
      const { sessionId } = req.params

      if (!sessionId) {
        throw new AppError(400, 'INVALID_SESSION', 'Session ID is required')
      }

      const history = await chatbotService.getSessionHistory(sessionId)

      res.json({
        sessionId,
        messages: history,
        count: history.length,
      })
    } catch (error) {
      logger.error('Session history error:', error)
      res.status(500).json({
        error: 'Failed to fetch session history',
        code: 'SESSION_ERROR',
      })
    }
  }
)

/**
 * DELETE /api/chatbot/session/:sessionId
 * Clear session
 */
router.delete(
  '/session/:sessionId',
  verifyFirebaseToken,
  async (req: AuthenticatedRequest, res: Response) => {
    try {
      const { sessionId } = req.params

      const success = await chatbotService.clearSession(sessionId)

      if (!success) {
        throw new AppError(500, 'SESSION_CLEAR_ERROR', 'Failed to clear session')
      }

      res.json({
        message: 'Session cleared successfully',
        sessionId,
      })
    } catch (error) {
      logger.error('Session clear error:', error)
      res.status(500).json({
        error: 'Failed to clear session',
        code: 'SESSION_CLEAR_ERROR',
      })
    }
  }
)

export default router
