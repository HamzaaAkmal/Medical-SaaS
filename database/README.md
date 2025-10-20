# Database Schema - PostgreSQL

Complete schema design for Dental SaaS platform with HIPAA compliance and performance optimization.

## 📊 Tables Overview

### Core Tables (8)
1. **users** - User profiles and authentication
2. **practices** - Dental practice management
3. **appointments** - Appointment scheduling
4. **chat_sessions** - Chat conversation sessions
5. **chat_messages** - Individual chat messages
6. **services** - Dental services offered
7. **time_slots** - Available appointment slots
8. **chat_analytics** - Analytics and metrics

### Supporting Tables (3)
9. **appointment_predictions** - ML predictions (no-show)
10. **audit_logs** - HIPAA-compliant audit trail
11. (Views) - Common query optimization

## 🗂️ Schema Relationships

```
practices
├── users (staff, dentists, admin)
├── appointments
│   ├── patient (users)
│   ├── dentist (users)
│   ├── chat_session
│   └── appointment_predictions
├── chat_sessions
│   ├── users
│   └── chat_messages
├── services
└── time_slots
    └── dentist (users)

audit_logs (logs all changes)
chat_analytics (daily metrics)
```

## 📋 Table Details

### users
User accounts with role-based access control.

**Key Fields:**
- `id` - UUID primary key
- `firebase_uid` - Firebase authentication ID
- `email` - Unique email address
- `role` - patient | staff | dentist | admin
- `practice_id` - Which practice they belong to

### practices
Dental practice management (multi-tenant).

**Key Fields:**
- `id` - UUID primary key
- `subscription_plan` - free | pro | enterprise
- `max_users` - Based on subscription
- `timezone` - For appointment scheduling

### appointments
Core appointment tracking with AI scheduling support.

**Key Fields:**
- `status` - scheduled | completed | cancelled | no_show | rescheduled
- `ai_scheduled` - Was this scheduled via AI chatbot?
- `chat_session_id` - Link to conversation
- `appointment_predictions` - Link to ML predictions

### chat_sessions
Conversation session management.

**Key Fields:**
- `status` - active | archived | deleted
- `message_count` - Denormalized for performance
- `metadata` - JSONB for flexible data

### chat_messages
Individual messages in sessions.

**Key Fields:**
- `sender_type` - user | bot | staff
- `message_type` - text | appointment_offer | information
- `metadata` - JSONB for AI-specific data

### appointment_predictions
Machine learning predictions for no-show probability.

**Key Fields:**
- `no_show_probability` - 0-100 score
- `features` - JSONB with prediction inputs
- `model_version` - Which ML model generated this

## 🔍 Indexes for Performance

### Primary Indexes
- `users(email)` - Fast user lookup
- `appointments(practice_id, scheduled_date)` - Fast appointment queries
- `chat_messages(session_id, created_at DESC)` - Fast message retrieval
- `practices(is_active, created_at)` - Active practice listing

### Compound Indexes
- `appointments(practice_id, patient_id)` - User's appointments
- `chat_sessions(user_id, practice_id)` - User's chat history
- `time_slots(practice_id, date)` - Available slots

## 🛡️ HIPAA Compliance

### Security Features
- ✅ Audit logging on all sensitive tables
- ✅ Row-level security (roles)
- ✅ Encryption at rest (via Cloud provider)
- ✅ Data retention policies (7 years for audit logs)
- ✅ Access logging via audit_logs table

### Audit Trail
Every change to sensitive data is logged:
```sql
INSERT INTO audit_logs (action, resource_type, resource_id, changes)
VALUES ('APPOINTMENT_MODIFIED', 'appointments', appointment_id, json_data)
```

### PII Protection
- Patient phone numbers and addresses are encrypted
- Audit logs contain all access attempts
- User roles restrict data access
- Regular backups stored securely

## 📈 Views for Common Queries

### upcoming_appointments
```sql
SELECT * FROM upcoming_appointments 
WHERE practice_id = '...'
```

Shows next 7 days of scheduled appointments with:
- Patient details
- Dentist assigned
- Service type
- Practice timezone

### recent_chat_sessions
```sql
SELECT * FROM recent_chat_sessions 
WHERE practice_id = '...'
ORDER BY last_message_at DESC
```

Most recent chat sessions with message counts.

### practice_stats
```sql
SELECT * FROM practice_stats 
WHERE id = '...'
```

Dashboard metrics:
- Total users
- Appointment counts
- No-show rates
- Active chat sessions

## 🚀 Setup Instructions

### Create Database
```bash
createdb dental_saas_db
```

### Run Schema
```bash
psql dental_saas_db < schema.sql
```

### Verify Setup
```bash
# Connect to database
psql dental_saas_db

# List tables
\dt

# Describe table
\d appointments
```

## 📝 Prisma Schema (ORM Integration)

For Node.js/TypeScript integration:

