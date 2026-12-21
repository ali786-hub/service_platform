# Taskly Backend

FastAPI and PostgreSQL for the Taskly lab. The development backend runs locally and connects to cloud PostgreSQL.

## Stack
- **Database**: Cloud PostgreSQL with a `psycopg` connection pool and TLS
- **API**: FastAPI + Pydantic v2
- **Auth**: Phone-first OTP flow + JWT session tokens

## Quick start on Windows

Copy `.env.example` to `.env`. For the team's existing cloud database, obtain the restricted Taskly database connection string through your team's secure channel, set it as `DATABASE_URL`, and keep `DATABASE_SCHEMA=taskly`. The connection string is a PostgreSQL URI, not the Supabase REST URL or API key. Generate your own random `JWT_SECRET`. Keep `.env` private and never commit it. Use the Supabase direct connection where IPv6 is available or the session pooler on IPv4.

The existing Taskly schema is already initialized. For a separate fresh database, create a private schema, set the PostgreSQL session's `search_path` to it, apply `db/schema.sql` as the database owner, then give a dedicated backend login access only to that schema and its tables.

From `backend`, run:

```powershell
py -3.12 -m venv .venv
Copy-Item .env.example .env # First setup only; edit .env before starting the API
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m uvicorn app.main:app --host 127.0.0.1 --port 8000
```

Check `http://127.0.0.1:8000/health` for `"database": "connected"`. `APP_ENV=development` enables the lab code `1234`. Public deployment requires a real SMS verification provider and HTTPS.

## Core API Endpoints
- `GET /health` — API and PostgreSQL connectivity check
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
