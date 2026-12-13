# Taskly — Mobile App (Flutter)

Flutter 3.24+ / Dart 3.5+ Android-first client for **Taskly** (`service_platform`).

## Current Screen Implementation Status
- **Member 1 (Hamna) — Screens 01–08**: Implemented from `Taskly – Screens 01–08.pdf` (Splash, Language Selection, Role Selection, Simple Phone Entry, Worker Home, Swipe Job Feed, Job Details, Worker Profile Setup).
- **Member 2 (Saif) — Screens 09–16**: Clean route stubs in `lib/src/features/saif_placeholders/pending_member_screen.dart`, awaiting Saif's screen designs.
- **Member 3 (Ali) — Screens 17–22**: Implemented from Ali's finalized Taskly screens (Interested Workers, Worker Profile Details, Send Selection Request, My Jobs / Bookings, Chat & Notifications, Profile & Settings).

## Local Setup in Android Studio
1. Generate platform folders matching your local Flutter & Android Studio SDK:
   ```bash
   cd mobile
   flutter create . --platforms=android
   flutter pub get
   flutter analyze
   flutter run
   ```
2. By default, `ApiConfig.useMockData` is `true` so all implemented flows work offline immediately. Flip it to `false` once `backend/` is running against Neon PostgreSQL.
