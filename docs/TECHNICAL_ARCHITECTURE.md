# AI-Powered Dental SaaS - Technical Architecture

## System Overview

This document describes the complete technical architecture for an AI-integrated dental CRM platform built as a comprehensive SaaS solution.

## 1. Architectural Design

### 1.1 Technology Stack

#### **Frontend Layer**
- **Framework**: Next.js 14 (React 18)
- **Styling**: Tailwind CSS with PostCSS
- **State Management**: Zustand (lightweight, TypeScript-native)
- **Authentication**: Firebase Authentication
- **HTTP Client**: Axios with interceptor middleware
- **Real-time Notifications**: React Hot Toast
- **Type Safety**: TypeScript 5.3

**Rationale**: Next.js provides built-in SSR/SSG for SEO, automatic code splitting, and seamless API routes. Zustand reduces boilerplate compared to Redux while maintaining performance. Firebase handles authentication without backend complexity.

#### **Backend API Layer**
- **Framework**: Express.js with Node.js 18+
- **Language**: TypeScript with strict type checking
- **Authentication**: JWT + Firebase Admin SDK
- **Rate Limiting**: express-rate-limit with Redis backend
- **Logging**: Winston with structured logs
- **Security**: Helmet for HTTP headers, CORS middleware
- **Input Validation**: express-validator with custom middleware
- **API Documentation**: OpenAPI/Swagger integration

**Rationale**: Express provides minimalist yet powerful routing. TypeScript ensures type safety across endpoints. JWT enables stateless authentication at scale. Helmet mitigates common security vulnerabilities.

#### **AI/Chatbot Microservice**
- **Framework**: FastAPI (async-first Python framework)
- **Async Runtime**: Uvicorn
- **LangChain Integration**: For LLM orchestration and prompt management
- **LLM Providers**: OpenAI (GPT-4), Anthropic (Claude), or open-source (Mistral/LLaMA)
- **Session Management**: Redis-backed conversation state
- **Structured Logging**: Python logging with JSON output
- **API Validation**: Pydantic with async validators

**Rationale**: FastAPI provides automatic OpenAPI documentation and superior performance for Python async code. LangChain abstracts LLM complexity and enables prompt chaining. Redis ensures session persistence for scalability.

#### **Database Layer**
- **Primary Database**: PostgreSQL 15+
- **Connection Pool**: pg-pool for Node.js backend
- **Caching Layer**: Redis for sessions and rate limiting
- **Search**: PostgreSQL full-text search (initially), ElasticSearch for scale
- **Backup**: Automated PostgreSQL WAL archival to S3

**Rationale**: PostgreSQL provides JSONB for flexible metadata, built-in full-text search, and strong ACID compliance. Redis improves session performance and enables real-time data structures.

### 1.2 System Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                    Client Layer                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│  │   Browser    │  │   Mobile     │  │   Desktop    │       │
│  │ (Next.js)    │  │     App      │  │   App        │       │
│  └──────────────┘  └──────────────┘  └──────────────┘       │
└─────────────────┬──────────────────────────────────────────┘
                  │ HTTPS/WSS
┌─────────────────┴──────────────────────────────────────────┐
│            API Gateway / Load Balancer                      │
│    (CloudFront + Application Load Balancer)                │
└─────────────────┬──────────────────────────────────────────┘
                  │
        ┌─────────┴────────────┐
        │                      │
┌───────▼────────┐  ┌─────────▼──────────────┐
│  Backend API   │  │  AI Microservice       │
│  (Express)     │  │  (FastAPI)             │
│  - Auth/JWT    │  │  - LangChain           │
│  - CRUD Ops    │  │  - LLM Orchestration   │
│  - Rate Limit  │  │  - Session Management  │
└───────┬────────┘  └─────────┬──────────────┘
        │                     │
        │    ┌────────────────┘
        │    │
┌───────▼────▼──────────────────────────────┐
│        Data Layer                          │
│  ┌──────────────────────────────────────┐ │
│  │  PostgreSQL (Primary Database)       │ │
│  │  - Users & Auth                      │ │
│  │  - Appointments                      │ │
│  │  - Chat Sessions & Messages          │ │
│  │  - Practice Configuration            │ │
│  └──────────────────────────────────────┘ │
│  ┌──────────────────────────────────────┐ │
│  │  Redis (Cache & Session Store)       │ │
│  │  - Session State                     │ │
│  │  - Rate Limit Counters               │ │
│  │  - Conversation Context              │ │
│  └──────────────────────────────────────┘ │
└────────────────────────────────────────────┘
        │
