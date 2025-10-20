// src/routes/health.ts
import { Router, Request, Response } from 'express'
import chatbotService from '@/services/chatbotService'
import logger from '@/config/logger'

const router = Router()

/**
 * GET /health
 * Basic health check
 */
router.get('/', (req: Request, res: Response) => {
  res.json({
    status: 'ok',
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
  })
})

/**
 * GET /health/detailed
 * Detailed health check including dependencies
 */
router.get('/detailed', async (req: Request, res: Response) => {
  try {
    const chatbotHealthy = await chatbotService.healthCheck()

    res.json({
      status: chatbotHealthy ? 'healthy' : 'degraded',
      timestamp: new Date().toISOString(),
      uptime: process.uptime(),
      dependencies: {
        chatbot_service: {
          status: chatbotHealthy ? 'ok' : 'down',
          url: process.env.LANGCHAIN_SERVICE_URL,
        },
        database: {
          status: 'pending', // TODO: Add DB health check
        },
      },
    })
  } catch (error) {
    logger.error('Health check error:', error)
    res.status(503).json({
      status: 'unhealthy',
      error: 'Health check failed',
      timestamp: new Date().toISOString(),
    })
  }
})

export default router
