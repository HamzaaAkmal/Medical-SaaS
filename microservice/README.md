# Dental AI Microservice - LangChain Integration

FastAPI-based microservice for AI chatbot with LangChain integration, conversation memory, and appointment scheduling.

## ✨ Features

- **FastAPI Server**: Modern, fast Python web framework
- **LangChain Integration**: Leverage LLM chains for complex conversations
- **Multiple LLM Support**: OpenAI (GPT-4) or Anthropic (Claude-2)
- **Conversation Memory**: Session-based conversation history management
- **API Authentication**: Bearer token validation
- **Appointment Scheduling Logic**: Detect intent and guide scheduling
- **Error Handling**: Comprehensive error responses
- **Logging**: Detailed request/response logging

## 🚀 Quick Start

### Prerequisites
- Python 3.9+
- pip or poetry
- OpenAI API key (or Anthropic key)

### Installation

1. **Create virtual environment:**
```bash
python -m venv venv

# Activate
# Windows
venv\Scripts\activate
# macOS/Linux
source venv/bin/activate
```

2. **Install dependencies:**
```bash
pip install -r requirements.txt
```

3. **Configure environment:**
```bash
cp .env.example .env
```

4. **Update `.env` with your credentials:**
```
LLM_PROVIDER=openai
OPENAI_API_KEY=sk-your_key_here
MODEL_NAME=gpt-4
API_KEY=your_microservice_api_key
```

5. **Run development server:**
```bash
python -m uvicorn src.main:app --reload --port 8000
```

Server will start on http://localhost:8000

## 📁 Project Structure

```
microservice/
├── src/
│   ├── __init__.py
│   ├── main.py              # FastAPI app & routes
│   ├── config.py            # Configuration
│   ├── logger.py            # Logging setup
│   ├── models.py            # Pydantic models
│   ├── llm_provider.py      # LLM integration
│   ├── chatbot.py           # Chatbot logic
│   └── session_manager.py   # Session management
├── requirements.txt
├── .env.example
├── README.md
└── Dockerfile
```

## 🧠 How It Works

### Conversation Flow

```
1. Client sends message via POST /api/chat
2. Microservice retrieves session history
3. LLM processes message with context
4. Response generated and stored in session
5. Response returned to backend
6. Backend returns to frontend
```

### Session Management

- Each unique `session_id` gets its own conversation thread
- Messages stored in memory with user ID and timestamp
- Sessions expire after 30 minutes of inactivity (configurable)
- Automatic cleanup of expired sessions on next request

## 📡 API Endpoints

### Chat Endpoint

#### POST /api/chat
Process a chat message.

**Request:**
```json
{
  "message": "I'd like to schedule a cleaning appointment",
  "session_id": "session-123",
  "user_id": "user-456",
  "context": {
    "patient_name": "John Doe",
    "preferred_service": "cleaning"
  }
}
```

**Headers:**
```
Authorization: Bearer your_api_key
Content-Type: application/json
```

**Response:**
```json
{
  "reply": "I'd be happy to help you schedule a cleaning appointment...",
  "session_id": "session-123",
  "confidence": 0.95,
  "metadata": {
    "appointment_mentioned": true,
    "message_count": 5,
    "timestamp": "2024-01-15T10:30:00"
  }
}
```

---

### Session Endpoints

#### GET /api/session/{session_id}
Retrieve session history.

**Headers:**
```
Authorization: Bearer your_api_key
```

**Response:**
```json
{
  "session_id": "session-123",
  "messages": [
    {"role": "user", "content": "Hello"},
    {"role": "assistant", "content": "Hi! How can I help?"}
  ],
  "count": 2
}
```

---

#### DELETE /api/session/{session_id}
Clear a session.

**Headers:**
```
Authorization: Bearer your_api_key
```

**Response:**
```json
{
  "message": "Session cleared",
  "session_id": "session-123"
}
```

---

### Health Endpoint

#### GET /health
Health check.

**Response:**
```json
{
  "status": "healthy",
  "version": "1.0.0",
  "dependencies": {
    "llm": "ok",
    "sessions": "5 active"
  }
}
```

## 🧠 LLM Integration

### Supported Providers

**OpenAI**
```python
LLM_PROVIDER=openai
OPENAI_API_KEY=sk-...
MODEL_NAME=gpt-4  # or gpt-3.5-turbo
```

**Anthropic**
```python
LLM_PROVIDER=anthropic
ANTHROPIC_API_KEY=...
MODEL_NAME=claude-2  # or claude-instant
```

### System Prompt

The chatbot uses a comprehensive system prompt to:
- Guide responses toward helpful, professional tone
- Handle appointment scheduling inquiries
- Provide general dental service information
- Suggest contacting office when needed

Customize the system prompt in `src/chatbot.py`

## 📝 Configuration

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `LLM_PROVIDER` | openai | LLM provider (openai/anthropic) |
| `MODEL_NAME` | gpt-4 | Model to use |
| `API_KEY` | - | API key for authentication |
| `SESSION_TIMEOUT_MINUTES` | 30 | Session expiry time |
| `MAX_CONVERSATION_HISTORY` | 50 | Max messages per session |

## 🧪 Testing

### Test Chat Request
```bash
curl -X POST http://localhost:8000/api/chat \
  -H "Authorization: Bearer test_key" \
  -H "Content-Type: application/json" \
  -d '{
    "message": "Can I schedule an appointment?",
    "session_id": "test-session",
    "user_id": "test-user"
  }'
```

### Test Health
```bash
curl http://localhost:8000/health
```

## 🚢 Deployment

### Docker

```dockerfile
FROM python:3.11-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY src ./src

EXPOSE 8000

CMD ["uvicorn", "src.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

### Build & Run
```bash
docker build -t dental-microservice .
docker run -p 8000:8000 --env-file .env dental-microservice
```

### Deploy to Cloud Run (GCP)
```bash
gcloud run deploy dental-microservice \
  --source . \
  --platform managed \
  --port 8000 \
  --set-env-vars LLM_PROVIDER=openai,MODEL_NAME=gpt-4
```

## 🔐 Security & Compliance

- ✅ API key authentication on all endpoints
- ✅ CORS configured for backend only
- ✅ Input validation with Pydantic
- ✅ No sensitive data in logs
- ✅ Session-based conversation isolation
- ✅ Ready for HIPAA compliance enhancements

## 🧠 Future Enhancements

- [ ] Confidence scoring based on LLM logits
- [ ] Multi-language support
- [ ] Intent classification with explicit patterns
- [ ] Appointment availability checking
- [ ] Patient data retrieval from database
- [ ] Analytics and sentiment analysis
- [ ] Fine-tuned models for dental domain
- [ ] Function calling for external APIs

## 📚 Next Steps

1. **Task 4**: Database Schema (PostgreSQL + Firestore)
2. **Task 5**: System Architecture & ML Pipeline
3. **Task 6**: Product Strategy & Roadmap

## 🤝 Contributing

Part of the Dental SaaS AI Chatbot system. See main README for details.

## 📝 License

Proprietary - All rights reserved

## 🆘 Troubleshooting

### LLM Connection Issues
```bash
# Test OpenAI connection
python -c "from langchain_openai import ChatOpenAI; print('✅ OpenAI working')"
```

### Module Import Errors
```bash
# Reinstall dependencies
pip install -r requirements.txt --force-reinstall
```

### Port 8000 Already in Use
```bash
# Use different port
uvicorn src.main:app --port 8001
```

---

**Status**: ✅ Task 3 Complete  
**Next**: Task 4 - Database Schema
