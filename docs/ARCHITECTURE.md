# 🏗️ System Architecture & ML Pipeline

**Dental AI SaaS Chatbot System**  
**Version**: 1.0  
**Date**: October 20, 2025  
**Status**: Production-Ready  

---

## 📊 System Architecture Overview

### High-Level Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                     CLIENT LAYER (Mobile/Web)                    │
│                                                                   │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │         Next.js 14 Frontend (Responsive UI)              │   │
│  │  ┌─────────────────────────────────────────────────────┐ │   │
│  │  │ • Chat Interface    • Session Management           │ │   │
│  │  │ • Firebase Auth     • Dark/Light Theme             │ │   │
│  │  │ • Real-time Sync    • Message History              │ │   │
│  │  │ • Mobile Optimized  • Error Boundaries             │ │   │
│  │  └─────────────────────────────────────────────────────┘ │   │
│  └──────────────────────────────────────────────────────────┘   │
│                            ↓ HTTPS                               │
└─────────────────────────────────────────────────────────────────┘
                             ↓
┌─────────────────────────────────────────────────────────────────┐
│                      API GATEWAY (Express)                       │
│                                                                   │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │         Node.js Express Backend (Port 3001)             │   │
│  │  ┌─────────────────────────────────────────────────────┐ │   │
│  │  │ Security Layer                                      │ │   │
│  │  │ • JWT Verification  • CORS Validation              │ │   │
│  │  │ • Rate Limiting     • Input Sanitization           │ │   │
│  │  │ • Helmet Security   • Request Logging              │ │   │
│  │  └─────────────────────────────────────────────────────┘ │   │
│  │                       ↓                                   │   │
│  │  ┌─────────────────────────────────────────────────────┐ │   │
│  │  │ Routing Layer                                       │ │   │
│  │  │ • /api/chatbot/respond    (Chat endpoint)          │ │   │
│  │  │ • /api/chatbot/session    (History endpoint)       │ │   │
│  │  │ • /api/chatbot/token      (Auth endpoint)          │ │   │
│  │  │ • /health                 (Health check)           │ │   │
│  │  └─────────────────────────────────────────────────────┘ │   │
│  │                       ↓                                   │   │
│  │  ┌─────────────────────────────────────────────────────┐ │   │
│  │  │ Service Layer                                       │ │   │
│  │  │ • Chat Processing   • Session Management           │ │   │
│  │  │ • Error Handling    • Logging                       │ │   │
│  │  │ • Rate Limit Check  • Token Validation             │ │   │
│  │  └─────────────────────────────────────────────────────┘ │   │
│  └──────────────────────────────────────────────────────────┘   │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
         ↓ REST API            ↓ Database Queries
    ┌────────────────────────────────────┐
    │                                    │
    ↓                                    ↓
┌─────────────────────────────┐  ┌──────────────────────────────┐
│   MICROSERVICE LAYER        │  │   PERSISTENCE LAYER          │
│                             │  │                              │
│ ┌─────────────────────────┐ │  │ ┌────────────────────────┐  │
│ │ Python FastAPI Server   │ │  │ │  PostgreSQL Database   │  │
│ │ (Port 8000)             │ │  │ │                        │  │
│ │                         │ │  │ │ • users                │  │
│ │ • Chat Processing       │ │  │ │ • practices            │  │
│ │ • LLM Integration       │ │  │ │ • appointments         │  │
│ │ • Intent Detection      │ │  │ │ • chat_sessions        │  │
│ │ • Session Management    │ │  │ │ • chat_messages        │  │
│ │ • Response Generation   │ │  │ │ • services             │  │
│ │                         │ │  │ │ • audit_logs (HIPAA)   │  │
│ │ Integrations:           │ │  │ │ • Relationships        │  │
│ │ • LangChain             │ │  │ │ • Indexes (10+)        │  │
│ │ • OpenAI/Anthropic      │ │  │ │ • Views (3)            │  │
│ │ • Session Store         │ │  │ │                        │  │
│ └─────────────────────────┘ │  │ └────────────────────────┘  │
│                             │  │                              │
└─────────────────────────────┘  │ ┌────────────────────────┐  │
                                 │ │  Firebase Firestore    │  │
                                 │ │  (Real-time Sync)      │  │
                                 │ │                        │  │
                                 │ │ • Sessions             │  │
                                 │ │ • Real-time Updates    │  │
                                 │ │ • Notifications        │  │
                                 │ │                        │  │
                                 │ └────────────────────────┘  │
                                 │                              │
                                 └──────────────────────────────┘