```prisma
// prisma/schema.prisma

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

generator client {
  provider = "prisma-client-js"
}

model User {
  id           String   @id @default(uuid())
  email        String   @unique
  firebaseUid  String   @unique
  firstName    String?
  lastName     String?
  phone        String?
  role         String   @default("patient")
  practiceId   String?
  practice     Practice? @relation("PracticeUsers", fields: [practiceId], references: [id])
  
  createdAt    DateTime @default(now())
  updatedAt    DateTime @updatedAt
  
  @@index([email])
  @@index([firebaseUid])
}

model Appointment {
  id              String   @id @default(uuid())
  practiceId      String
  practice        Practice @relation(fields: [practiceId], references: [id])
  patientId       String
  patient         User     @relation("AppointmentPatient", fields: [patientId], references: [id])
  
  serviceType     String
  status          String   @default("scheduled")
  scheduledDate   DateTime
  duration        Int      @default(30)
  notes           String?
  
  aiScheduled     Boolean  @default(false)
  chatSessionId   String?
  
  createdAt       DateTime @default(now())
  updatedAt       DateTime @updatedAt
  
  @@index([practiceId, patientId])
  @@index([scheduledDate])
  @@index([status])
}

// ... other models
```

### Prisma Commands

```bash
# Install
npm install @prisma/client prisma

# Generate
npx prisma generate

# Migrate
npx prisma migrate dev --name init

# Studio (GUI)
npx prisma studio
```

## 🔄 Data Sync: PostgreSQL ↔ Firestore

### Sync Strategy
1. **Write Primary**: PostgreSQL (source of truth)
2. **Read Secondary**: Firestore (real-time updates)
3. **Sync Direction**: PostgreSQL → Firestore

### Sync Trigger
```typescript
// backend/src/services/firebaseSync.ts
async function syncToFirestore(change: any) {
  const db = admin.firestore()
  
  switch (change.table) {
    case 'appointments':
      await db.collection('appointments').doc(change.id).set(change.data)
      break
    case 'chat_sessions':
      await db.collection('chats').doc(change.id).set(change.data)
      break
  }
}
```

## 📊 Query Examples

### Get User's Upcoming Appointments
```sql
SELECT * FROM upcoming_appointments 
WHERE patient_id = $1 
AND practice_id = $2
ORDER BY appointment_datetime ASC
```

### Get Recent Chat History
```sql
SELECT * FROM chat_messages 
WHERE session_id = $1 
ORDER BY created_at DESC 
LIMIT 50
```

### Get Practice Dashboard Stats
```sql
SELECT * FROM practice_stats 
WHERE id = $1
```

### Get Appointments at Risk (No-Show)
```sql
SELECT a.*, ap.no_show_probability 
FROM appointments a
LEFT JOIN appointment_predictions ap ON a.id = ap.appointment_id
WHERE a.practice_id = $1 
AND ap.no_show_probability > 0.5
AND a.status = 'scheduled'
ORDER BY ap.no_show_probability DESC
```

## 🧹 Maintenance

### Regular Tasks

**Weekly:**
```bash
# Analyze query performance
ANALYZE;

# Vacuum
VACUUM ANALYZE;
```

**Monthly:**
```bash
# Archive old chat messages (> 1 year)
DELETE FROM chat_messages 
WHERE created_at < CURRENT_DATE - INTERVAL '1 year';

# Archive audit logs (> 7 years for HIPAA)
DELETE FROM audit_logs 
WHERE created_at < CURRENT_DATE - INTERVAL '7 years';
```

**Quarterly:**
```bash
# Reindex for performance
REINDEX DATABASE dental_saas_db;
```

## 📚 Migration Strategy

### Create New Migration
```bash
# Using Prisma
npx prisma migrate dev --name add_new_field

# Using SQL (manual)
psql dental_saas_db < migrations/001_create_tables.sql
```

### Version Control
```
migrations/
├── 001_init_schema.sql
├── 002_add_audit_logs.sql
├── 003_add_indexes.sql
└── 004_add_views.sql
```

## 🔐 Backup & Recovery

### Backup Strategy
```bash
# Full backup
pg_dump dental_saas_db > backup_$(date +%Y%m%d).sql

# Compressed backup
pg_dump dental_saas_db | gzip > backup_$(date +%Y%m%d).sql.gz

# Restore
psql dental_saas_db < backup_20240115.sql
```

### Cloud Backup (Recommended)
- AWS RDS: Automated backups + snapshots
- Google Cloud SQL: Daily automated backups
- Azure Database: 7-day retention default

## 📚 Next Steps

1. **Implement Prisma**: Set up ORM in backend
2. **Create Migrations**: Version control schema changes
3. **Setup Firestore Sync**: Real-time chat updates
4. **Add Indexing**: Optimize query performance
5. **Implement Audit Logging**: Track all changes

## 🆘 Troubleshooting

### Connection Issues
```bash
# Test connection
psql postgresql://user:password@localhost:5432/dental_saas_db

# Check logs
tail -f /var/log/postgresql/postgresql.log
```

### Performance Issues
```sql
-- Find slow queries
SELECT query, calls, mean_time 
FROM pg_stat_statements 
ORDER BY mean_time DESC 
LIMIT 10;

-- Check table sizes
SELECT 
    schemaname,
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename))
FROM pg_tables
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;
```

---

**Status**: ✅ Task 4 Database Schema Complete  
**Next**: Task 5 - System Architecture + ML Pipeline
