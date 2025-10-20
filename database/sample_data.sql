-- Dental SaaS Database - Sample Data Initialization
-- Run this AFTER schema.sql to populate demo data

-- ============================
-- Sample Practices
-- ============================

INSERT INTO practices (name, email, phone, address, city, state, zip_code, timezone, subscription_plan, subscription_status)
VALUES 
    ('Smile Dental Care', 'contact@smiledental.com', '555-0100', '123 Main St', 'San Francisco', 'CA', '94102', 'America/Los_Angeles', 'pro', 'active'),
    ('Bright Teeth Clinic', 'hello@brightteeth.com', '555-0101', '456 Oak Ave', 'New York', 'NY', '10001', 'America/New_York', 'enterprise', 'active'),
    ('Family Dentistry Plus', 'info@familydent.com', '555-0102', '789 Pine Rd', 'Austin', 'TX', '78701', 'America/Chicago', 'pro', 'active'),
    ('Emergency Dental 24/7', 'emergency@dentalhours.com', '555-0103', '321 Emergency Ln', 'Miami', 'FL', '33101', 'America/New_York', 'free', 'active'),
    ('Cosmetic & Implants LLC', 'aesthetics@cosmeticdental.com', '555-0104', '654 Beauty Blvd', 'Los Angeles', 'CA', '90001', 'America/Los_Angeles', 'enterprise', 'active');

-- ============================
-- Sample Users (Dentists, Staff, Patients)
-- ============================

-- Dentists
INSERT INTO users (email, firebase_uid, first_name, last_name, phone, role, practice_id, is_verified, created_at)
SELECT 
    'dr.smith@smiledental.com',
    'firebase-dr-smith-001',
    'Robert',
    'Smith',
    '555-1001',
    'dentist',
    (SELECT id FROM practices WHERE email = 'contact@smiledental.com'),
    true,
    NOW() - INTERVAL '180 days'
UNION ALL
SELECT 
    'dr.johnson@brightteeth.com',
    'firebase-dr-johnson-001',
    'Sarah',
    'Johnson',
    '555-1002',
    'dentist',
    (SELECT id FROM practices WHERE email = 'hello@brightteeth.com'),
    true,
    NOW() - INTERVAL '150 days'
UNION ALL
SELECT 
    'dr.williams@familydent.com',
    'firebase-dr-williams-001',
    'Michael',
    'Williams',
    '555-1003',
    'dentist',
    (SELECT id FROM practices WHERE email = 'info@familydent.com'),
    true,
    NOW() - INTERVAL '120 days'
UNION ALL
-- Staff
SELECT 
    'receptionist@smiledental.com',
    'firebase-staff-001',
    'Emma',
    'Rodriguez',
    '555-2001',
    'staff',
    (SELECT id FROM practices WHERE email = 'contact@smiledental.com'),
    true,
    NOW() - INTERVAL '90 days'
UNION ALL
SELECT 
    'hygienist@brightteeth.com',
    'firebase-staff-002',
    'James',
    'Brown',
    '555-2002',
    'staff',
    (SELECT id FROM practices WHERE email = 'hello@brightteeth.com'),
    true,
    NOW() - INTERVAL '60 days';

-- Patients (20 sample patients across practices)
INSERT INTO users (email, firebase_uid, first_name, last_name, phone, role, practice_id, is_verified, created_at)
SELECT 
    'patient1@email.com',
    'firebase-patient-001',
    'Alice',
    'Thompson',
    '555-3001',
    'patient',
    (SELECT id FROM practices WHERE email = 'contact@smiledental.com'),
    true,
    NOW() - INTERVAL '365 days'
UNION ALL
SELECT 
    'patient2@email.com',
    'firebase-patient-002',
    'Bob',
    'Anderson',
    '555-3002',
    'patient',
    (SELECT id FROM practices WHERE email = 'contact@smiledental.com'),
    true,
    NOW() - INTERVAL '300 days'
UNION ALL
SELECT 
    'patient3@email.com',
    'firebase-patient-003',
    'Carol',
    'Martinez',
    '555-3003',
    'patient',
    (SELECT id FROM practices WHERE email = 'hello@brightteeth.com'),
    true,
    NOW() - INTERVAL '180 days'
UNION ALL
SELECT 
    'patient4@email.com',
    'firebase-patient-004',
    'David',
    'Taylor',
    '555-3004',
    'patient',
    (SELECT id FROM practices WHERE email = 'hello@brightteeth.com'),
    true,
    NOW() - INTERVAL '90 days'
