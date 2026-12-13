-- Taskly (service_platform) — Neon PostgreSQL 16 Schema
-- Privacy-first local services marketplace (Urdu-first RTL + English)

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ---------------------------------------------------------------------------
-- Enums
-- ---------------------------------------------------------------------------
DO $$ BEGIN
    CREATE TYPE user_role AS ENUM ('CLIENT', 'PROVIDER');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
    CREATE TYPE service_category AS ENUM (
        'ELECTRICAL', 'PLUMBING', 'AC_REPAIR', 'CARPENTRY',
        'PAINTING', 'CLEANING', 'HANDYMAN'
    );
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
    CREATE TYPE job_status AS ENUM (
        'OPEN', 'WAITING', 'ASSIGNED', 'IN_PROGRESS',
        'COMPLETED', 'CLOSED', 'CANCELLED'
    );
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
    CREATE TYPE response_status AS ENUM (
        'PENDING', 'SKIPPED', 'SELECTED', 'NOT_SELECTED', 'CLOSED'
    );
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
    CREATE TYPE selection_request_status AS ENUM (
        'PENDING', 'ACCEPTED', 'DECLINED', 'EXPIRED', 'SUPERSEDED'
    );
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
    CREATE TYPE assignment_status AS ENUM (
        'ACCEPTED', 'IN_PROGRESS', 'WORK_DONE', 'COMPLETED', 'DISPUTED', 'CANCELLED'
    );
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- ---------------------------------------------------------------------------
-- 1. Users (Single account supports Client & Provider modes)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone VARCHAR(20) NOT NULL UNIQUE,
    full_name VARCHAR(120) NOT NULL DEFAULT '',
    city VARCHAR(80) NOT NULL DEFAULT 'Islamabad',
    approximate_area VARCHAR(120) NOT NULL DEFAULT 'G-11 Islamabad',
    avatar_url TEXT,
    active_role user_role NOT NULL DEFAULT 'CLIENT',
    preferred_language VARCHAR(5) NOT NULL DEFAULT 'ur' CHECK (preferred_language IN ('ur', 'en')),
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    is_provider_onboarded BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ---------------------------------------------------------------------------
-- 2. Reusable Worker Profile (No CV or repeated applications)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS worker_profiles (
    user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    display_name VARCHAR(120) NOT NULL,
    primary_category service_category NOT NULL,
    experience_years SMALLINT NOT NULL DEFAULT 0 CHECK (experience_years >= 0 AND experience_years <= 60),
    education VARCHAR(80),
    skills TEXT[] NOT NULL DEFAULT '{}',
    service_areas TEXT[] NOT NULL DEFAULT '{}',
    availability_label VARCHAR(80) NOT NULL DEFAULT 'This Week',
    is_available BOOLEAN NOT NULL DEFAULT TRUE,
    rating_average NUMERIC(3, 2) NOT NULL DEFAULT 0.00,
    review_count INTEGER NOT NULL DEFAULT 0,
    completed_jobs_count INTEGER NOT NULL DEFAULT 0,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_worker_profiles_category ON worker_profiles(primary_category);
CREATE INDEX IF NOT EXISTS idx_worker_profiles_available ON worker_profiles(is_available);

-- ---------------------------------------------------------------------------
-- 3. Service Jobs (Public approximate area; private exact address gated)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS jobs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reference_code VARCHAR(24) NOT NULL UNIQUE,
    client_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    category service_category NOT NULL,
    city VARCHAR(80) NOT NULL DEFAULT 'Islamabad',
    approximate_area VARCHAR(120) NOT NULL,
    exact_address_private TEXT,
    budget_min_pkr INTEGER CHECK (budget_min_pkr IS NULL OR budget_min_pkr >= 0),
    budget_max_pkr INTEGER CHECK (budget_max_pkr IS NULL OR budget_max_pkr >= 0),
    is_urgent BOOLEAN NOT NULL DEFAULT FALSE,
    photo_urls TEXT[] NOT NULL DEFAULT '{}',
    status job_status NOT NULL DEFAULT 'OPEN',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_jobs_status_category ON jobs(status, category);
CREATE INDEX IF NOT EXISTS idx_jobs_client_id ON jobs(client_id);

-- ---------------------------------------------------------------------------
-- 4. Worker Job Responses (Swipe Interested / Skip — auto-attaches profile)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS job_responses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    job_id UUID NOT NULL REFERENCES jobs(id) ON DELETE CASCADE,
    worker_id UUID NOT NULL REFERENCES worker_profiles(user_id) ON DELETE CASCADE,
    status response_status NOT NULL DEFAULT 'PENDING',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_job_worker_response UNIQUE (job_id, worker_id)
);

