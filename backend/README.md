# Dental AI Chatbot - Backend API

Production-grade Node.js + Express backend with Firebase authentication, rate limiting, logging, and LangChain microservice integration.

## ✨ Features

- **Express.js Server**: Fast, minimal, and flexible Node.js framework
- **Firebase Admin Integration**: Secure JWT token verification
- **Rate Limiting**: Per-user and per-IP request throttling
- **Comprehensive Logging**: Winston logger with file and console output
- **Error Handling**: Global error handler with structured responses
- **CORS & Security**: Helmet for security headers, CORS configuration
- **TypeScript**: Full type safety and interfaces
- **API Documentation**: RESTful endpoints with clear contracts

## 🚀 Quick Start

### Prerequisites
- Node.js 18+
- npm or yarn
- Firebase project with Admin SDK
- Python LangChain microservice running on port 8000 (optional for dev)

### Installation

1. **Install dependencies:**
```bash
npm install
```

2. **Configure environment:**
```bash
cp .env.example .env
```

3. **Update `.env` with your credentials:**
```
PORT=3001
NODE_ENV=development
FIREBASE_PROJECT_ID=your_project_id
FIREBASE_PRIVATE_KEY=your_private_key
FIREBASE_CLIENT_EMAIL=your_client_email
LANGCHAIN_SERVICE_URL=http://localhost:8000
```

4. **Run development server:**
```bash
npm run dev
```

Server will start on http://localhost:3001

## 📁 Project Structure

```
backend/
├── src/
│   ├── config/
│   │   ├── firebase.ts         # Firebase Admin config
│   │   └── logger.ts           # Winston logger setup
│   ├── middleware/
│   │   ├── auth.ts             # Firebase JWT verification
│   │   ├── errorHandler.ts     # Global error handler
│   │   └── rateLimiter.ts      # Rate limiting middleware
│   ├── services/
│   │   └── chatbotService.ts   # LangChain service client
│   ├── routes/
│   │   ├── chatbot.ts          # Chatbot endpoints
│   │   └── health.ts           # Health check endpoints
│   ├── types/
│   │   └── index.ts            # TypeScript interfaces
│   └── index.ts                # Express app entry point
├── dist/                       # Compiled JavaScript
├── package.json
├── tsconfig.json
└── .env
```

## 🔐 Authentication Flow

1. Frontend sends Firebase ID token in `Authorization: Bearer {token}` header
2. Backend verifies token with Firebase Admin SDK
3. User ID extracted and attached to request
4. User ID used for logging and rate limiting

## 📡 API Endpoints

### Chatbot Endpoints

#### POST /api/chatbot/respond
Send message to chatbot and get response.

**Request:**
```json
{
  "message": "I want to schedule an appointment",
  "sessionId": "uuid-1234"
}
```

**Response:**
```json
{
  "reply": "I can help you schedule an appointment...",
  "sessionId": "uuid-1234",
  "confidence": 0.95,
  "timestamp": "2024-01-15T10:30:00Z"
}
```

**Auth Required:** ✅ Firebase JWT token
**Rate Limit:** 30 requests/minute per user

---

#### POST /api/chatbot/token
Get short-lived access token.

**Response:**
```json
{
  "token": "uuid-5678",
  "expiresIn": 3600,
  "type": "Bearer"
}
```

**Auth Required:** ✅ Firebase JWT token

---

#### GET /api/chatbot/session/:sessionId
Get chat history for a session.

**Response:**
```json
{
  "sessionId": "uuid-1234",
  "messages": [...],
  "count": 5
}
```

**Auth Required:** ✅ Firebase JWT token

---

#### DELETE /api/chatbot/session/:sessionId
Clear a chat session.

**Response:**
```json
{
  "message": "Session cleared successfully",
  "sessionId": "uuid-1234"
}
```

**Auth Required:** ✅ Firebase JWT token

---

### Health Endpoints

#### GET /health
Basic health check.

**Response:**
```json
{
  "status": "ok",
  "timestamp": "2024-01-15T10:30:00Z",
  "uptime": 3600.25
}
```

---

#### GET /health/detailed
Detailed health check with dependencies.

