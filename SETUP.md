# Quick Setup Guide

Get the Dental AI SaaS system running in 15 minutes.

## ⚡ 5-Minute Setup

### 1. Clone & Install

```bash
# Clone repo (or extract if downloaded)
cd dental-saas-system

# Install all dependencies
npm install --prefix frontend
npm install --prefix backend
cd microservice && pip install -r requirements.txt && cd ..
```

### 2. Configure Credentials

**Frontend** (`frontend/.env.local`):
```
NEXT_PUBLIC_FIREBASE_API_KEY=your_firebase_api_key
NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=your_project.firebaseapp.com
NEXT_PUBLIC_FIREBASE_PROJECT_ID=your_project_id
NEXT_PUBLIC_API_URL=http://localhost:3001
```

**Backend** (`backend/.env`):
```
PORT=3001
NODE_ENV=development
FIREBASE_PROJECT_ID=your_project_id
OPENAI_API_KEY=sk-your_openai_key
```

**Microservice** (`microservice/.env`):
```
LLM_PROVIDER=openai
OPENAI_API_KEY=sk-your_openai_key
MODEL_NAME=gpt-4
API_KEY=test_api_key
```

### 3. Start All Services

**Terminal 1 - Frontend**:
```bash
cd frontend
npm run dev
```

**Terminal 2 - Backend**:
```bash
cd backend
npm run dev
```

**Terminal 3 - Microservice**:
```bash
cd microservice
source venv/bin/activate  # or: venv\Scripts\activate on Windows
python -m uvicorn src.main:app --reload --port 8000
```

### 4. Test

- Frontend: http://localhost:3000
- Backend: http://localhost:3001
- Microservice: http://localhost:8000

---

## 🔧 Prerequisites Checklist

- [ ] Node.js 18+ installed (`node --version`)
- [ ] Python 3.9+ installed (`python --version`)
- [ ] Firebase account created
- [ ] Firebase project configured
- [ ] OpenAI API key obtained
- [ ] Google OAuth configured in Firebase
- [ ] Git installed (for version control)

---

## 🐳 Docker Setup (Optional)

```bash
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop all services
docker-compose down
```

---

## 📱 Testing the System

### 1. Create Account
1. Go to http://localhost:3000
2. Click "Sign Up"
3. Enter email and password
4. Click "Create Account"

### 2. Test Chat
1. Once logged in, you'll see the chat interface
2. Type a message: "I'd like to schedule a dental appointment"
3. The AI assistant should respond

### 3. Test API Directly
```bash
# Test chatbot
curl -X POST http://localhost:3001/api/chatbot/respond \
  -H "Authorization: Bearer your_firebase_token" \
  -H "Content-Type: application/json" \
  -d '{
    "message": "Hello!",
    "sessionId": "test-123",
    "userId": "user-123"
  }'

# Test health
curl http://localhost:3001/health
```

---

## 🆘 Troubleshooting

### Port Already in Use
```bash
# Find process on port
lsof -i :3000  # or :3001, :8000

# Kill process
kill -9 <PID>
```

### Firebase Config Not Working
1. Verify credentials in `.env` files
2. Check Firebase project is active
3. Enable required auth methods in Firebase Console

### LangChain Connection Error
1. Verify OpenAI API key is valid
2. Check LLM_PROVIDER is set correctly
3. Test: `curl http://localhost:8000/health`

### Dependencies Not Installing
```bash
# Clear npm cache
npm cache clean --force

# Reinstall
npm install
```

---

## 📖 Next Steps

1. Read frontend README: `frontend/README.md`
2. Read backend README: `backend/README.md`
3. Read microservice README: `microservice/README.md`
4. Explore API: `docs/API_DOCUMENTATION.md`
5. Check architecture: `docs/ARCHITECTURE.md`

---

## 🎯 Development Tips

### Frontend Development
```bash
cd frontend
npm run dev        # Watch mode
npm run build      # Production build
npm run type-check # TypeScript check
npm run lint       # Linting
```

### Backend Development
```bash
cd backend
npm run dev        # Watch mode with ts-node
npm run build      # Compile to dist/
npm run start      # Run compiled version
npm run type-check # TypeScript check
```

### Microservice Development
```bash
cd microservice
source venv/bin/activate
python -m uvicorn src.main:app --reload --port 8000
```

---

## 🚀 Deployment Preview

Once comfortable with local development, you can deploy to:

- **Frontend**: Firebase Hosting
- **Backend**: Render.com or Cloud Run
- **Microservice**: Cloud Run or Fly.io
- **Database**: Cloud SQL or RDS

See `docs/DEPLOYMENT.md` for full instructions.

---

## 📞 Support

Need help?
1. Check README files in each directory
2. Review docs/ folder
3. Check GitHub Issues
4. Contact: support@teraleads.com

---

**Happy Coding! 🎉**
