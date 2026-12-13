# AGENTS.md — Development Guidelines (`service_platform` / Taskly)

Instructions for developers and AI coding assistants working on **Taskly** (`service_platform`), a university Mobile Application Development (MAD) Lab project.

---

## 1. Source of Truth
1. `docs/05_ARCHITECTURE_AND_DESIGN_SYSTEM.md` — Active Taskly dual-theme design tokens, 22-screen map, and workstream status.
2. `backend/db/schema.sql` — Canonical Neon PostgreSQL 16 schema and status enums.
3. `docs/01`–`04` — Original MAD Lab proposal and baseline requirements.

---

## 2. Core Product & Privacy Rules
1. **Urdu-first RTL + English**: Urdu (`ur`, RTL) is the default language; English (`en`, LTR) is switchable at any time and updates the entire app.
2. **No CV / Repeated Forms**: Workers create one short reusable profile (`worker_profiles`), which attaches automatically when they swipe **Interested** on a job.
3. **Privacy-Gated Contact & Address**: Public job cards show only `approximate_area` (e.g., `G-11 Islamabad`). Exact addresses and private phone numbers unlock only after an authorized **Assignment** is confirmed.
4. **First-Valid-Acceptance Rule**: Customers can send `selection_requests` (24h expiry); the first valid worker acceptance creates an `assignment` and marks competing pending requests `SUPERSEDED`.
5. **Dual-Theme Unity**:
   - `TasklyTheme.darkTheme` preserves Hamna's Obsidian / Deep Teal / Terracotta palette (`#0A0F14`, `#0F3D3E`, `#C6601F`).
   - `TasklyTheme.lightTheme` preserves Ali's Sapphire / Scooter Teal / Alabaster palette (`#063154`, `#2F9D94`, `#F7F6F2`).
   - Do not hardcode raw hex colors inside feature screens; read semantic tokens from `TasklyColors.of(context)`.

---

## 3. Flutter Compatibility Guardrails
- Keep `mobile/` compatible across **Flutter 3.22 – 3.29+** in Android Studio:
  - Use `color.withAlpha(...)` instead of Flutter-3.27-only `color.withValues(alpha: ...)`.
  - Avoid `CardTheme` vs `CardThemeData` breaking differences across Flutter minor releases.
- Never hallucinate unshared teammate screens: keep Screens 09–16 in `PendingMemberScreen` until Saif shares his finalized designs.
