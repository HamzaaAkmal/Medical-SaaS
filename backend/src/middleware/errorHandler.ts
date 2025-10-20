// src/middleware/errorHandler.ts
import { Request, Response, NextFunction } from 'express'
import logger from '@/config/logger'
import { v4 as uuidv4 } from 'uuid'

export interface ApiError extends Error {
  statusCode?: number
  code?: string
}

export class AppError extends Error {
  constructor(
    public statusCode: number,
    public code: string,
    message: string
  ) {
    super(message)
    this.name = 'AppError'
  }
}

/**
 * Global Error Handler Middleware
 */
export function errorHandler(
  err: ApiError,
  req: Request,
  res: Response,
  next: NextFunction
): void {
  const requestId = uuidv4()
  const statusCode = err.statusCode || 500
  const code = err.code || 'INTERNAL_ERROR'

  logger.error(`[${requestId}] Error:`, {
    message: err.message,
    code,
    statusCode,
    stack: err.stack,
    path: req.path,
    method: req.method,
  })

  res.status(statusCode).json({
    error: err.message || 'Internal server error',
    code,
    requestId,
    timestamp: new Date().toISOString(),
    path: req.path,
  })
}

/**
 * 404 Not Found Handler
 */
export function notFoundHandler(
  req: Request,
  res: Response,
  next: NextFunction
): void {
  const error = new AppError(404, 'NOT_FOUND', `Route ${req.path} not found`)
  next(error)
}
