from contextlib import asynccontextmanager
from datetime import datetime, timezone
import secrets
from uuid import UUID

from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware

from .config import settings
from .db import close_pool, get_db, init_pool
from .schemas import (
    ApiMessage,
    AssignmentStatusUpdate,
    ChatMessageCreate,
    JobCreate,
    JobRespondRequest,
    OtpRequest,
    OtpVerifyRequest,
    ReviewCreate,
    SelectionRequestCreate,
    WorkerProfileUpsert,
)


@asynccontextmanager
async def lifespan(_: FastAPI):
    init_pool()
    yield
    close_pool()


app = FastAPI(
    title="Taskly Local Services Marketplace API",
    version="1.0.0",
    lifespan=lifespan,
)

origins = [o.strip() for o in settings.cors_origins.split(",") if o.strip()]
app.add_middleware(
    CORSMiddleware,
    allow_origins=origins or ["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/health")
def health():
    db_status = "unconfigured"
    if settings.database_url:
        try:
            with get_db() as conn:
                conn.execute("SELECT 1")
            db_status = "connected"
        except Exception as exc:
            db_status = f"error: {exc}"
    return {
        "status": "ok",
        "service": "taskly-api",
        "database": db_status,
        "timestamp": datetime.now(timezone.utc).isoformat(),
    }


@app.post("/api/v1/auth/otp/request", response_model=ApiMessage)
def request_otp(payload: OtpRequest):
    with get_db() as conn:
        conn.execute(
            """
            INSERT INTO users (phone, preferred_language, active_role)
            VALUES (%s, %s, %s)
            ON CONFLICT (phone) DO UPDATE
              SET preferred_language = EXCLUDED.preferred_language,
                  active_role = EXCLUDED.active_role,
                  updated_at = NOW()
            """,
            (payload.phone, payload.preferred_language, payload.active_role),
        )
        conn.commit()
    return ApiMessage(message="OTP sent (use 1234 in development mode).")


@app.post("/api/v1/auth/otp/verify")
def verify_otp(payload: OtpVerifyRequest):
    if settings.app_env == "development" and payload.code != "1234":
        raise HTTPException(status_code=400, detail="Invalid OTP code.")
    with get_db() as conn:
        user = conn.execute(
            "SELECT id, phone, full_name, city, approximate_area, active_role, preferred_language, is_verified "
            "FROM users WHERE phone = %s",
            (payload.phone,),
        ).fetchone()
    if not user:
        raise HTTPException(status_code=404, detail="User not found.")
    return {"user": user, "access_token": f"dev-token-{user['id']}"}


@app.put("/api/v1/workers/profile")
def upsert_worker_profile(payload: WorkerProfileUpsert):
    with get_db() as conn:
        row = conn.execute(
            """
            INSERT INTO worker_profiles (
                user_id, display_name, primary_category, experience_years,
                education, skills, service_areas, availability_label, is_available
            )
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
            ON CONFLICT (user_id) DO UPDATE SET
                display_name = EXCLUDED.display_name,
                primary_category = EXCLUDED.primary_category,
                experience_years = EXCLUDED.experience_years,
                education = EXCLUDED.education,
                skills = EXCLUDED.skills,
                service_areas = EXCLUDED.service_areas,
                availability_label = EXCLUDED.availability_label,
                is_available = EXCLUDED.is_available,
                updated_at = NOW()
            RETURNING *
            """,
            (
                payload.user_id,
                payload.display_name,
                payload.primary_category,
                payload.experience_years,
                payload.education,
                payload.skills,
                payload.service_areas,
                payload.availability_label,
                payload.is_available,
            ),
        ).fetchone()
        conn.execute(
            "UPDATE users SET is_provider_onboarded = TRUE, full_name = %s WHERE id = %s",
            (payload.display_name, payload.user_id),
        )
        conn.commit()
    return {"profile": row}


@app.post("/api/v1/jobs")
def create_job(payload: JobCreate):
    ref_code = f"TSK-{secrets.token_hex(3).upper()}"
    with get_db() as conn:
        row = conn.execute(
            """
            INSERT INTO jobs (
                reference_code, client_id, title, description, category, city,
                approximate_area, exact_address_private, budget_min_pkr,
                budget_max_pkr, is_urgent, photo_urls
            )
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            RETURNING id, reference_code, title, description, category, city,
                      approximate_area, budget_min_pkr, budget_max_pkr, is_urgent,
                      photo_urls, status, created_at
            """,
            (
                ref_code,
                payload.client_id,
                payload.title,
                payload.description,
                payload.category,
                payload.city,
                payload.approximate_area,
                payload.exact_address_private,
                payload.budget_min_pkr,
                payload.budget_max_pkr,
                payload.is_urgent,
                payload.photo_urls,
            ),
        ).fetchone()
        conn.commit()
    return {"job": row}


@app.get("/api/v1/jobs/my")
def list_my_jobs(client_id: UUID = Query(...)):
    """Returns all jobs posted by a customer along with interested worker counts."""
    with get_db() as conn:
        rows = conn.execute(
            """
            SELECT j.id, j.reference_code, j.title, j.description, j.category,
                   j.city, j.approximate_area, j.budget_min_pkr, j.budget_max_pkr,
                   j.is_urgent, j.status, j.created_at,
                   (SELECT COUNT(*)::INT FROM job_responses r
                    WHERE r.job_id = j.id AND r.status = 'PENDING') AS interested_count
            FROM jobs j
            WHERE j.client_id = %s
            ORDER BY j.created_at DESC
            """,
            (client_id,),
        ).fetchall()
    return {"jobs": rows}


@app.get("/api/v1/jobs/feed")
def get_worker_job_feed(worker_id: UUID = Query(...)):
    """Public swipe feed: hides exact_address_private and excludes own/swiped jobs."""
    with get_db() as conn:
        rows = conn.execute(
            """
            SELECT j.id, j.reference_code, j.title, j.description, j.category,
                   j.city, j.approximate_area, j.budget_min_pkr, j.budget_max_pkr,
                   j.is_urgent, j.photo_urls, j.status, j.created_at,
                   u.is_verified AS customer_verified
            FROM jobs j
            JOIN users u ON u.id = j.client_id
            WHERE j.status = 'OPEN'
              AND j.client_id <> %s
              AND NOT EXISTS (
                  SELECT 1 FROM job_responses r
                  WHERE r.job_id = j.id AND r.worker_id = %s
              )
            ORDER BY j.is_urgent DESC, j.created_at DESC
            LIMIT 30
            """,
            (worker_id, worker_id),
        ).fetchall()
    return {"jobs": rows}


@app.post("/api/v1/jobs/{job_id}/respond")
def respond_to_job(job_id: UUID, payload: JobRespondRequest):
    status = "PENDING" if payload.action == "INTERESTED" else "SKIPPED"
    with get_db() as conn:
        job = conn.execute("SELECT client_id, status FROM jobs WHERE id = %s", (job_id,)).fetchone()
        if not job or job["status"] != "OPEN":
            raise HTTPException(status_code=404, detail="Open job not found.")
        if job["client_id"] == payload.worker_id:
            raise HTTPException(status_code=400, detail="You cannot respond to your own job.")
        row = conn.execute(
            """
            INSERT INTO job_responses (job_id, worker_id, status)
            VALUES (%s, %s, %s)
            ON CONFLICT (job_id, worker_id) DO UPDATE
              SET status = EXCLUDED.status, updated_at = NOW()
            RETURNING *
            """,
            (job_id, payload.worker_id, status),
        ).fetchone()
        conn.commit()
    return {"response": row}


@app.get("/api/v1/jobs/{job_id}/interested")
def list_interested_workers(job_id: UUID):
    """Returns interested workers WITHOUT exposing private phone numbers."""
    with get_db() as conn:
        rows = conn.execute(
            """
            SELECT wp.user_id, wp.display_name, wp.primary_category,
                   wp.experience_years, wp.education, wp.skills,
                   wp.service_areas, wp.availability_label,
                   wp.rating_average, wp.review_count, wp.completed_jobs_count,
                   u.is_verified, jr.status AS response_status, jr.created_at AS responded_at
            FROM job_responses jr
            JOIN worker_profiles wp ON wp.user_id = jr.worker_id
            JOIN users u ON u.id = wp.user_id
            WHERE jr.job_id = %s AND jr.status = 'PENDING'
            ORDER BY wp.rating_average DESC, wp.completed_jobs_count DESC
            """,
            (job_id,),
        ).fetchall()
    return {"workers": rows}


@app.post("/api/v1/requests")
def create_selection_request(payload: SelectionRequestCreate):
    with get_db() as conn:
        row = conn.execute(
            """
            INSERT INTO selection_requests (job_id, client_id, worker_id, note)
            VALUES (%s, %s, %s, %s)
            RETURNING *
            """,
            (payload.job_id, payload.client_id, payload.worker_id, payload.note),
        ).fetchone()
        conn.execute(
            "UPDATE jobs SET status = 'WAITING', updated_at = NOW() WHERE id = %s AND status = 'OPEN'",
            (payload.job_id,),
        )
        conn.execute(
            """
            INSERT INTO notifications (user_id, title, body, target_type, target_id)
            VALUES (%s, 'New Hiring Request', 'A customer wants to hire you.', 'REQUEST', %s)
            """,
            (payload.worker_id, row["id"]),
        )
        conn.commit()
    return {"request": row}


@app.post("/api/v1/requests/{request_id}/accept")
def accept_selection_request(request_id: UUID):
    """Atomic first-valid-acceptance: creates assignment and closes competing requests."""
    with get_db() as conn:
        req = conn.execute(
            """
            SELECT * FROM selection_requests
            WHERE id = %s AND status = 'PENDING' AND expires_at > NOW()
            FOR UPDATE
            """,
            (request_id,),
        ).fetchone()
        if not req:
            raise HTTPException(status_code=409, detail="Request is no longer valid or has expired.")

        conn.execute(
            "UPDATE selection_requests SET status = 'ACCEPTED', responded_at = NOW() WHERE id = %s",
            (request_id,),
        )
        conn.execute(
            """
            UPDATE selection_requests
            SET status = 'SUPERSEDED', responded_at = NOW()
            WHERE job_id = %s AND id <> %s AND status = 'PENDING'
            """,
            (req["job_id"], request_id),
        )
        conn.execute(
            "UPDATE jobs SET status = 'ASSIGNED', updated_at = NOW() WHERE id = %s",
            (req["job_id"],),
        )
        assignment = conn.execute(
            """
            INSERT INTO assignments (job_id, selection_request_id, client_id, worker_id, status)
            VALUES (%s, %s, %s, %s, 'ACCEPTED')
            RETURNING *
            """,
            (req["job_id"], request_id, req["client_id"], req["worker_id"]),
        ).fetchone()
        conn.execute(
            """
            INSERT INTO notifications (user_id, title, body, target_type, target_id)
            VALUES (%s, 'Request Accepted', 'Your worker accepted the hiring request.', 'ASSIGNMENT', %s)
            """,
            (req["client_id"], assignment["id"]),
        )
        conn.commit()
    return {"assignment": assignment}


@app.patch("/api/v1/assignments/{assignment_id}/status")
def update_assignment_status(assignment_id: UUID, payload: AssignmentStatusUpdate):
    with get_db() as conn:
        row = conn.execute(
            """
            UPDATE assignments
            SET status = %s,
                completion_photo_url = COALESCE(%s, completion_photo_url),
                started_at = CASE WHEN %s = 'IN_PROGRESS' THEN NOW() ELSE started_at END,
                work_done_at = CASE WHEN %s = 'WORK_DONE' THEN NOW() ELSE work_done_at END,
                completed_at = CASE WHEN %s = 'COMPLETED' THEN NOW() ELSE completed_at END
            WHERE id = %s
            RETURNING *
            """,
            (
                payload.status,
                payload.completion_photo_url,
                payload.status,
                payload.status,
                payload.status,
                assignment_id,
            ),
        ).fetchone()
        if not row:
            raise HTTPException(status_code=404, detail="Assignment not found.")
        if payload.status == "COMPLETED":
            conn.execute("UPDATE jobs SET status = 'COMPLETED' WHERE id = %s", (row["job_id"],))
            conn.execute(
                "UPDATE worker_profiles SET completed_jobs_count = completed_jobs_count + 1 WHERE user_id = %s",
                (row["worker_id"],),
            )
        conn.commit()
    return {"assignment": row}


@app.get("/api/v1/assignments/{assignment_id}/messages")
def list_chat_messages(assignment_id: UUID):
    with get_db() as conn:
        rows = conn.execute(
            """
            SELECT m.id, m.assignment_id, m.sender_id, u.full_name AS sender_name,
                   m.body, m.image_url, m.created_at
            FROM chat_messages m
            JOIN users u ON u.id = m.sender_id
            WHERE m.assignment_id = %s
            ORDER BY m.created_at ASC
            """,
            (assignment_id,),
        ).fetchall()
    return {"messages": rows}


@app.post("/api/v1/assignments/{assignment_id}/messages")
def send_chat_message(assignment_id: UUID, payload: ChatMessageCreate):
    with get_db() as conn:
        row = conn.execute(
            """
            INSERT INTO chat_messages (assignment_id, sender_id, body, image_url)
            VALUES (%s, %s, %s, %s)
            RETURNING *
            """,
            (assignment_id, payload.sender_id, payload.body, payload.image_url),
        ).fetchone()
        conn.commit()
    return {"message": row}


@app.get("/api/v1/notifications")
def list_notifications(user_id: UUID = Query(...)):
    with get_db() as conn:
        rows = conn.execute(
            """
            SELECT id, title, body, target_type, target_id, is_read, created_at
            FROM notifications
            WHERE user_id = %s
            ORDER BY created_at DESC
            LIMIT 50
            """,
            (user_id,),
        ).fetchall()
    return {"notifications": rows}


@app.patch("/api/v1/notifications/{notification_id}/read", response_model=ApiMessage)
def mark_notification_read(notification_id: UUID):
    with get_db() as conn:
        conn.execute("UPDATE notifications SET is_read = TRUE WHERE id = %s", (notification_id,))
        conn.commit()
    return ApiMessage(message="Notification marked as read.")


@app.post("/api/v1/reviews")
def submit_review(payload: ReviewCreate):
    with get_db() as conn:
        assignment = conn.execute(
            "SELECT worker_id, status FROM assignments WHERE id = %s AND client_id = %s",
            (payload.assignment_id, payload.client_id),
        ).fetchone()
        if not assignment or assignment["status"] != "COMPLETED":
            raise HTTPException(status_code=400, detail="Review is allowed only after completion.")
        review = conn.execute(
            """
            INSERT INTO reviews (assignment_id, client_id, worker_id, rating, comment)
            VALUES (%s, %s, %s, %s, %s)
            RETURNING *
            """,
            (
                payload.assignment_id,
                payload.client_id,
                assignment["worker_id"],
                payload.rating,
                payload.comment,
            ),
        ).fetchone()
        conn.execute(
            """
            UPDATE worker_profiles
            SET rating_average = sub.avg_rating,
                review_count = sub.cnt,
                updated_at = NOW()
            FROM (
                SELECT AVG(rating)::NUMERIC(3,2) AS avg_rating, COUNT(*)::INT AS cnt
                FROM reviews WHERE worker_id = %s
            ) sub
            WHERE user_id = %s
            """,
            (assignment["worker_id"], assignment["worker_id"]),
        )
        conn.commit()
    return {"review": review}