UNION ALL
SELECT 
    'patient5@email.com',
    'firebase-patient-005',
    'Evelyn',
    'White',
    '555-3005',
    'patient',
    (SELECT id FROM practices WHERE email = 'info@familydent.com'),
    true,
    NOW() - INTERVAL '45 days'
UNION ALL
SELECT 
    'patient6@email.com',
    'firebase-patient-006',
    'Frank',
    'Harris',
    '555-3006',
    'patient',
    (SELECT id FROM practices WHERE email = 'info@familydent.com'),
    true,
    NOW() - INTERVAL '30 days'
UNION ALL
SELECT 
    'patient7@email.com',
    'firebase-patient-007',
    'Grace',
    'Lewis',
    '555-3007',
    'patient',
    (SELECT id FROM practices WHERE email = 'contact@smiledental.com'),
    true,
    NOW() - INTERVAL '20 days'
UNION ALL
SELECT 
    'patient8@email.com',
    'firebase-patient-008',
    'Henry',
    'Clark',
    '555-3008',
    'patient',
    (SELECT id FROM practices WHERE email = 'hello@brightteeth.com'),
    true,
    NOW() - INTERVAL '15 days'
UNION ALL
SELECT 
    'patient9@email.com',
    'firebase-patient-009',
    'Isabella',
    'Robinson',
    '555-3009',
    'patient',
    (SELECT id FROM practices WHERE email = 'info@familydent.com'),
    true,
    NOW() - INTERVAL '10 days'
UNION ALL
SELECT 
    'patient10@email.com',
    'firebase-patient-010',
    'John',
    'Walker',
    '555-3010',
    'patient',
    (SELECT id FROM practices WHERE email = 'contact@smiledental.com'),
    true,
    NOW() - INTERVAL '5 days';

-- ============================
-- Sample Services
-- ============================

INSERT INTO services (practice_id, name, description, duration_minutes, price, is_active)
SELECT 
    p.id,
    'Routine Cleaning',
    'Professional teeth cleaning and polishing',
    30,
    75.00,
    true
FROM practices p WHERE p.email = 'contact@smiledental.com'
UNION ALL
SELECT 
    p.id,
    'Dental Checkup',
    'Comprehensive oral examination and diagnosis',
    20,
    50.00,
    true
FROM practices p WHERE p.email = 'contact@smiledental.com'
UNION ALL
SELECT 
    p.id,
    'Teeth Whitening',
    'Professional in-office whitening treatment',
    60,
    200.00,
    true
FROM practices p WHERE p.email = 'contact@smiledental.com'
UNION ALL
SELECT 
    p.id,
    'Root Canal',
    'Endodontic treatment for tooth decay',
    90,
    800.00,
    true
FROM practices p WHERE p.email = 'hello@brightteeth.com'
UNION ALL
SELECT 
    p.id,
    'Dental Implant',
    'Implant placement and restoration',
    120,
    2500.00,
    true
FROM practices p WHERE p.email = 'hello@brightteeth.com'
UNION ALL
SELECT 
    p.id,
    'Emergency Extraction',
    'Emergency tooth extraction service',
    45,
    300.00,
    true
FROM practices p WHERE p.email = 'emergency@dentalhours.com';

-- ============================
-- Sample Appointments (Mix of statuses)
-- ============================

INSERT INTO appointments (practice_id, patient_id, dentist_id, service_type, status, scheduled_date, scheduled_time, duration_minutes, location, notes, ai_scheduled)
SELECT 
    p.id,
    (SELECT id FROM users WHERE email = 'patient1@email.com'),
    (SELECT id FROM users WHERE email = 'dr.smith@smiledental.com'),
    'Routine Cleaning',
    'completed',
    CURRENT_DATE - INTERVAL '5 days',
    '09:00:00',
    30,
    'San Francisco Main Clinic',
    'Patient was satisfied with cleaning',
    false
FROM practices p WHERE p.email = 'contact@smiledental.com'
UNION ALL
SELECT 
    p.id,
    (SELECT id FROM users WHERE email = 'patient2@email.com'),
    (SELECT id FROM users WHERE email = 'dr.smith@smiledental.com'),
    'Dental Checkup',
    'scheduled',
    CURRENT_DATE + INTERVAL '2 days',
    '10:30:00',
    20,
    'San Francisco Main Clinic',
    'Routine checkup, follow-up on previous filling',
    false