┌───────▼─────────────────────────┐
│  External Services              │
│  - Firebase Authentication      │
│  - OpenAI/Anthropic APIs        │
│  - Email Service (SendGrid)     │
│  - SMS Service (Twilio)         │
│  - S3 for Backups               │
└─────────────────────────────────┘
```

### 1.3 Deployment Architecture

#### **Cloud Infrastructure: AWS**

```
AWS Account
├── VPC (Virtual Private Cloud)
│   ├── Public Subnets
│   │   └── Application Load Balancer
│   │
│   ├── Private Subnets
│   │   ├── ECS Cluster (Backend)
│   │   │   ├── Express Service (Multi-container)
│   │   │   └── FastAPI Service (Multi-container)
│   │   │
│   │   └── RDS PostgreSQL
│   │       ├── Primary DB
│   │       └── Read Replica
│   │
│   └── ElastiCache (Redis)
│       └── Redis Cluster
│
├── S3 Buckets
│   ├── Application Backups
│   ├── Chat Logs Archive
│   └── Static Assets (CloudFront origin)
│
├── CloudFront (CDN)
│   └── Global content distribution
│
├── CloudWatch
│   ├── Logs Aggregation
│   ├── Metrics & Dashboards
│   └── Alarms & Notifications
│
└── Secrets Manager
    ├── Database Credentials
    ├── API Keys (OpenAI, Anthropic)
    └── JWT Secrets
```

#### **Container Orchestration**

```dockerfile
# Backend Container
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY dist ./dist
EXPOSE 3000
CMD ["node", "dist/index.js"]

