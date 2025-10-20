// src/middleware/rateLimiter.ts
import rateLimit from 'express-rate-limit'
import logger from '@/config/logger'

const windowMs = parseInt(process.env.RATE_LIMIT_WINDOW_MS || '900000')
const maxRequests = parseInt(process.env.RATE_LIMIT_MAX_REQUESTS || '100')

/**
 * General API Rate Limiter
 */
export const apiLimiter = rateLimit({
  windowMs,
  max: maxRequests,
  message: 'Too many requests from this IP, please try again later.',
  standardHeaders: true,
  legacyHeaders: false,
  skip: (req) => {
    // Skip rate limiting for health checks
    return req.path === '/health'
  },
  handler: (req, res) => {
    logger.warn(`Rate limit exceeded for IP: ${req.ip}`)
    res.status(429).json({
      error: 'Too many requests',
      code: 'RATE_LIMIT_EXCEEDED',
      retryAfter: req.rateLimit?.resetTime,
    })
  },
})

/**
 * Stricter Rate Limiter for Auth Endpoints
 */
export const authLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 5, // Limit each IP to 5 requests per windowMs
  message: 'Too many authentication attempts, please try again later.',
  standardHeaders: true,
  legacyHeaders: false,
  handler: (req, res) => {
    logger.warn(`Auth rate limit exceeded for IP: ${req.ip}`)
    res.status(429).json({
      error: 'Too many authentication attempts',
      code: 'AUTH_RATE_LIMIT_EXCEEDED',
      retryAfter: req.rateLimit?.resetTime,
    })
  },
})

/**
 * Rate Limiter for Chatbot Endpoint
 */
export const chatbotLimiter = rateLimit({
  windowMs: 1 * 60 * 1000, // 1 minute
  max: 30, // 30 requests per minute per IP
  message: 'Too many chatbot requests, please try again later.',
  standardHeaders: true,
  legacyHeaders: false,
  keyGenerator: (req) => {
    // Rate limit by user ID if authenticated, otherwise by IP
    return (req as any).userId || req.ip || ''
  },
  handler: (req, res) => {
    logger.warn(
      `Chatbot rate limit exceeded for ${(req as any).userId || req.ip}`
    )
    res.status(429).json({
      error: 'Too many chatbot requests',
      code: 'CHATBOT_RATE_LIMIT_EXCEEDED',
      retryAfter: req.rateLimit?.resetTime,
    })
  },
})