FROM practices p WHERE p.email = 'contact@smiledental.com'
UNION ALL
SELECT 
    p.id,
    (SELECT id FROM users WHERE email = 'patient7@email.com'),
    (SELECT id FROM users WHERE email = 'dr.smith@smiledental.com'),
    'Teeth Whitening',
    'scheduled',
    CURRENT_DATE + INTERVAL '7 days',
    '14:00:00',
    60,
    'San Francisco Main Clinic',
    'Whitening for cosmetic purposes',
    true
FROM practices p WHERE p.email = 'contact@smiledental.com'
UNION ALL
SELECT 
    p.id,
    (SELECT id FROM users WHERE email = 'patient3@email.com'),
    (SELECT id FROM users WHERE email = 'dr.johnson@brightteeth.com'),
    'Root Canal',
    'no_show',
    CURRENT_DATE - INTERVAL '10 days',
    '15:00:00',
    90,
    'New York Manhattan Office',
    'Patient no-showed without cancellation',
    false
FROM practices p WHERE p.email = 'hello@brightteeth.com'
UNION ALL
SELECT 
    p.id,
    (SELECT id FROM users WHERE email = 'patient4@email.com'),
    (SELECT id FROM users WHERE email = 'dr.johnson@brightteeth.com'),
    'Dental Implant',
    'scheduled',
    CURRENT_DATE + INTERVAL '14 days',
    '11:00:00',
    120,
    'New York Manhattan Office',
    'First stage of implant procedure',
    true
FROM practices p WHERE p.email = 'hello@brightteeth.com'
UNION ALL
SELECT 
    p.id,
    (SELECT id FROM users WHERE email = 'patient5@email.com'),
    (SELECT id FROM users WHERE email = 'dr.williams@familydent.com'),
    'Routine Cleaning',
    'scheduled',
    CURRENT_DATE + INTERVAL '1 day',
    '09:00:00',
    30,
    'Austin Family Clinic',
    'Regular cleaning appointment',
    false
FROM practices p WHERE p.email = 'info@familydent.com'
UNION ALL
SELECT 
    p.id,
    (SELECT id FROM users WHERE email = 'patient6@email.com'),
    (SELECT id FROM users WHERE email = 'dr.williams@familydent.com'),
    'Dental Checkup',
    'rescheduled',
    CURRENT_DATE + INTERVAL '21 days',
    '13:30:00',
    20,
    'Austin Family Clinic',
    'Rescheduled from previous week',
    false
FROM practices p WHERE p.email = 'info@familydent.com'
UNION ALL
SELECT 
    p.id,
    (SELECT id FROM users WHERE email = 'patient9@email.com'),
    (SELECT id FROM users WHERE email = 'dr.williams@familydent.com'),
    'Emergency Extraction',
    'scheduled',
    CURRENT_DATE + INTERVAL '3 days',
    '16:00:00',
    45,
    'Austin Family Clinic',
    'Emergency appointment for tooth extraction',
    false
FROM practices p WHERE p.email = 'info@familydent.com';

-- ============================
-- Sample Chat Sessions
-- ============================

INSERT INTO chat_sessions (user_id, practice_id, title, status, message_count, last_message_at, metadata)
SELECT 
    (SELECT id FROM users WHERE email = 'patient1@email.com'),
    (SELECT id FROM practices WHERE email = 'contact@smiledental.com'),
    'Appointment Scheduling',
    'archived',
    8,
    NOW() - INTERVAL '3 days',
    '{"source": "website", "device": "mobile", "completed": true}'::jsonb
UNION ALL
SELECT 
    (SELECT id FROM users WHERE email = 'patient2@email.com'),
    (SELECT id FROM practices WHERE email = 'contact@smiledental.com'),
    'Service Inquiry',
    'active',
    3,
    NOW() - INTERVAL '2 hours',
    '{"source": "website", "device": "desktop", "completed": false}'::jsonb
UNION ALL
SELECT 
    (SELECT id FROM users WHERE email = 'patient7@email.com'),
    (SELECT id FROM practices WHERE email = 'contact@smiledental.com'),
    'Teeth Whitening Booking',
    'active',
    5,
    NOW() - INTERVAL '30 minutes',
    '{"source": "website", "device": "mobile", "completed": true}'::jsonb
UNION ALL
SELECT 
    (SELECT id FROM users WHERE email = 'patient3@email.com'),
    (SELECT id FROM practices WHERE email = 'hello@brightteeth.com'),
    'Root Canal Information',
    'archived',
    12,
    NOW() - INTERVAL '10 days',
    '{"source": "website", "device": "desktop", "completed": false}'::jsonb
