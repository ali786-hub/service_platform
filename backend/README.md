# Taskly Backend (FastAPI + Neon PostgreSQL)

Production-ready REST API and PostgreSQL schema for **Taskly** (`service_platform`).

## Stack
- **Database**: Neon Serverless PostgreSQL (`psycopg` v3 connection pool + SSL)
- **API**: FastAPI + Pydantic v2
- **Auth**: Phone-first OTP flow + JWT session tokens

## Quick Start

1. Create a Neon PostgreSQL database and copy its pooled connection string.
2. Copy environment variables:
   ```bash
   cp .env.example .env
   ```
3. Apply the schema to Neon:
   ```bash
   psql "$DATABASE_URL" -f db/schema.sql
   ```
4. Install dependencies and run the API:
   ```bash
   python3 -m venv .venv
   source .venv/bin/activate
   pip install -r requirements.txt
   uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
   ```
5. Open interactive API docs at `http://localhost:8000/docs`.

## Core API Endpoints
- `GET /health` — API + Neon DB connectivity check
- `POST /api/v1/auth/otp/request` — Request 4-digit OTP for phone login
- `POST /api/v1/auth/otp/verify` — Verify OTP and issue user session
- `PUT /api/v1/workers/profile` — Create/update reusable worker profile (no CV)
- `GET /api/v1/jobs/feed` — Worker swipe job feed (excludes own & already-swiped jobs)
- `POST /api/v1/jobs` — Customer posts a new service job
- `POST /api/v1/jobs/{job_id}/respond` — Worker swipes Interested or Skip
- `GET /api/v1/jobs/{job_id}/interested` — Customer views interested workers
- `POST /api/v1/requests` — Customer sends selection request (24h expiry)
- `POST /api/v1/requests/{request_id}/accept` — Atomic first-valid-acceptance creating an Assignment
- `PATCH /api/v1/assignments/{assignment_id}/status` — Update work progress (`IN_PROGRESS`, `WORK_DONE`, `COMPLETED`)
- `GET/POST /api/v1/assignments/{assignment_id}/messages` — Assignment-scoped chat
- `GET/PATCH /api/v1/notifications` — Actionable notifications & mark-as-read
- `POST /api/v1/reviews` — Submit 1–5 star review after completion