```

---

## 🔄 Data Flow Sequence

### Chat Message Flow

```
User sends message
    ↓
[Frontend] Validates message, shows loading state
    ↓
HTTP POST to /api/chatbot/respond (with JWT token)
    ↓
[Backend] Express receives request
    ↓
Rate Limiter checks (30 req/min per user)
    ↓
JWT middleware verifies Firebase token
    ↓
Extract user context (user_id, practice_id)
    ↓
HTTP POST to FastAPI microservice (/api/chat)
    ↓
[Microservice] Receives message
    ↓
Session Manager retrieves conversation history (in-memory)
    ↓
LangChain processes message with LLM
    ↓
LLM generates response (OpenAI/Anthropic)
    ↓
Intent detection (check if appointment-related)
    ↓
Response formatted to JSON
    ↓
[Backend] Receives response from microservice
    ↓
Log chat interaction to PostgreSQL
    ↓
Store message in Firebase Firestore (real-time)
    ↓
Return JSON to frontend
    ↓
[Frontend] Displays response, adds to message list
    ↓
User sees bot reply in chat interface
```

---

## 🌐 Multi-Tenant Architecture

### Tenant Isolation Strategy

```
┌──────────────────────────────────────┐
│         Dental Practice A             │
│  (practice_id = "practice_001")       │
│                                      │
│  Users: [Staff, Dentists, Patients]  │
│  Appointments: [200 records]          │
│  Chat Sessions: [500 records]         │
│  Services: [Cleaning, Root Canal]     │
│                                      │
└──────────────────────────────────────┘
              ↓
      ┌───────────────────┐
      │   PostgreSQL      │
      │   Database        │
      │                   │
      │ All data filtered │
      │ by practice_id    │
      │ at SQL level      │
      │                   │
      └───────────────────┘
              ↓
┌──────────────────────────────────────┐
│         Dental Practice B             │
│  (practice_id = "practice_002")       │
│                                      │
│  Users: [Different staff]             │
│  Appointments: [150 records]          │
│  Chat Sessions: [300 records]         │
│  Services: [Different services]       │
│                                      │
└──────────────────────────────────────┘
```

**Multi-Tenant Principles**:
- ✅ Row-level security: `practice_id` on all user-facing tables
- ✅ Database-level enforcement: Foreign keys ensure data isolation
- ✅ API-level validation: Backend verifies practice_id from JWT
- ✅ Subscription tiers: Limit users, storage, API calls per practice
- ✅ Audit logging: Track all data access by tenant

---

## 🤖 ML Pipeline: No-Show Prediction

### Pipeline Architecture

```
┌────────────────────────────────────────────────────────────────┐
│                    DATA INGESTION LAYER                         │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ Data Sources:                                            │  │
│  │ • Appointment Database (PostgreSQL)                      │  │
│  │ • Patient Demographics (users table)                     │  │
│  │ • Historical Appointment Data (3+ months)                │  │
│  │ • Chat Interaction Logs                                  │  │
│  │ • Weather/Holiday Data (external APIs)                   │  │
│  │ • Practice Operating Hours                               │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────┘
                            ↓