UNION ALL
SELECT 
    (SELECT id FROM users WHERE email = 'patient4@email.com'),
    (SELECT id FROM practices WHERE email = 'hello@brightteeth.com'),
    'Implant Consultation',
    'active',
    9,
    NOW() - INTERVAL '1 hour',
    '{"source": "website", "device": "mobile", "completed": false}'::jsonb;

-- ============================
-- Sample Chat Messages
-- ============================

INSERT INTO chat_messages (session_id, user_id, sender_type, content, message_type, created_at)
SELECT 
    (SELECT id FROM chat_sessions WHERE title = 'Appointment Scheduling' LIMIT 1),
    (SELECT id FROM users WHERE email = 'patient1@email.com'),
    'user',
    'Hi, I would like to schedule a cleaning appointment',
    'text',
    NOW() - INTERVAL '3 days'
UNION ALL
SELECT 
    (SELECT id FROM chat_sessions WHERE title = 'Appointment Scheduling' LIMIT 1),
    NULL,
    'bot',
    'Hello! I''d be happy to help you schedule a cleaning. We have availability on Tuesday at 2 PM or Thursday at 10 AM. Which works better for you?',
    'text',
    NOW() - INTERVAL '3 days' + INTERVAL '1 minute'
UNION ALL
SELECT 
    (SELECT id FROM chat_sessions WHERE title = 'Service Inquiry' LIMIT 1),
    (SELECT id FROM users WHERE email = 'patient2@email.com'),
    'user',
    'How much does a teeth whitening treatment cost?',
    'text',
    NOW() - INTERVAL '2 hours'
UNION ALL
SELECT 
    (SELECT id FROM chat_sessions WHERE title = 'Service Inquiry' LIMIT 1),
    NULL,
    'bot',
    'Our professional in-office teeth whitening treatment costs $200 and takes about 60 minutes. Would you like to book an appointment?',
    'text',
    NOW() - INTERVAL '2 hours' + INTERVAL '2 minutes'
UNION ALL
SELECT 
    (SELECT id FROM chat_sessions WHERE title = 'Teeth Whitening Booking' LIMIT 1),
    (SELECT id FROM users WHERE email = 'patient7@email.com'),
    'user',
    'I want to book a whitening appointment for next week',
    'text',
    NOW() - INTERVAL '30 minutes'
UNION ALL
SELECT 
    (SELECT id FROM chat_sessions WHERE title = 'Teeth Whitening Booking' LIMIT 1),
    NULL,
    'bot',
    'Perfect! I can schedule you for next week. How does Tuesday at 2 PM sound?',
    'text',
    NOW() - INTERVAL '30 minutes' + INTERVAL '1 minute'
UNION ALL
SELECT 
    (SELECT id FROM chat_sessions WHERE title = 'Teeth Whitening Booking' LIMIT 1),
    (SELECT id FROM users WHERE email = 'patient7@email.com'),
    'user',
    'Tuesday 2 PM works great for me',
    'text',
    NOW() - INTERVAL '25 minutes'
UNION ALL
SELECT 
    (SELECT id FROM chat_sessions WHERE title = 'Teeth Whitening Booking' LIMIT 1),
    NULL,
    'bot',
    'Excellent! Your appointment has been confirmed for Tuesday at 2 PM. We look forward to seeing you!',
    'appointment_offer',
    NOW() - INTERVAL '24 minutes';

-- ============================
-- Sample No-Show Predictions
-- ============================

INSERT INTO appointment_predictions (appointment_id, no_show_probability, prediction_timestamp, features, model_version)
SELECT 
    (SELECT id FROM appointments WHERE status = 'no_show' LIMIT 1),
    0.78,
    NOW() - INTERVAL '10 days',
    '{"historical_noshow_rate": 0.25, "days_until": 2, "day_of_week": 3, "weather": "rainy"}'::jsonb,
    'v1.2.0'
UNION ALL
SELECT 
    (SELECT id FROM appointments WHERE status = 'scheduled' ORDER BY scheduled_date ASC LIMIT 1),
    0.15,
    NOW() - INTERVAL '1 day',
    '{"historical_noshow_rate": 0.05, "days_until": 2, "day_of_week": 2, "weather": "sunny"}'::jsonb,
    'v1.2.0'
UNION ALL
SELECT 
    (SELECT id FROM appointments WHERE status = 'scheduled' ORDER BY scheduled_date ASC LIMIT 1 OFFSET 1),
    0.45,
    NOW() - INTERVAL '1 day',
    '{"historical_noshow_rate": 0.15, "days_until": 7, "day_of_week": 5, "weather": "cloudy"}'::jsonb,
    'v1.2.0';

