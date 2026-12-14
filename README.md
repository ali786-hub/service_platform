<div align="center">

# Taskly — Local Verified Services Marketplace

### Bilingual (Urdu RTL + English LTR) Flutter Mobile App · FastAPI Backend · Neon PostgreSQL

[![Flutter](https://img.shields.io/badge/Flutter-3.22%2B%20Material%203-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.5%2B-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![FastAPI](https://img.shields.io/badge/FastAPI-Python%203.12-009688?style=for-the-badge&logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com)
[![PostgreSQL](https://img.shields.io/badge/Neon-PostgreSQL%2016-336791?style=for-the-badge&logo=postgresql&logoColor=white)](https://neon.tech)
[![Screens](https://img.shields.io/badge/Screens-22%20%2B%2016b%20Complete-C6601F?style=for-the-badge)](#22-screen-complete-matrix)
[![Languages](https://img.shields.io/badge/UI-Urdu%20RTL%20%2B%20English%20LTR-0F3D3E?style=for-the-badge)](#key-highlights)

**Find. Connect. Get it done.** · **قریبی ہنرمند، بھروسے کے ساتھ**

</div>

---

## Overview

**Taskly** is a full-stack local services marketplace built for Pakistan (grounded in Islamabad sectors `G-11`, `F-10`, `E-11`, `G-10`) that connects households with verified technicians — electricians, plumbers, AC technicians, carpenters, painters, and cleaners — without requiring CVs or complex forms.

This repository unifies all **3 team members' designs and screens (Screens 01–22 + 16b)** into **one runnable Flutter application** backed by a production-structured **FastAPI + Neon PostgreSQL** REST API and Docker deployment setup.

---

## Key Highlights

- **All 22 Screens + 16b Unified**: Onboarding (`01–04`), Worker Discovery (`05–08`), Worker Workflow (`09–12`), Customer Job Posting (`13–16b`), Customer Selection (`17–20`), and Shared Chat/Settings (`21–22`) wired into a single `Navigator` route table.
- **Tri-Taste Live Theme Engine**: Seamlessly switch in one tap (from Onboarding or Settings) between all three teammates' visual systems — **Warm Cream (Saif)**, **Obsidian Dark (Hamna)**, and **Sapphire Light (Ali)**.
- **Urdu-First RTL + English LTR**: Live language switcher (`اردو / EN`) dynamically flips `Directionality` (RTL/LTR) and every label across all screens.
- **Zero-Friction Offline Demo + Live API Mode**: Boots out of the box in Android Studio with rich Islamabad mock data (`ApiConfig.useMockData = true`), or flips to the live FastAPI + Neon PostgreSQL backend with a single `--dart-define` flag.
- **Privacy-by-Design Hiring Flow**: Exact customer address and phone number stay hidden until a worker accepts the selection request; first valid acceptance locks the assignment cleanly.

---

## System Architecture

```mermaid
flowchart TB
    subgraph Client["Flutter Mobile App (mobile/)"]
        UI["22 + 16b Bilingual Screens\nUrdu RTL + English LTR"]
        THEME["Tri-Taste Theme Engine\nWarm Cream · Obsidian Dark · Sapphire Light"]
        STATE["TasklyController + TasklyScope\n(ChangeNotifier / InheritedNotifier)"]
        REPO["TasklyRepository Interface"]
        MOCK["MockTasklyRepository\n(Offline Islamabad Demo)"]
        HTTP["HttpTasklyRepository\n(REST Client)"]
    end

    subgraph Backend["FastAPI REST API (backend/)"]
        API["FastAPI App (uvicorn :8000)\n/api/v1/jobs · /responses · /assignments · /notifications"]
        SCHEMAS["Pydantic v2 Schemas\nValidation & Serialization"]
        POOL["psycopg3 Connection Pool"]
    end

    subgraph Database["Cloud Database"]
        NEON[("Neon PostgreSQL 16\nUUID Schema + Constraints\nbackend/db/schema.sql")]
    end

    UI --> THEME
    UI --> STATE
    STATE --> REPO
    REPO -->|"USE_MOCK_DATA=true (Default)"| MOCK
    REPO -->|"USE_MOCK_DATA=false"| HTTP
    HTTP -->|"HTTPS / JSON"| API
    API --> SCHEMAS
    API --> POOL
    POOL --> NEON
```

---

## End-to-End Dual-Role User Journey

```mermaid
flowchart LR
    START(["01 Splash"]) --> LANG["02 Language\n(Urdu RTL / EN)\n+ Theme Picker"]
    LANG --> ROLE["03 Role Selection"]
    ROLE --> PHONE["04 Phone + OTP"]

    PHONE -->|"Customer Role"| CHOME["13 Customer Home\n(Category Photos)"]
    CHOME --> CAT["14 Select Category"]
    CAT --> POST["15 Post a Job\n(Quick Titles + Voice)"]
    POST --> PREV["16 Job Preview"]
    PREV --> PUB["16b Published\n(#TSK-XXXX)"]
    PUB --> MYJOBS["20 My Jobs"]
    MYJOBS --> INT["17 Interested Workers"]
    INT --> WPROF["18 Worker Profile"]
    WPROF --> SEND["19 Send Selection"]

    PHONE -->|"Worker Role"| WHOME["05 Worker Home"]
    WHOME --> SWIPE["06 Swipe Job Feed"]
    SWIPE --> JDET["07 Job Details"]
    WHOME --> WSET["08 Profile Setup"]
    WHOME --> WREQ["09 My Requests\n(Filter + Read Aloud)"]
    WREQ --> HIRE["10 Hiring Requests\n(Accept / Decline)"]
    HIRE -->|"Accept unlocks contact"| ACT["11 Active Work"]
    ACT --> PROG["12 Work Progress\n(3-Step Stepper)"]

    SEND -.->|"Creates Offer"| HIRE
    PROG --> SHARED["21 Chat & Notifications\n22 Profile & Settings"]
    MYJOBS --> SHARED
```

---

## Unified Tri-Taste Design System

Every teammate's visual identity is preserved and selectable live at runtime via `TasklyThemePreset` in `mobile/lib/src/core/theme/app_theme.dart`:

| Preset | Designed By | Surface / Background | Header & Nav | Primary Action | Secondary / Accent |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Warm Cream** *(Default)* | **Saif** (Screens 09–16b) | `#F8F4EE` Warm Cream | `#0F3D3E` Deep Teal | `#C6601F` Burnt Terracotta | `#EADCC8` Warm Beige · `#2E6F73` Medium Teal |
| **Obsidian Dark** | **Hamna** (Screens 01–08) | `#0A0F14` Obsidian | `#0A0F14` Obsidian | `#C6601F` Burnt Terracotta | `#0F3D3E` Deep Teal · `#7FB3B8` Ice Teal |
| **Sapphire Light** | **Ali** (Screens 17–22) | `#F7F6F2` Alabaster | `#063154` Sapphire | `#2F9D94` Scooter Teal | `#025F67` Blue Lagoon · `#BCC5CC` Heather |

---

## 22-Screen Complete Matrix

| # | Screen | Owner | Route Constant | Core Capabilities |
| :-: | :--- | :--- | :--- | :--- |
| **01** | Splash Screen | **Hamna** | `AppRoutes.splash` | Branded emblem, tagline, auto-advance |
| **02** | Language Selection | **Hamna** | `AppRoutes.languageSelection` | Urdu RTL / English LTR + live 3-theme preview strip |
| **03** | Role Selection | **Hamna** | `AppRoutes.roleSelection` | Customer vs. Worker onboarding branch |
| **04** | Phone Entry + OTP | **Hamna** | `AppRoutes.phoneEntry` | `+92` mobile input, 4-digit OTP, instant demo skip |
| **05** | Worker Home | **Hamna** | `AppRoutes.workerHome` | Quick-action grid to New Jobs, Requests, Active Work, Profile |
| **06** | Swipe Job Feed | **Hamna** | `AppRoutes.swipeJobFeed` | Card swipe (Interested / Skip / Undo) + Read Aloud |
| **07** | Job Details | **Hamna** | `AppRoutes.jobDetails` | Full scope, approximate area, budget range, verified badge |
| **08** | Worker Profile Setup | **Hamna** | `AppRoutes.workerProfileSetup` | No-CV profile builder with skill & category chips |
| **09** | My Requests | **Saif** | `AppRoutes.workerRequests` | Filter chips (All/Pending/Selected/Closed), Read Aloud, details modal |
| **10** | Hiring Requests | **Saif** | `AppRoutes.hiringRequests` | Countdown badge, customer rating, Accept (unlocks contact) / Decline |
| **11** | My Active Work | **Saif** | `AppRoutes.activeWork` | Confirmed assignments with `#TSK-XXXX` codes & status chips |
| **12** | Work Progress | **Saif** | `AppRoutes.workProgress` | 3-step stepper (`Accepted → In Progress → Completed`), unlocked contact, completion photo |
| **13** | Customer Home | **Saif** | `AppRoutes.customerHome` | Search, Post-a-Job hero banner, 6 category photo cards (`assets/images/*.jpg`) |
| **14** | Select Category | **Saif** | `AppRoutes.selectCategory` | Live search filter, starting PKR rates, ratings, badges |
| **15** | Post a Job | **Saif** | `AppRoutes.postJob` | Quick-title chips, voice dictation button, Islamabad sectors, urgency & budget pills |
| **16** | Job Preview | **Saif** | `AppRoutes.jobPreview` | Full review card with category image, privacy notice, Edit / Publish |
| **16b** | Job Published | **Saif** | `AppRoutes.jobPublished` | Animated confirmation checkmark, `#TSK-XXXX` reference, My Jobs jump |
| **17** | Interested Workers | **Ali** | `AppRoutes.interestedWorkers` | Ranked applicant cards with rating, experience, verified badge |
| **18** | Worker Profile Details | **Ali** | `AppRoutes.workerProfileDetails` | Metrics row, skills, service areas, verified review |
| **19** | Send Selection Request | **Ali** | `AppRoutes.sendSelectionRequest` | Confirmation summary + first-acceptance privacy rule |
| **20** | My Jobs / Bookings | **Ali** | `AppRoutes.myJobs` | Tabbed Active / Completed jobs with quick Interested Workers jump |
| **21** | Chat & Notifications | **Ali** | `AppRoutes.chatNotifications` | Live chat thread + unread notification center |
| **22** | Profile & Settings | **Ali** | `AppRoutes.profileSettings` | Live Role Switch, Language Toggle, **3-Theme Palette Picker**, Logout |

---

## Repository Structure

```text
service_platform/
├── README.md                                 # Showcase documentation & diagrams
├── AGENTS.md                                 # Engineering rules & architecture guide
├── docker-compose.yml                        # One-command backend container launch
├── docs/                                     # Coursework specs (Proposal, PRD, ERD, Flows)
│   ├── 01_PROJECT_PROPOSAL.md
│   ├── 02_PRODUCT_REQUIREMENTS.md
│   ├── 03_DOMAIN_AND_DATA_MODEL.md
│   └── 04_USER_FLOWS_AND_SCREENS.md
├── mobile/                                   # Unified Flutter App (Android Studio ready)
│   ├── pubspec.yaml                          # Dart 3.5+ / Flutter 3.22–3.29+ safe
│   ├── assets/images/                        # Category & avatar photography (6 JPGs)
│   └── lib/
│       ├── main.dart                         # Single entrypoint & 23-route table
│       └── src/
│           ├── core/                         # ApiConfig, AppStrings, AppRoutes, Tri-Taste Theme
│           ├── models/taskly_models.dart     # Immutable domain models
│           ├── services/                     # Mock + HTTP Repositories & TasklyController
│           ├── shared/widgets/               # Reusable Material 3 components
│           └── features/
│               ├── onboarding/               # Hamna: Screens 01–04
│               ├── worker/                   # Hamna: 05–08 · Saif: 09–12
│               ├── customer/                 # Saif: 13–16b · Ali: 17–20
│               └── shared/                   # Ali: 21–22
└── backend/                                  # FastAPI + Neon PostgreSQL 16 API
    ├── Dockerfile
    ├── requirements.txt
    ├── .env.example
    ├── db/schema.sql                         # Full relational schema
    └── app/                                  # main.py, config.py, db.py, schemas.py
```

---

## Quick Start (Android Studio Showcase)

### 1. Run the Flutter App (Zero Backend Setup Required)

```bash
git clone https://github.com/ali786-hub/service_platform.git
cd service_platform/mobile
flutter pub get
flutter run
```

> **Android Studio**: Open the `service_platform/mobile` folder directly, select an Android emulator or physical device, and press **Run (`Shift + F10`)**. All 22 screens + 16b work immediately using offline Islamabad demo data.

### 2. Optional: Connect to Live FastAPI + Neon PostgreSQL Backend

```bash
cd service_platform/backend
cp .env.example .env
# Paste your Neon PostgreSQL connection string into DATABASE_URL in .env
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Or run via Docker:

```bash
docker compose up --build
```

Then launch Flutter pointed at the local API (Android Emulator uses `10.0.2.2`):

```bash
cd service_platform/mobile
flutter run --dart-define=USE_MOCK_DATA=false --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

---

## 2-Minute Teacher Demo Walkthrough

1. **Launch (`01 → 04`)**: Show the Splash screen, toggle **Urdu RTL ↔ English LTR** and preview all **3 team themes** on Screen `02`, choose **Customer**, and tap **Skip OTP for Live Demo**.
2. **Customer Job Posting (`13 → 16b`)**: Browse the photography category grid on **Customer Home (`13`)**, tap **Electrician**, tap a quick-title chip + voice dictation button on **Post a Job (`15`)**, review **Job Preview (`16`)**, and publish to get a live `#TSK-XXXX` reference (`16b`).
3. **Worker Selection (`20 → 19`)**: Open **My Jobs (`20`)**, tap **View Interested Workers (`17`)**, inspect **Ali Ahmed's Profile (`18`)**, and send a **Selection Request (`19`)**.
4. **Live Role Switch & Theme Demo (`22`)**: Open **Profile & Settings (`22`)**, switch live between **Warm Cream (Saif)**, **Obsidian Dark (Hamna)**, and **Sapphire Light (Ali)**, then tap **Switch to Worker Mode**.
5. **Worker Lifecycle (`05 → 12 → 21`)**: Show **Swipe Job Feed (`06`)**, open **My Requests (`09`)** → tap the hiring offer banner (**Screen `10`**) → **Accept** → track the 3-step stepper + unlocked customer contact on **Work Progress (`12`)** → send a message in **Chat & Notifications (`21`)**.

---

## Team Credits

| Member | Assigned Screens | Design Contribution |
| :--- | :--- | :--- |
| **Hamna** | Screens `01–08` | Onboarding, Worker Discovery, Swipe Feed, Obsidian Dark Palette |
| **Saif** | Screens `09–16b` | Worker Workflow, Customer Home & Job Posting, Warm Cream Palette & Category Photography |
| **Ali Zaman** | Screens `17–22` + Integration | Worker Selection, Bookings, Chat & Settings, Sapphire Light Palette, FastAPI + Neon Backend & Full-App Unification |
