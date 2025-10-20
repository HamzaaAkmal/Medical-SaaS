-- schema.sql
-- PostgreSQL Schema for Dental SaaS Platform
-- Run this to create all tables

-- Enable extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================
-- Users & Authentication
-- ============================

CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) UNIQUE NOT NULL,
    firebase_uid VARCHAR(255) UNIQUE NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    phone VARCHAR(20),
    profile_image_url TEXT,
    role VARCHAR(50) DEFAULT 'patient', -- patient, staff, admin
    practice_id UUID,
    is_active BOOLEAN DEFAULT TRUE,
    is_verified BOOLEAN DEFAULT FALSE,
    verified_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_firebase_uid (firebase_uid),
    INDEX idx_practice_id (practice_id)
);

-- ============================
-- Practice Management
-- ============================

CREATE TABLE IF NOT EXISTS practices (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20),
    address TEXT,
    city VARCHAR(100),
    state VARCHAR(50),
    zip_code VARCHAR(10),
    timezone VARCHAR(50) DEFAULT 'America/New_York',
    logo_url TEXT,
    website VARCHAR(255),
    subscription_plan VARCHAR(50), -- free, pro, enterprise
    subscription_status VARCHAR(50), -- active, cancelled, expired
    subscription_started TIMESTAMP,
    subscription_ended TIMESTAMP,
    max_users INT DEFAULT 5,
    max_appointments_per_day INT DEFAULT 100,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_name (name),
    INDEX idx_email (email)
);

-- Add foreign key to users
ALTER TABLE users ADD CONSTRAINT fk_users_practice
    FOREIGN KEY (practice_id) REFERENCES practices(id) ON DELETE CASCADE;

-- ============================
-- Appointments
-- ============================

CREATE TABLE IF NOT EXISTS appointments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    practice_id UUID NOT NULL,
    patient_id UUID NOT NULL,
    dentist_id UUID,
    service_type VARCHAR(100) NOT NULL, -- cleaning, checkup, filling, root_canal, etc.
    status VARCHAR(50) DEFAULT 'scheduled', -- scheduled, completed, cancelled, no_show, rescheduled
    scheduled_date DATE NOT NULL,
    scheduled_time TIME NOT NULL,
    duration_minutes INT DEFAULT 30,
    appointment_datetime TIMESTAMP,
    end_time TIMESTAMP,
    location VARCHAR(255),
    notes TEXT,
    patient_notes TEXT,
    chat_session_id UUID,
    ai_scheduled BOOLEAN DEFAULT FALSE, -- scheduled via AI chatbot
    reminder_sent BOOLEAN DEFAULT FALSE,
    reminder_sent_at TIMESTAMP,
    created_by_id UUID, -- who created this (user_id or 'ai')
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    cancelled_at TIMESTAMP,
    cancellation_reason TEXT,
    FOREIGN KEY (practice_id) REFERENCES practices(id),
    FOREIGN KEY (patient_id) REFERENCES users(id),
    FOREIGN KEY (dentist_id) REFERENCES users(id),
    INDEX idx_practice_patient (practice_id, patient_id),
    INDEX idx_scheduled_date (scheduled_date),
    INDEX idx_status (status),
    INDEX idx_appointment_datetime (appointment_datetime)
);

-- ============================
-- Chat Sessions
-- ============================

CREATE TABLE IF NOT EXISTS chat_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL,
    practice_id UUID NOT NULL,
    title VARCHAR(255),
    status VARCHAR(50) DEFAULT 'active', -- active, archived, deleted
    message_count INT DEFAULT 0,
    last_message_at TIMESTAMP,
    metadata JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    archived_at TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (practice_id) REFERENCES practices(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_practice_id (practice_id),
    INDEX idx_created_at (created_at),
    INDEX idx_status (status)
);

-- ============================
-- Chat Messages
-- ============================

CREATE TABLE IF NOT EXISTS chat_messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    session_id UUID NOT NULL,
    user_id UUID,
    sender_type VARCHAR(50) DEFAULT 'user', -- user, bot, staff
    sender_id UUID, -- who sent (user_id or 'system')
    content TEXT NOT NULL,
    message_type VARCHAR(50) DEFAULT 'text', -- text, appointment_offer, information
    metadata JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (session_id) REFERENCES chat_sessions(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_session_id (session_id),
    INDEX idx_created_at (created_at),
    INDEX idx_sender_type (sender_type)
);

-- ============================
-- Services
-- ============================

CREATE TABLE IF NOT EXISTS services (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    practice_id UUID NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    duration_minutes INT DEFAULT 30,
    price DECIMAL(10, 2),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (practice_id) REFERENCES practices(id),
    INDEX idx_practice_id (practice_id),
    INDEX idx_name (name)
);

-- ============================
-- Availability/Slots
-- ============================

CREATE TABLE IF NOT EXISTS time_slots (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    practice_id UUID NOT NULL,
    dentist_id UUID,
    date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    duration_minutes INT DEFAULT 30,
    is_available BOOLEAN DEFAULT TRUE,
    booked_by_id UUID,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (practice_id) REFERENCES practices(id),
    FOREIGN KEY (dentist_id) REFERENCES users(id),
    FOREIGN KEY (booked_by_id) REFERENCES users(id),
    INDEX idx_practice_date (practice_id, date),
    INDEX idx_is_available (is_available)
);

-- ============================
-- Analytics & Metrics
-- ============================