**Response:**
```json
{
  "status": "healthy",
  "timestamp": "2024-01-15T10:30:00Z",
  "uptime": 3600.25,
  "dependencies": {
    "chatbot_service": { "status": "ok" },
    "database": { "status": "pending" }
  }
}
```

## 🛡️ Middleware Stack

1. **Helmet**: Security headers
2. **CORS**: Cross-origin requests (frontend origin only)
3. **Morgan**: HTTP request logging
4. **express.json()**: JSON body parsing
5. **API Rate Limiter**: Global request throttling
6. **Route-specific limiters**: Per-endpoint configuration
7. **Auth Middleware**: Firebase JWT verification

## 📊 Rate Limiting

### Global (All Routes)
- **Window**: 15 minutes
- **Limit**: 100 requests per IP

### Chatbot Endpoint
- **Window**: 1 minute
- **Limit**: 30 requests per user
- **Key**: User ID (if authenticated) or IP

### Auth Endpoint
- **Window**: 15 minutes
- **Limit**: 5 attempts per IP

## 🧪 Testing

```bash
# Type checking
npm run type-check

# Build
npm run build

# Linting
npm run lint

# Format
npm run format
```

## 📦 Dependencies

- **express**: Web framework
- **firebase-admin**: Firebase server SDK
- **cors**: CORS middleware
- **helmet**: Security headers
- **morgan**: HTTP logging
- **express-rate-limit**: Rate limiting
- **winston**: Logging library
- **axios**: HTTP client
- **dotenv**: Environment variables
- **typescript**: Type safety

## 🚢 Deployment

### Environment Setup

Create `.env.production`:
```
NODE_ENV=production
PORT=3001
FIREBASE_PROJECT_ID=prod_project_id
# ... other prod vars
```

### Build & Start

```bash
npm run build
npm start
```

### Docker (Optional)

```dockerfile
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production

COPY dist ./dist

EXPOSE 3001

CMD ["node", "dist/index.js"]
```

### Deploy to Render.com

1. Connect GitHub repo
2. Set environment variables
3. Build command: `npm install && npm run build`
4. Start command: `npm start`

## 🔄 Integration with Frontend

The frontend expects:
1. Base URL: `http://localhost:3001` (configurable via `NEXT_PUBLIC_API_URL`)
2. All requests include Firebase JWT token in header
3. Responses follow error format below

## 📄 Error Format

```json
{
  "error": "Too many requests",
  "code": "RATE_LIMIT_EXCEEDED",
  "requestId": "uuid-request-id",
  "timestamp": "2024-01-15T10:30:00Z",
  "path": "/api/chatbot/respond"
}
```

## 🔐 Security & Compliance

- ✅ Firebase JWT validation on protected routes
- ✅ Helmet security headers configured
- ✅ CORS limited to frontend origin
- ✅ Rate limiting to prevent abuse
- ✅ Input validation on all endpoints
- ✅ Structured error responses (no stack traces in production)
- ✅ Ready for HIPAA compliance (encryption, audit logs)

## 🧠 LangChain Integration

The backend proxies requests to a Python LangChain microservice:

```
Frontend → Backend → LangChain Microservice → LLM (OpenAI/Anthropic)
```

The LangChain service handles:
- Conversation memory & context
- Appointment scheduling logic
- Integration with dental practice APIs

See Task 3 for LangChain microservice details.

## 📚 Next Steps

1. **Task 3**: Python LangChain Microservice
2. **Task 4**: Database Schema (PostgreSQL + Firebase)
3. **Task 5**: System Architecture

## 🤝 Contributing

This is part of the Dental SaaS AI Chatbot system. See main README for full documentation.

## 📝 License

Proprietary - All rights reserved

## 🆘 Troubleshooting

### Firebase Connection Issues
- Verify environment variables are set
- Check Firebase project is active
- Ensure service account has required permissions

### LangChain Service Not Found
```bash
# Check if service is running
curl http://localhost:8000/health
```

### Port Already in Use
```bash
# Find process on port 3001
lsof -i :3001
# Kill it
kill -9 <PID>
```

---

**Status**: ✅ Task 2 Complete  
**Next**: Task 3 - Python LangChain Microservice