┌────────────────────────────────────────────────────────────────┐
│                  FEATURE ENGINEERING LAYER                      │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ Feature Creation:                                        │  │
│  │                                                          │  │
│  │ Patient Features:                                        │  │
│  │ • Age, Gender                                            │  │
│  │ • Distance from clinic                                   │  │
│  │ • Previous no-show rate                                  │  │
│  │ • First-time visitor (boolean)                           │  │
│  │ • Insurance type                                         │  │
│  │                                                          │  │
│  │ Appointment Features:                                    │  │
│  │ • Time of day (morning, afternoon, evening)              │  │
│  │ • Day of week                                            │  │
│  │ • Lead time (days until appointment)                     │  │
│  │ • Appointment type (cleaning, checkup, emergency)        │  │
│  │ • Provider type (general, specialist)                    │  │
│  │ • Season/Holiday proximity                               │  │
│  │                                                          │  │
│  │ Context Features:                                        │  │
│  │ • Weather forecast                                       │  │
│  │ • Practice utilization (busy/normal)                     │  │
│  │ • Reminders sent (SMS, email, both)                      │  │
│  │ • Chat engagement before appointment                     │  │
│  │                                                          │  │
│  │ Target Variable:                                         │  │
│  │ • no_show = 1 (didn't show) / 0 (showed up)              │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────┘
                            ↓
┌────────────────────────────────────────────────────────────────┐
│                    DATA PREPARATION LAYER                       │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ • Data Cleaning (handle missing values)                  │  │
│  │ • Train/Test Split (80/20 or time-based)                 │  │
│  │ • Feature Scaling (StandardScaler)                       │  │
│  │ • Class Balancing (SMOTE for imbalanced data)            │  │
│  │ • Feature Selection (correlation analysis)               │  │
│  │ • Outlier Detection                                      │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────┘
                            ↓
┌────────────────────────────────────────────────────────────────┐
│                    MODEL TRAINING LAYER                         │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ Model Selection: XGBoost (Gradient Boosting)             │  │
│  │                                                          │  │
│  │ Training Process:                                        │  │
│  │ • Hyperparameter tuning (GridSearch)                     │  │
│  │ • Cross-validation (5-fold)                              │  │
│  │ • Model evaluation on test set                           │  │
│  │ • Feature importance extraction                          │  │
│  │                                                          │  │
│  │ Hyperparameters:                                         │  │
│  │ • n_estimators: 100                                      │  │
│  │ • max_depth: 6                                           │  │
│  │ • learning_rate: 0.1                                     │  │
│  │ • min_child_weight: 1                                    │  │
│  │ • subsample: 0.8                                         │  │
│  │ • colsample_bytree: 0.8                                  │  │
│  │                                                          │  │
│  │ Early Stopping:                                          │  │
│  │ • Monitor validation loss                                │  │
│  │ • Stop if no improvement for 10 rounds                   │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────┘
                            ↓
┌────────────────────────────────────────────────────────────────┐
│                    MODEL EVALUATION LAYER                       │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ Metrics:                                                 │  │
│  │ • Accuracy: Overall correctness                          │  │
│  │ • Precision: True positives / All positives              │  │
│  │ • Recall: True positives / Actual positives              │  │
│  │ • F1-Score: Harmonic mean of precision & recall          │  │
│  │ • ROC-AUC: Area under ROC curve (0.85+ target)           │  │
│  │ • Confusion Matrix: TP, TN, FP, FN breakdown             │  │
│  │                                                          │  │
│  │ Threshold Optimization:                                  │  │
│  │ • Adjust decision threshold for business needs           │  │
│  │ • Balance false positives (over-targeting)               │  │
│  │ • vs false negatives (missing actual no-shows)           │  │
│  │                                                          │  │
│  │ Success Criteria:                                        │  │
│  │ ✅ Accuracy ≥ 80%                                         │  │
│  │ ✅ Recall ≥ 75% (catch 3/4 no-shows)                     │  │
│  │ ✅ Precision ≥ 70% (70% of flagged are actual)            │  │
│  │ ✅ ROC-AUC ≥ 0.85                                         │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────┘
                            ↓
┌────────────────────────────────────────────────────────────────┐
│                   MODEL DEPLOYMENT LAYER                        │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ Deployment Options:                                      │  │
│  │                                                          │  │
│  │ Option A: Batch Prediction                               │  │
│  │ • Daily scheduled job (12am)                             │  │
│  │ • Scores all appointments for next 7 days                │  │
│  │ • Store predictions in database                          │  │
│  │ • Trigger reminders for high-risk patients               │  │
│  │                                                          │  │
│  │ Option B: Real-time Prediction                           │  │
│  │ • When appointment created/modified                      │  │
│  │ • Call model immediately                                 │  │
│  │ • Store prediction with appointment                      │  │
│  │ • Alert staff if risk > 60%                              │  │
│  │                                                          │  │
│  │ Option C: Hybrid                                         │  │
│  │ • Real-time for new appointments                         │  │
│  │ • Batch for existing appointments                        │  │
│  │                                                          │  │
│  │ Model Serving:                                           │  │
│  │ • Save as .pkl with XGBoost serialization                │  │
│  │ • Version control with timestamps                        │  │
│  │ • A/B test different models                              │  │
│  │ • Monitor prediction drift                               │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────┘
                            ↓
┌────────────────────────────────────────────────────────────────┐
│                   MODEL MONITORING LAYER                        │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ Monitoring KPIs:                                         │  │
│  │ • Prediction accuracy (online - after outcomes known)    │  │
│  │ • Model drift detection (feature distribution changes)   │  │
│  │ • Prediction distribution (monitor bias)                 │  │
│  │ • Inference latency (< 500ms target)                     │  │
│  │ • Model performance degradation (< 5% drop threshold)    │  │
│  │                                                          │  │
│  │ Retraining Schedule:                                     │  │
│  │ • Monthly: Full retraining with latest data              │  │
│  │ • Weekly: Quick validation on new appointments           │  │
│  │ • Daily: Monitor for concept drift                       │  │
│  │                                                          │  │
│  │ Alerts:                                                  │  │
│  │ • Model accuracy drops below 75%                         │  │
│  │ • Prediction latency exceeds 2 seconds                   │  │
│  │ • Significant feature distribution change                │  │
│  │ • Model not updated in > 30 days                         │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────┘
```

---

## 📈 Model Algorithm: XGBoost vs RandomForest

### Comparison & Selection

| Aspect | XGBoost | RandomForest |
|--------|---------|--------------|
| **Algorithm** | Gradient Boosting | Ensemble (Bagging) |
| **Training Time** | 🟡 Moderate | 🟢 Fast |
| **Prediction Speed** | 🟢 Fast | 🟢 Very Fast |
| **Memory Usage** | 🟡 Moderate | 🟡 High |
| **Accuracy** | 🟢 Excellent | 🟡 Good |
| **Interpretability** | 🟡 Moderate | 🟢 Good |
| **Hyperparameter Tuning** | 🔴 Complex | 🟡 Moderate |
| **Handles Imbalanced Data** | 🟢 Good | 🟡 Moderate |
| **Feature Importance** | 🟢 Excellent | 🟢 Good |

**Selected**: ✅ **XGBoost** for superior accuracy and handling imbalanced no-show data.

---

## 🔐 Security Architecture

### Authentication Flow

```
┌─────────────┐
│   User      │
└──────┬──────┘
       │ Sign in with Email
       ↓
┌────────────────────────┐
│  Firebase Auth         │
│  (Email verification)  │
└──────┬─────────────────┘
       │ Returns ID Token
       ↓
┌────────────────────────┐
│  Frontend Store        │
│  (Zustand Store)       │
│  - Firebase UID        │
│  - ID Token (JWT)      │
└──────┬─────────────────┘
       │ Authorization Header
       │ Bearer <ID_TOKEN>
       ↓
┌────────────────────────┐
│  Express Backend       │
│  Auth Middleware       │
│  (verifyFirebaseToken) │
└──────┬─────────────────┘
       │ Verify signature
       │ Check expiration
       │ Extract user_id
       ↓
┌────────────────────────┐
│  Route Handler         │
│  (Authenticated)       │
│  Can access user data  │
└────────────────────────┘
```

### Rate Limiting Strategy

```
Global Rate Limiter
├─ 100 requests / 15 minutes (per IP)
├─ Applies to unauthenticated requests
└─ Returns 429 Too Many Requests

Chat-Specific Rate Limiter
├─ 30 requests / 1 minute (per authenticated user)
├─ Prevents abuse of LLM/microservice
└─ Returns 429 with retry-after header

Auth Rate Limiter
├─ 5 login attempts / 15 minutes (per email)
├─ Prevents brute force attacks
└─ Locks account after 5 failures

Database Query Rate Limiter
├─ Implicit through app logic
├─ Batch inserts, query optimization
└─ Prevents database overload
```

---

## 🗄️ Database Query Patterns

### High-Traffic Queries (Optimized with Indexes)

```sql
-- Query 1: Get all appointments for practice (next 7 days)
-- Index: (practice_id, scheduled_date)
SELECT * FROM appointments
WHERE practice_id = $1 
  AND scheduled_date BETWEEN NOW() AND NOW() + INTERVAL '7 days'
  AND status = 'scheduled'
ORDER BY scheduled_date ASC;

-- Query 2: Get recent chat sessions for user
-- Index: (user_id, created_at DESC)
SELECT * FROM chat_sessions
WHERE user_id = $1
ORDER BY created_at DESC
LIMIT 50;

-- Query 3: Chat analytics for practice
-- View: practice_stats (aggregation)
SELECT * FROM practice_stats
WHERE practice_id = $1;

-- Query 4: Audit log retrieval (compliance)
-- Index: (practice_id, entity_type, created_at)
SELECT * FROM audit_logs
WHERE practice_id = $1 
  AND created_at >= NOW() - INTERVAL '90 days'
ORDER BY created_at DESC;
```

---

## ⚡ Scalability Strategy

### Horizontal Scaling

```
Load Balancer (nginx)
│
├─ Backend Pod 1 (Express)
├─ Backend Pod 2 (Express)
├─ Backend Pod 3 (Express)
└─ Backend Pod N (Express)
   │
   └─→ PostgreSQL (Primary)
       │
       ├─ Replica 1 (Read-only)
       └─ Replica 2 (Read-only)

Microservice (FastAPI)
│
├─ Service Pod 1
├─ Service Pod 2
├─ Service Pod 3
└─ Service Pod N
   │
   └─→ Cache (Redis)
       │
       └─ Session Store
```

### Caching Strategy

```
Layer 1: Browser Cache
├─ Static assets (images, CSS, JS)
└─ TTL: 30 days

Layer 2: CDN Cache
├─ Frontend (Firebase Hosting)
├─ API responses (cache-control headers)
└─ TTL: 5 minutes

Layer 3: Application Cache (Redis)
├─ Session data
├─ User preferences
├─ Frequently accessed data
└─ TTL: 1 hour

Layer 4: Database Query Cache
├─ Aggregate queries (practice_stats)
├─ Report data
└─ TTL: 1 hour
```

---

## 🔍 Monitoring & Observability

### Key Metrics to Track

```
Application Metrics
├─ Response time (p50, p95, p99)
├─ Error rate (5xx, 4xx)
├─ Throughput (requests/second)
├─ CPU usage
├─ Memory usage
└─ Active connections

Business Metrics
├─ Chat sessions/day
├─ Average conversation length
├─ User retention rate
├─ Appointment bookings (via chat)
├─ No-show prediction accuracy
└─ Revenue per user

LLM Metrics
├─ Token usage
├─ Average response time
├─ API error rate
├─ Cost per request
└─ Model version (active)

Database Metrics
├─ Query latency
├─ Slow queries
├─ Connection pool usage
├─ Disk usage
└─ Backup success rate
```

### Alerting Rules

```
CRITICAL ALERTS
├─ Error rate > 5% for 5 minutes
├─ Response time p99 > 2 seconds
├─ Database down
├─ LLM API down
└─ Disk usage > 90%

WARNING ALERTS
├─ Error rate > 2% for 10 minutes
├─ Response time p95 > 500ms
├─ Memory usage > 80%
├─ CPU usage > 75% for 5 minutes
└─ Model accuracy < 75%

INFO ALERTS
├─ Daily summary report
├─ Weekly performance review
├─ Monthly cost analysis
└─ Model retraining completed
```

---

## 🚀 Deployment Architecture

### Environment Configuration

```
Development (localhost)
├─ Frontend: http://localhost:3000
├─ Backend: http://localhost:3001
├─ Microservice: http://localhost:8000
├─ Database: PostgreSQL (Docker)
├─ Firebase: Emulator Suite
└─ LLM: OpenAI API (dev account)

Staging (Cloud)
├─ Frontend: Firebase Hosting (staging domain)
├─ Backend: Cloud Run (us-central1)
├─ Microservice: Cloud Run (us-central1)
├─ Database: Cloud SQL (small instance)
├─ Firebase: Staging project
└─ LLM: OpenAI API (staging account)

Production (Cloud)
├─ Frontend: Firebase Hosting (production domain)
├─ Backend: Cloud Run (auto-scaling)
├─ Microservice: Cloud Run (auto-scaling)
├─ Database: Cloud SQL (HA, backups)
├─ Firebase: Production project
├─ LLM: OpenAI API (prod account)
├─ CDN: Cloud CDN (caching)
└─ Load Balancer: Cloud Load Balancing
```

---

## 📊 System Requirements

### Infrastructure

```
Development
├─ CPU: 2 cores (local machine)
├─ RAM: 4GB
├─ Disk: 10GB
└─ Network: Broadband

Staging
├─ CPU: 2 vCPU (shared)
├─ RAM: 4GB
├─ Disk: 50GB
└─ Network: 10Mbps

Production
├─ CPU: 4 vCPU (dedicated)
├─ RAM: 16GB
├─ Disk: 200GB+
├─ Database: 8 vCPU, 32GB RAM
└─ Network: 100Mbps
```

### Performance Targets

```
Frontend
├─ Page load time: < 2 seconds
├─ TTI (Time to Interactive): < 3 seconds
├─ Lighthouse score: > 90
└─ Mobile score: > 85

Backend
├─ API response time: < 100ms (p95)
├─ Error rate: < 0.1%
├─ Uptime: > 99.9%
└─ Throughput: > 1000 req/s

Microservice
├─ Chat response time: < 3 seconds
├─ Intent detection: < 100ms
├─ Session lookup: < 10ms
└─ Error rate: < 0.5%

Database
├─ Query response time: < 50ms
├─ Connection pool utilization: < 80%
├─ Backup time: < 5 minutes
└─ Recovery time objective (RTO): < 1 hour
```

---

## 🎯 Future Architecture Enhancements

```
Phase 2 (Q1 2026)
├─ Video consultation support
├─ Real-time notifications (WebSocket)
├─ Mobile native apps (React Native)
└─ Analytics dashboard

Phase 3 (Q2 2026)
├─ Federated learning for privacy
├─ Advanced NLP models
├─ Predictive analytics
└─ Multi-language support

Phase 4 (Q3 2026)
├─ AI-powered diagnostics
├─ Insurance integration
├─ Payment processing
└─ SMS/Email automation
```

---

**Next Steps**: Continue to Task 6 (Product Strategy & Leadership)
