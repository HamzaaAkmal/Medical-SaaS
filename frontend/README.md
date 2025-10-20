# Dental AI Chatbot - Frontend

Mobile-first React 18 + Next.js 14 frontend with Firebase Authentication and TailwindCSS.

## ✨ Features

- **Mobile-First Design**: Fully responsive, touch-optimized interface
- **Firebase Authentication**: Email/password + Google OAuth
- **Dark/Light Theme**: Theme toggle using next-themes
- **Real-Time Chat**: WebSocket-ready for live responses
- **Session Management**: Chat history and multi-session support
- **Responsive UI**: Seamless experience on all screen sizes (mobile, tablet, desktop)
- **TypeScript**: Full type safety
- **Tailwind CSS**: Utility-first styling

## 🚀 Quick Start

### Prerequisites
- Node.js 18+
- npm or yarn
- Firebase project (create at https://console.firebase.google.com)

### Installation

1. **Install dependencies:**
```bash
npm install
```

2. **Configure Firebase:**
   - Create a Firebase project
   - Enable Email/Password and Google authentication
   - Copy your config to `.env.local`

```bash
cp .env.local.example .env.local
```

3. **Update `.env.local` with your Firebase credentials:**
```
NEXT_PUBLIC_FIREBASE_API_KEY=your_key
NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=your_domain
# ... other keys
```

4. **Run development server:**
```bash
npm run dev
```

Open http://localhost:3000 in your browser.

## 📱 Mobile-First Architecture

### Screen Sizes
- **Mobile**: < 640px (sm)
- **Tablet**: 640px - 1024px (md)
- **Desktop**: > 1024px (lg)

### Key Responsive Components
- **Header**: Hamburger menu on mobile, full nav on desktop
- **Sidebar**: Overlays on mobile, fixed on desktop
- **Chat**: Full-width on mobile, centered max-width on desktop
- **Input**: Touch-friendly buttons on mobile

## 🏗️ Project Structure

```
frontend/
├── src/
│   ├── app/
│   │   ├── layout.tsx          # Root layout + auth setup
│   │   ├── page.tsx            # Home page (login or chat)
│   │   └── globals.css         # Global styles
│   ├── components/
│   │   ├── auth/
│   │   │   └── LoginPage.tsx   # Auth UI
│   │   └── chat/
│   │       ├── ChatPage.tsx    # Main chat layout
│   │       ├── ChatHeader.tsx  # Top nav
│   │       ├── ChatArea.tsx    # Message display
│   │       ├── ChatInput.tsx   # Message input
│   │       └── SessionsList.tsx # Sidebar
│   └── lib/
│       ├── firebase.ts         # Firebase config
│       ├── auth-store.ts       # Auth state (Zustand)
│       ├── chat-store.ts       # Chat state (Zustand)
│       └── api-client.ts       # API requests
├── package.json
├── tsconfig.json
├── tailwind.config.ts
├── next.config.js
└── .env.local
```

## 🔐 Authentication Flow

1. User opens app → checks `onAuthStateChanged`
2. If logged in → shows `ChatPage`
3. If not → shows `LoginPage` (email/Google)
4. After auth → stores Firebase token in localStorage
5. All API calls include token in Authorization header

## 🎨 Styling

### Theme Colors
- **Primary**: `#0ea5e9` (Sky Blue)
- **Secondary**: `#1e293b` (Slate)
- **Accent**: `#ec4899` (Pink)
- **Success**: `#10b981` (Emerald)
- **Error**: `#ef4444` (Red)

### Utility Classes
- `.btn-primary`: Primary button
- `.btn-secondary`: Secondary button
- `.input-base`: Input field
- `.card-base`: Card container
- `.glass-effect`: Glassmorphism effect
- `.gradient-text`: Gradient text

## 📦 Dependencies

- **next 14**: React framework
- **react 18**: UI library
- **firebase**: Auth & Firestore
- **zustand**: State management
- **tailwindcss**: Styling
- **next-themes**: Dark mode
- **react-hot-toast**: Notifications
- **react-icons**: Icon library
- **axios**: HTTP client

## 🔗 API Integration

### Chatbot Endpoint
```typescript
POST /api/chatbot/respond
{
  "message": "string",
  "sessionId": "uuid",
  "userId": "firebase-uid"
}
Response: { "reply": "string" }
```

### Token Endpoint
```typescript
POST /api/chatbot/token
{
  "userId": "firebase-uid"
}
Response: { "token": "short-lived-token" }
```

## 🧪 Testing

```bash
# Type checking
npm run type-check

# Build
npm run build

# Production server
npm start
```

## 🚢 Deployment

### Firebase Hosting
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Initialize
firebase init

# Deploy
firebase deploy
```

### Vercel (Recommended for Next.js)
```bash
# Install Vercel CLI
npm install -g vercel

# Deploy
vercel
```

## 🔐 Security & Compliance

- ✅ Firebase JWT tokens for API auth
- ✅ CORS configured for backend only
- ✅ No sensitive data in localStorage (only auth token)
- ✅ All API calls over HTTPS
- ✅ Ready for HIPAA compliance (see backend docs)

## 📚 Next Steps

1. **Task 2**: Backend API (Node.js + Express)
2. **Task 3**: Python LangChain Microservice
3. **Task 4**: Database Schema (PostgreSQL + Firebase)

## 🤝 Contributing

This is part of the Dental SaaS AI Chatbot system. See main README for full documentation.

## 📝 License

Proprietary - All rights reserved

## 🆘 Troubleshooting

### Firebase Config Issues
- Check `.env.local` has correct keys
- Verify Firebase project is active
- Enable Email/Password + Google auth in Firebase Console

### Port Already in Use
```bash
# Kill process on port 3000
# Windows
netstat -ano | findstr :3000
taskkill /PID [PID] /F

# macOS/Linux
lsof -ti:3000 | xargs kill -9
```

### Build Errors
```bash
# Clear Next.js cache
rm -rf .next

# Reinstall
rm -rf node_modules package-lock.json
npm install
```

---

**Status**: ✅ Task 1 Complete  
**Next**: Task 2 - Backend API
