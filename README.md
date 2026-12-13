# Taskly — Local Verified Services Marketplace (`service_platform`)

An **Urdu-first (RTL) + English** Flutter mobile application and **FastAPI + Neon PostgreSQL** backend connecting customers with verified local service workers (electricians, plumbers, AC technicians, carpenters, painters, and cleaners) in Islamabad.

> **Design Principle**: Fewer steps. Clear pictures. Bigger buttons. More work opportunities.

---

## Repository Structure

```text
service_platform/
├── AGENTS.md                                  # Team workflow & engineering rules
├── README.md                                  # Project overview & local run guide
├── docs/
│   ├── 01_PROJECT_PROPOSAL.md                 # Initial MAD Lab proposal
│   ├── 02_PRODUCT_REQUIREMENTS.md             # Functional requirements
│   ├── 03_DOMAIN_AND_DATA_MODEL.md            # Early domain model draft
│   ├── 04_USER_FLOWS_AND_SCREENS.md           # Early user flow draft
│   └── 05_ARCHITECTURE_AND_DESIGN_SYSTEM.md   # Current Taskly dual-theme & 22-screen spec
├── mobile/                                    # Flutter 3.x Android-first mobile client
│   ├── pubspec.yaml
│   └── lib/
│       ├── main.dart
│       └── src/
│           ├── core/                          # Dual theme, Urdu/English l10n, routes, API config
│           ├── models/                        # Immutable Taskly domain models
│           ├── services/                      # Mock + HTTP repositories & app state controller
│           ├── shared/widgets/                # All 14 reusable Page-12 Flutter widgets
│           └── features/                      # Screens grouped by feature & team ownership
└── backend/                                   # FastAPI REST API + Neon PostgreSQL 16 schema
    ├── db/schema.sql
    └── app/
```

---

## Three-Member Screen Ownership (22 Screens)

| Member | Screens | Scope | Status on `main` |
| :--- | :--- | :--- | :--- |
| **Hamna** | `01–08` | Splash, Language, Role, Phone Entry, Worker Home, Swipe Feed, Job Details, Worker Profile Setup | Implemented from `Taskly – Screens 01–08.pdf` |
| **Saif** | `09–16` | My Requests, Hiring Requests, Active Work, Work Progress, Customer Home, Category Grid, Post Job, Preview | Clean route stubs (awaiting Saif's designs) |
| **Ali** | `17–22` | Interested Workers, Worker Profile Details, Send Selection Request, My Jobs, Chat & Notifications, Profile & Settings + Integration Lead | Implemented from Ali's finalized screens |

---

## Quick Start

### 1. Run Flutter App (Android Studio)
```bash
cd mobile
flutter create . --platforms=android
flutter pub get
flutter analyze
flutter run
```
The app runs immediately on **mock data** (`ApiConfig.useMockData = true`) with live **Urdu (RTL) / English** switching and live **Dark (Hamna) / Light (Ali)** theme switching inside **Profile & Settings**.

### 2. Run Backend with Neon PostgreSQL
```bash
cd backend
cp .env.example .env   # Paste your Neon DATABASE_URL
psql "$DATABASE_URL" -f db/schema.sql
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```
