# Architecture & Dual-Theme Design System (`Taskly`)

## 1. Dual-Theme Token Architecture
Both team palettes from `mad project.pdf` (Page 2) are implemented cleanly inside `mobile/lib/src/core/theme/app_theme.dart` via `ThemeExtension<TasklyColors>` and switchable live from Screen 22 (`Profile & Settings`):

| Token | Dark Theme (Hamna — Screens 01–08) | Light Theme (Ali — Screens 17–22) |
| :--- | :--- | :--- |
| `scaffoldBg` | `#0A0F14` (Obsidian) | `#F7F6F2` (Alabaster) |
| `headerBg` | `#0A0F14` | `#063154` (Sapphire) |
| `cardBg` | `#0F3D3E` (Deep Teal) | `#FFFFFF` |
| `cardBorder` | `#2E6F73` (Medium Teal) | `#D5DDE3` (Heather tint) |
| `primaryAction` | `#C6601F` (Burnt Terracotta) | `#2F9D94` (Scooter Teal) |
| `secondarySurface` | `#2E6F73` | `#025F67` (Blue Lagoon) |
| `textPrimary` | `#EADCC8` (Warm Cream) | `#063154` (Sapphire) |
| `textSecondary` | `#7FB3B8` (Ice Teal) | `#5A6B7A` |

## 2. Workstream Status
- **Backend (`backend/`)**: Neon PostgreSQL 16 schema (`db/schema.sql`) + FastAPI REST API (`app/main.py`) enforcing phone privacy pre-acceptance and atomic first-valid-acceptance.
- **Flutter Core (`mobile/lib/src/`)**: Dual theme, Urdu RTL + English localization, immutable models, mock/HTTP repository abstraction, and all 14 reusable widgets from Page 12 of the spec.
- **Screens 01–08 (Hamna)**: Implemented from `Taskly – Screens 01–08.pdf`.
- **Screens 09–16 (Saif)**: Stubbed cleanly in `PendingMemberScreen` until Saif shares his mockups.
- **Screens 17–22 (Ali)**: Implemented from Ali's finalized screens.