-- ============================
-- Sample Chat Analytics
-- ============================

INSERT INTO chat_analytics (practice_id, date, total_conversations, total_messages, avg_response_time_ms, avg_message_length, appointments_scheduled, user_satisfaction_score)
SELECT 
    (SELECT id FROM practices WHERE email = 'contact@smiledental.com'),
    CURRENT_DATE - INTERVAL '1 day',
    12,
    48,
    1250,
    42,
    5,
    4.50
UNION ALL
SELECT 
    (SELECT id FROM practices WHERE email = 'hello@brightteeth.com'),
    CURRENT_DATE - INTERVAL '1 day',
    8,
    32,
    1400,
    38,
    3,
    4.25
UNION ALL
SELECT 
    (SELECT id FROM practices WHERE email = 'info@familydent.com'),
    CURRENT_DATE - INTERVAL '1 day',
    15,
    60,
    1100,
    45,
    7,
    4.60
UNION ALL
SELECT 
    (SELECT id FROM practices WHERE email = 'contact@smiledental.com'),
    CURRENT_DATE,
    8,
    32,
    1150,
    40,
    3,
    4.70;

-- ============================
-- Sample Audit Logs (HIPAA Compliance)
-- ============================

INSERT INTO audit_logs (practice_id, user_id, action, resource_type, resource_id, changes, ip_address)
SELECT 
    (SELECT id FROM practices WHERE email = 'contact@smiledental.com'),
    (SELECT id FROM users WHERE email = 'dr.smith@smiledental.com'),
    'APPOINTMENT_VIEW',
    'appointments',
    (SELECT id FROM appointments WHERE status = 'completed' LIMIT 1),
    '{"viewed_fields": ["patient_name", "appointment_date", "notes"]}'::jsonb,
    '192.168.1.100'
UNION ALL
SELECT 
    (SELECT id FROM practices WHERE email = 'contact@smiledental.com'),
    (SELECT id FROM users WHERE email = 'patient1@email.com'),
    'APPOINTMENT_VIEW',
    'appointments',
    (SELECT id FROM appointments WHERE status = 'completed' LIMIT 1),
    '{"viewed_fields": ["appointment_date", "time", "location"]}'::jsonb,
    '203.0.113.45'
UNION ALL
SELECT 
    (SELECT id FROM practices WHERE email = 'hello@brightteeth.com'),
    (SELECT id FROM users WHERE email = 'dr.johnson@brightteeth.com'),
    'PATIENT_RECORD_UPDATE',
    'users',
    (SELECT id FROM users WHERE email = 'patient3@email.com'),
    '{"updated": ["phone", "email"]}'::jsonb,
    '192.168.1.101';

-- ============================
-- Verification Queries
-- ============================

-- Verify data insertion
SELECT 'Practices' as entity, COUNT(*) as count FROM practices
UNION ALL
SELECT 'Users', COUNT(*) FROM users
UNION ALL
SELECT 'Services', COUNT(*) FROM services
UNION ALL
SELECT 'Appointments', COUNT(*) FROM appointments
UNION ALL
SELECT 'Chat Sessions', COUNT(*) FROM chat_sessions
UNION ALL
SELECT 'Chat Messages', COUNT(*) FROM chat_messages
UNION ALL
SELECT 'Predictions', COUNT(*) FROM appointment_predictions
UNION ALL
SELECT 'Analytics', COUNT(*) FROM chat_analytics
UNION ALL
SELECT 'Audit Logs', COUNT(*) FROM audit_logs;

-- Summary statistics
SELECT 
    p.name,
    COUNT(DISTINCT u.id) as total_users,
    COUNT(DISTINCT CASE WHEN u.role = 'patient' THEN u.id END) as patients,
    COUNT(DISTINCT CASE WHEN u.role = 'dentist' THEN u.id END) as dentists,
    COUNT(DISTINCT a.id) as total_appointments,
    COUNT(DISTINCT CASE WHEN a.status = 'scheduled' THEN a.id END) as scheduled_appointments,
    COUNT(DISTINCT CASE WHEN a.status = 'no_show' THEN a.id END) as no_shows
FROM practices p
LEFT JOIN users u ON p.id = u.practice_id
LEFT JOIN appointments a ON p.id = a.practice_id
GROUP BY p.id, p.name
ORDER BY p.name;

COMMIT;
