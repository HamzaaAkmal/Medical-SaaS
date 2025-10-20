// src/index.ts
import 'dotenv/config'
import express from 'express'
import cors from 'cors'
import helmet from 'helmet'
import morgan from 'morgan'
import logger from '@/config/logger'
import { errorHandler, notFoundHandler } from '@/middleware/errorHandler'
import { apiLimiter } from '@/middleware/rateLimiter'
import chatbotRoutes from '@/routes/chatbot'
import healthRoutes from '@/routes/health'

const app = express()
const PORT = process.env.PORT || 3001

// Security & Logging Middleware
app.use(helmet())
app.use(
  cors({
    origin: process.env.CORS_ORIGIN || ['http://localhost:3000'],
    credentials: true,
  })
)
app.use(morgan('combined', { stream: { write: (msg: string) => logger.info(msg) } }))

// Body Parsing
app.use(express.json({ limit: '10mb' }))
app.use(express.urlencoded({ limit: '10mb', extended: true }))

// Rate Limiting
app.use('/api/', apiLimiter)

// Routes
app.use('/health', healthRoutes)
app.use('/api/chatbot', chatbotRoutes)

// 404 Handler
app.use(notFoundHandler)

// Error Handler (must be last)
app.use(errorHandler)

// Start Server
const server = app.listen(PORT, () => {
  logger.info(`🚀 Backend server running on port ${PORT}`)
  logger.info(`Environment: ${process.env.NODE_ENV || 'development'}`)
})

// Graceful Shutdown
process.on('SIGINT', () => {
  logger.info('SIGINT received, shutting down gracefully...')
  server.close(() => {
    logger.info('Server closed')
    process.exit(0)
  })
})

process.on('SIGTERM', () => {
  logger.info('SIGTERM received, shutting down gracefully...')
  server.close(() => {
    logger.info('Server closed')
    process.exit(0)
  })
})

// Unhandled Errors
process.on('uncaughtException', (error) => {
  logger.error('Uncaught Exception:', error)
  process.exit(1)
})

process.on('unhandledRejection', (reason, promise) => {
  logger.error('Unhandled Rejection:', { reason, promise })
  process.exit(1)
})

export default app
