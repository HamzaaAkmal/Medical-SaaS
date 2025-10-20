// src/middleware/auth.ts
import { Request, Response, NextFunction } from 'express'
import { auth } from '@/config/firebase'
import logger from '@/config/logger'

export interface AuthenticatedRequest extends Request {
  userId?: string
  user?: any
}

/**
 * Firebase JWT Token Verification Middleware
 */
export async function verifyFirebaseToken(
  req: AuthenticatedRequest,
  res: Response,
  next: NextFunction
): Promise<void> {
  try {
    const token = req.headers.authorization?.split('Bearer ')[1]

    if (!token) {
      res.status(401).json({ error: 'No authorization token provided' })
      return
    }

    const decodedToken = await auth.verifyIdToken(token)
    req.userId = decodedToken.uid
    req.user = decodedToken

    logger.debug(`User authenticated: ${decodedToken.uid}`)
    next()
  } catch (error) {
    logger.error('Token verification failed:', error)
    res.status(401).json({ error: 'Invalid or expired token' })
  }
}

/**
 * Optional Auth Middleware
 */
export async function optionalAuth(
  req: AuthenticatedRequest,
  res: Response,
  next: NextFunction
): Promise<void> {
  try {
    const token = req.headers.authorization?.split('Bearer ')[1]

    if (token) {
      const decodedToken = await auth.verifyIdToken(token)
      req.userId = decodedToken.uid
      req.user = decodedToken
    }

    next()
  } catch (error) {
    logger.warn('Optional auth failed, proceeding without auth')
    next()
  }
}
