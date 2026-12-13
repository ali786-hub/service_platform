from datetime import datetime, timezone
from typing import List, Literal, Optional
from uuid import UUID

from pydantic import BaseModel, Field

UserRole = Literal["CLIENT", "PROVIDER"]
ServiceCategory = Literal[
    "ELECTRICAL", "PLUMBING", "AC_REPAIR", "CARPENTRY", "PAINTING", "CLEANING", "HANDYMAN"
]
JobStatus = Literal[
    "OPEN", "WAITING", "ASSIGNED", "IN_PROGRESS", "COMPLETED", "CLOSED", "CANCELLED"
]
AssignmentStatus = Literal[
    "ACCEPTED", "IN_PROGRESS", "WORK_DONE", "COMPLETED", "DISPUTED", "CANCELLED"
]


class OtpRequest(BaseModel):
    phone: str = Field(..., min_length=10, max_length=20, examples=["+923001234567"])
    preferred_language: Literal["ur", "en"] = "ur"
    active_role: UserRole = "CLIENT"


class OtpVerifyRequest(BaseModel):
    phone: str
    code: str = Field(..., min_length=4, max_length=6)


class WorkerProfileUpsert(BaseModel):
    user_id: UUID
    display_name: str = Field(..., min_length=2, max_length=120)
    primary_category: ServiceCategory
    experience_years: int = Field(0, ge=0, le=60)
    education: Optional[str] = None
    skills: List[str] = Field(default_factory=list)
    service_areas: List[str] = Field(default_factory=list)
    availability_label: str = "This Week"
    is_available: bool = True


class JobCreate(BaseModel):
    client_id: UUID
    title: str = Field(..., min_length=4, max_length=100)
    description: str = Field(..., min_length=8, max_length=1000)
    category: ServiceCategory
    city: str = "Islamabad"
    approximate_area: str = Field(..., min_length=2, max_length=120)
    exact_address_private: Optional[str] = None
    budget_min_pkr: Optional[int] = Field(None, ge=0)
    budget_max_pkr: Optional[int] = Field(None, ge=0)
    is_urgent: bool = False
    photo_urls: List[str] = Field(default_factory=list, max_length=3)


class JobRespondRequest(BaseModel):
    worker_id: UUID
    action: Literal["INTERESTED", "SKIP"]


class SelectionRequestCreate(BaseModel):
    job_id: UUID
    client_id: UUID
    worker_id: UUID
    note: str = "Customer wants to hire you"


class AssignmentStatusUpdate(BaseModel):
    status: AssignmentStatus
    completion_photo_url: Optional[str] = None


class ChatMessageCreate(BaseModel):
    sender_id: UUID
    body: str = Field(..., min_length=1, max_length=2000)
    image_url: Optional[str] = None


class ReviewCreate(BaseModel):
    assignment_id: UUID
    client_id: UUID
    rating: int = Field(..., ge=1, le=5)
    comment: Optional[str] = Field(None, max_length=500)


class ApiMessage(BaseModel):
    ok: bool = True
    message: str
    timestamp: datetime = Field(default_factory=lambda: datetime.now(timezone.utc))