# AI Microservice Container
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY src ./src
EXPOSE 8000
CMD ["uvicorn", "src.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

### 1.4 CI/CD Pipeline

```yaml
# GitHub Actions Pipeline
name: Deploy

on: [push, pull_request]

jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v3
      
      - name: Build Frontend
        run: |
          cd frontend
          npm ci
          npm run build
          npm run type-check
          npm run lint
      
      - name: Build Backend
        run: |
          cd backend
          npm ci
          npm run build
          npm run type-check
          npm run lint
      
      - name: Build Microservice
        run: |
          cd microservice
          pip install -r requirements.txt
          python -m pytest tests/
      
      - name: Push to ECR
        run: |
          aws ecr get-login-password | docker login
          docker build -t backend:latest backend/
          docker tag backend:latest $ECR_REGISTRY/$ECR_REPO:$IMAGE_TAG
          docker push $ECR_REGISTRY/$ECR_REPO:$IMAGE_TAG
      
      - name: Deploy to ECS
        run: |
          aws ecs update-service --cluster $CLUSTER_NAME \
            --service backend-service \
            --force-new-deployment
```

### 1.5 Security Architecture

#### **Authentication Flow**
```
User Login
    ↓
Firebase Auth (client-side)
    ↓
Exchange ID Token for JWT (Backend)
    ↓
JWT Issued with:
  - User ID
  - Practice ID
  - Role/Permissions
  - Expiry (15 min)
  - Refresh Token (7 days)
    ↓
Stored in httpOnly Cookie
    ↓
All subsequent requests include JWT
    ↓
Backend validates JWT signature + expiry
    ↓
Request authorized → Access granted
```

#### **API Security Layers**
1. **HTTPS/TLS**: All communications encrypted
2. **CORS**: Strict origin validation
3. **CSRF Protection**: SameSite cookies
4. **Rate Limiting**: 100 req/min per IP, 1000 req/min per user
5. **Input Validation**: Pydantic schemas, express-validator
6. **SQL Injection Prevention**: Parameterized queries (node-pg)
7. **XSS Prevention**: Content Security Policy headers
8. **API Key Rotation**: 90-day rotation policy

### 1.6 Data Flow: Appointment Scheduling

```
User Message (Chat)
    ↓
Frontend sends to Backend: POST /api/chat
    ↓
Backend validates JWT + rate limit
    ↓
Backend forwards to Microservice: POST /api/chat
    ↓
Microservice:
  1. Retrieves session history from Redis
  2. Constructs LangChain prompt
  3. Calls OpenAI/Anthropic API
  4. Processes appointment intent (regex + LLM)
  5. Stores conversation in Redis
  6. Returns response + metadata
    ↓
Backend:
  1. Logs interaction to PostgreSQL
  2. If appointment detected: creates record
  3. Sends confirmation to user
  4. Triggers email notification
    ↓
Frontend:
  1. Updates UI with response
  2. Shows appointment confirmation
  3. Updates calendar view
```

## 2. Scalability Considerations

### 2.1 Horizontal Scaling

**Backend Services**
- Stateless Express API (scale behind load balancer)
- Each instance handles independent requests
- Shared database + Redis for state

**AI Microservice**
- Async FastAPI workers (Gunicorn + Uvicorn)
- Queue-based request processing for high load
- LLM API calls cached at Redis level

**Database**
- Read replicas for SELECT-heavy queries
- Connection pooling (max 20 connections per container)
- Sharding by practice_id for future multi-tenancy scaling

### 2.2 Performance Optimization

| Component | Strategy |
|-----------|----------|
| Frontend | Code splitting, lazy loading, image optimization, CDN caching |
| Backend | API response caching (30s), query optimization, database indexing |
| Microservice | Conversation context caching, LLM response streaming |
| Database | Indexed queries, materialized views for analytics |
| Static Assets | CloudFront CDN with 1-year cache headers |

### 2.3 Load Testing Targets

```
Expected Load:
- 100 concurrent users
- 1000 daily active users
- 5000 appointments/day
- 50 messages/min during peak

Performance SLAs:
- API response time: < 200ms (p95)
- Chat response time: < 2s (p95)
- Database query time: < 50ms (p95)
- Page load time: < 2s (p95)
```

## 3. Monitoring & Observability

### 3.1 Metrics Collection

```yaml
Application Metrics:
  - Request rate & latency (per endpoint)
  - Error rate & types
  - Database query performance
  - LLM API latency
  - Cache hit ratio
  - Session count

Infrastructure Metrics:
  - CPU/Memory utilization
  - Disk I/O
  - Network bandwidth
  - Container health
  - Database connections

Business Metrics:
  - Appointments scheduled (daily)
  - Chatbot usage (messages/day)
  - Session duration
  - User retention
```

### 3.2 Logging Strategy

```
Application Logs:
  - JSON structured format
  - Correlation IDs for request tracing
  - Aggregated in CloudWatch
  - Retention: 30 days (hot), 1 year (S3)

Access Logs:
  - ALB logs to S3
  - CloudFront logs to S3
  - Retention: 90 days

Security Logs:
  - Authentication attempts
  - Authorization failures
  - Rate limit violations
  - Retention: 1 year (compliance)
```

### 3.3 Alerting

```
Critical Alerts:
- API error rate > 5%
- API latency p95 > 500ms
- Database connection errors
- Out of memory errors
- LLM API failures

Warning Alerts:
- API latency p95 > 300ms
- Cache hit ratio < 60%
- Disk usage > 80%
- Database replicas lagging > 10s
```

## 4. Disaster Recovery

### 4.1 Backup Strategy

```
Database Backups:
  - Automated daily backups (full)
  - Point-in-time recovery up to 35 days
  - Backup retention: 90 days in S3
  - Cross-region replication for disaster recovery

Application State:
  - Redis persistence (RDB) every 15 minutes
  - Redis persistence (AOF) for real-time durability
  - Session state reconstructable from chat logs

Configuration Backups:
  - Infrastructure as Code (Terraform)
  - Versioned in Git
  - Change tracking with notifications
```

### 4.2 Recovery Procedures

| Scenario | RTO | RPO | Procedure |
|----------|-----|-----|-----------|
| Database corruption | 1 hour | 1 hour | Restore from daily backup |
| API service failure | 5 min | 5 min | Auto-failover to standby region |
| Redis data loss | 15 min | 15 min | Restore from RDB snapshot |
| Complete region failure | 4 hours | 1 hour | Failover to secondary region |

## 5. Cost Optimization

### 5.1 AWS Cost Breakdown (Monthly, 100k users)

| Service | Estimated Cost | Optimization |
|---------|-----------------|---------------|
| ECS Fargate | $800 | Reserved capacity discounts |
| RDS PostgreSQL | $400 | Read replicas only on demand |
| ElastiCache Redis | $150 | T3 instance class (burstable) |
| S3 & Backups | $100 | Glacier transition after 30 days |
| CloudFront | $200 | Origin shield, compression |
| Data Transfer | $150 | CloudFront reduces egress |
| **Total** | **~$1,800** | **~$0.018 per user** |

### 5.2 Cost Reduction Strategies

1. **Compute**: Auto-scaling based on CPU utilization
2. **Database**: Read replicas only during peak hours
3. **Cache**: TTL optimization to reduce database load
4. **CDN**: Origin shield to improve cache hit ratio
5. **Storage**: Intelligent tiering for logs and backups

## 6. Compliance & Data Governance

### 6.1 HIPAA Compliance

✅ **Data Encryption**
- In-transit: TLS 1.3 on all connections
- At-rest: AWS KMS encryption for RDS, S3

✅ **Access Controls**
- Role-based access control (RBAC)
- Multi-factor authentication for staff
- Audit trail for all PHI access

✅ **Data Retention**
- Patient records retained per HIPAA (minimum 6 years)
- Appointment history archived after 7 years
- Automatic data purging for deleted accounts

### 6.2 Data Processing Agreement (DPA)

Ensures BAA compliance with:
- AWS (as infrastructure provider)
- OpenAI/Anthropic (as third-party LLM providers)
- SendGrid (email service)
- Twilio (SMS service)

## 7. Technology Stack Recommendations Summary

| Layer | Primary | Fallback | Justification |
|-------|---------|----------|---------------|
| Frontend | Next.js 14 | Vue 3 | Enterprise-grade, SEO, performance |
| Backend | Express + Node.js | Python FastAPI | JavaScript ecosystem, rapid development |
| AI/LLM | FastAPI + LangChain | LLM framework | Python standard for ML, async-first |
| Database | PostgreSQL | MongoDB | ACID, JSON support, strong compliance |
| Cache | Redis | Memcached | Persistence, data structures, clustering |
| CDN | CloudFront | Cloudflare | AWS integrated, global edge locations |
| Container | Docker | Podman | Industry standard, widespread adoption |
| Orchestration | ECS Fargate | EKS, Nomad | Managed service, lower operational burden |

---

**Document Version**: 1.0  
**Last Updated**: October 2025  
**Architecture Review**: Quarterly  