CREATE INDEX IF NOT EXISTS idx_job_responses_job_id ON job_responses(job_id);
CREATE INDEX IF NOT EXISTS idx_job_responses_worker_id ON job_responses(worker_id);

-- ---------------------------------------------------------------------------
-- 5. Selection Requests (First valid acceptance wins; competing ones close)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS selection_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    job_id UUID NOT NULL REFERENCES jobs(id) ON DELETE CASCADE,
    client_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    worker_id UUID NOT NULL REFERENCES worker_profiles(user_id) ON DELETE CASCADE,
    note TEXT NOT NULL DEFAULT 'Customer wants to hire you',
    status selection_request_status NOT NULL DEFAULT 'PENDING',
    expires_at TIMESTAMPTZ NOT NULL DEFAULT (NOW() + INTERVAL '24 hours'),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    responded_at TIMESTAMPTZ,
    CONSTRAINT uq_job_worker_selection UNIQUE (job_id, worker_id)
);

CREATE INDEX IF NOT EXISTS idx_selection_requests_worker ON selection_requests(worker_id, status);
CREATE INDEX IF NOT EXISTS idx_selection_requests_job ON selection_requests(job_id, status);

-- ---------------------------------------------------------------------------
-- 6. Confirmed Assignments (Unlocks private contact & assignment chat)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS assignments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    job_id UUID NOT NULL UNIQUE REFERENCES jobs(id) ON DELETE CASCADE,
    selection_request_id UUID NOT NULL UNIQUE REFERENCES selection_requests(id),
    client_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    worker_id UUID NOT NULL REFERENCES worker_profiles(user_id) ON DELETE CASCADE,
    agreed_budget_pkr INTEGER,
    status assignment_status NOT NULL DEFAULT 'ACCEPTED',
    completion_photo_url TEXT,
    started_at TIMESTAMPTZ,
    work_done_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_assignments_client ON assignments(client_id, status);
CREATE INDEX IF NOT EXISTS idx_assignments_worker ON assignments(worker_id, status);

-- ---------------------------------------------------------------------------
-- 7. Assignment-Scoped Chat Messages
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS chat_messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    assignment_id UUID NOT NULL REFERENCES assignments(id) ON DELETE CASCADE,
    sender_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    body TEXT NOT NULL,
    image_url TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_chat_messages_assignment ON chat_messages(assignment_id, created_at);

-- ---------------------------------------------------------------------------
-- 8. Notifications
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(140) NOT NULL,
    body TEXT NOT NULL,
    target_type VARCHAR(32) NOT NULL, -- 'JOB' | 'REQUEST' | 'ASSIGNMENT' | 'CHAT'
    target_id UUID,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_notifications_user_unread ON notifications(user_id, is_read, created_at DESC);

-- ---------------------------------------------------------------------------
-- 9. Reviews (Unlocked when Assignment reaches COMPLETED)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    assignment_id UUID NOT NULL UNIQUE REFERENCES assignments(id) ON DELETE CASCADE,
    client_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    worker_id UUID NOT NULL REFERENCES worker_profiles(user_id) ON DELETE CASCADE,
    rating SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