CREATE TABLE IF NOT EXISTS chat_analytics (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    practice_id UUID NOT NULL,
    date DATE NOT NULL,
    total_conversations INT DEFAULT 0,
    total_messages INT DEFAULT 0,
    avg_response_time_ms INT,
    avg_message_length INT,
    appointments_scheduled INT DEFAULT 0,
    user_satisfaction_score DECIMAL(3, 2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (practice_id) REFERENCES practices(id),
    INDEX idx_practice_date (practice_id, date),
    UNIQUE (practice_id, date)
);

-- ============================
-- No-Show Predictions
-- ============================

CREATE TABLE IF NOT EXISTS appointment_predictions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    appointment_id UUID NOT NULL,
    no_show_probability DECIMAL(5, 2),
    prediction_timestamp TIMESTAMP,
    features JSONB,
    model_version VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id),
    INDEX idx_appointment_id (appointment_id),
    INDEX idx_prediction_timestamp (prediction_timestamp)
);

-- ============================
-- Audit Logs (HIPAA Compliance)
-- ============================

CREATE TABLE IF NOT EXISTS audit_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    practice_id UUID NOT NULL,
    user_id UUID,
    action VARCHAR(255) NOT NULL,
    resource_type VARCHAR(100),
    resource_id UUID,
    changes JSONB,
    ip_address VARCHAR(45),
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (practice_id) REFERENCES practices(id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    INDEX idx_practice_id (practice_id),
    INDEX idx_created_at (created_at),
    INDEX idx_resource (resource_type, resource_id)
);

-- ============================
-- Indexes for Performance
-- ============================

-- Create indexes on frequently queried fields
CREATE INDEX idx_users_active ON users(is_active, created_at);
CREATE INDEX idx_appointments_upcoming ON appointments(practice_id, scheduled_date) WHERE status = 'scheduled';
CREATE INDEX idx_chat_messages_recent ON chat_messages(session_id, created_at DESC);
CREATE INDEX idx_practices_active ON practices(is_active, created_at);

-- ============================
-- Views for Common Queries
-- ============================

-- Upcoming appointments (next 7 days)
CREATE OR REPLACE VIEW upcoming_appointments AS
SELECT 
    a.*,
    u.email as patient_email,
    u.phone as patient_phone,
    d.first_name as dentist_name,
    s.name as service_name,
    p.timezone
FROM appointments a
JOIN users u ON a.patient_id = u.id
LEFT JOIN users d ON a.dentist_id = d.id
LEFT JOIN services s ON a.service_type = s.name
LEFT JOIN practices p ON a.practice_id = p.id
WHERE a.scheduled_date BETWEEN CURRENT_DATE AND CURRENT_DATE + INTERVAL '7 days'
  AND a.status = 'scheduled'
ORDER BY a.appointment_datetime ASC;

-- Recent chat sessions
CREATE OR REPLACE VIEW recent_chat_sessions AS
SELECT 
    cs.*,
    u.email as user_email,
    COUNT(cm.id) as message_count
FROM chat_sessions cs
JOIN users u ON cs.user_id = u.id
LEFT JOIN chat_messages cm ON cs.id = cm.session_id
WHERE cs.status = 'active'
GROUP BY cs.id, u.email
ORDER BY cs.last_message_at DESC LIMIT 50;

-- Practice statistics
CREATE OR REPLACE VIEW practice_stats AS
SELECT 
    p.id,
    p.name,
    COUNT(DISTINCT u.id) as user_count,
    COUNT(DISTINCT a.id) as appointment_count,
    COUNT(DISTINCT CASE WHEN a.status = 'scheduled' THEN a.id END) as upcoming_appointments,
    COUNT(DISTINCT CASE WHEN a.status = 'no_show' THEN a.id END) as no_show_count,
    COUNT(DISTINCT cs.id) as active_sessions
FROM practices p
LEFT JOIN users u ON p.id = u.practice_id
LEFT JOIN appointments a ON p.id = a.practice_id
LEFT JOIN chat_sessions cs ON p.id = cs.practice_id AND cs.status = 'active'
GROUP BY p.id, p.name;

-- ============================
-- Triggers for Audit Logging
-- ============================

CREATE OR REPLACE FUNCTION audit_log_trigger()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO audit_logs (practice_id, user_id, action, resource_type, resource_id, changes)
    VALUES (
        NEW.practice_id,
        CURRENT_USER_ID(),
        TG_ARGV[0],
        TG_TABLE_NAME,
        NEW.id,
        row_to_json(NEW)
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create triggers on sensitive tables
CREATE TRIGGER audit_trigger_appointments
AFTER INSERT OR UPDATE OR DELETE ON appointments
FOR EACH ROW EXECUTE FUNCTION audit_log_trigger('APPOINTMENT_MODIFIED');

CREATE TRIGGER audit_trigger_users
AFTER INSERT OR UPDATE OR DELETE ON users
FOR EACH ROW EXECUTE FUNCTION audit_log_trigger('USER_MODIFIED');

-- ============================
-- Grants (HIPAA Security)
-- ============================

-- Create roles
CREATE ROLE patient_role;
CREATE ROLE dentist_role;
CREATE ROLE staff_role;
CREATE ROLE admin_role;

-- Grant permissions
GRANT SELECT ON appointments, chat_sessions, chat_messages TO patient_role;
GRANT SELECT, UPDATE ON users TO patient_role;
GRANT ALL PRIVILEGES ON appointments, time_slots, services TO dentist_role;
GRANT ALL PRIVILEGES ON practices, users, appointments, audit_logs TO admin_role;

-- ============================
-- Data Retention Policies
-- ============================

-- Archive old chat messages (older than 1 year)
-- Run monthly: DELETE FROM chat_messages WHERE created_at < CURRENT_DATE - INTERVAL '1 year';

-- Archive old audit logs (older than 7 years for HIPAA compliance)
-- Run monthly: DELETE FROM audit_logs WHERE created_at < CURRENT_DATE - INTERVAL '7 years';

COMMIT;
