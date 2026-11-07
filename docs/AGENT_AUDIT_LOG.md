# Multi-Agent Architectural Audit & Change Log (`docs/AGENT_AUDIT_LOG.md`)

> **CRITICAL NOTICE FOR ALL AI AGENTS & TEAMMATES:**
> Every architectural change, file creation, model update, and controller expansion MUST be recorded in this file (`docs/AGENT_AUDIT_LOG.md`), in `docs/latest_changes.json`, AND in runtime `AppLogger` calls with an explicit `reason: "..."` string so subsequent agents and the 10-minute Telegram monitoring bot can trace the exact chain of decisions without ambiguity.

---

## Folder Boundary Lock (Strictly Enforced)

1. **Data, Core & Logic Agent Scope (LOCKED TO BACKEND/ARCH AGENT):**
   - `lib/core/` (`app_constants.dart`, `logging/app_logger.dart`)
   - `lib/data/` (`models/lesson_model.dart`, `models/bookmark_model.dart`, `repositories/lesson_repository.dart`, `services/user_progress_service.dart`, `services/lesson_builder_service.dart`, `services/bookmark_service.dart`)
   - `lib/logic/` (`controllers/pdf_reader_controller.dart`, `controllers/theme_controller.dart`)
   - `assets/` (`data/lessons.json`, `pdfs/book1.pdf`, `pdfs/book2.pdf`)
2. **Presentation / UI Agent Scope (LOCKED TO UI TEAMMATE AGENT):**
   - `lib/presentation/` (`stub_screen.dart` and future UI screens/widgets)
   - **Rule:** UI agents MUST NEVER modify `lib/core/`, `lib/data/`, or `lib/logic/`. They must only consume providers (`PdfReaderController`, `LessonBuilderService`, `BookmarkService`, `ThemeController`) and pass an explicit `reason` string to every method call.
3. **Informational, Explanatory & Audit Scope (DEDICATED `docs/` FOLDER FOR TELEGRAM BOT):**
   - `docs/TELEGRAM_BOT_FEED.md` (Human-readable Persian change feed for Telegram notifications)
   - `docs/latest_changes.json` (Machine-readable JSON payload polled every 10 minutes by the Telegram bot)
   - `docs/AGENT_AUDIT_LOG.md` (This chronological architectural audit log)
   - `docs/UI_TEAMMATE_HANDOFF.md` (Complete explanatory guide & UX requirements for the UI teammate)
   - `docs/README.md` (Full project documentation, build commands, and Git remote instructions)
   - `docs/system_audit_trail.log` (Append-only structured audit log blocks)

---

## Chronological Agent Change Trail

### [2026-11-07T18:42:00Z] — PHASE 2.5: Dedicated `docs/` Folder for 10-Minute Telegram Bot Monitoring
- **Agent Role:** Principal Flutter & Systems Software Architect
- **EventType:** `PERSIST`
- **Action:** Consolidated all informational, explanatory, handoff, and audit log files into `/docs/`.
- **Reason:** `"User configured a Telegram bot that checks for project updates every 10 minutes; centralized all documentation, explanations, handoff guides, and structured change feeds into the dedicated docs/ folder."`
- **Files Created / Moved into `docs/`:**
  - `docs/TELEGRAM_BOT_FEED.md`
  - `docs/latest_changes.json`
  - `docs/AGENT_AUDIT_LOG.md`
  - `docs/UI_TEAMMATE_HANDOFF.md`
  - `docs/README.md`
  - `docs/system_audit_trail.log`

---

### [2026-11-07T17:43:00Z] — PHASE 2.1: Dynamic Book Selection & Lesson 1..N Menu Specification
- **Agent Role:** Principal Flutter & Systems Software Architect
- **Commit:** `d7cc2c2`
- **EventType:** `PERSIST`
- **Action:** Documented dynamic book title and variable lesson count (`درس ۱` to `درس N`) navigation flow in `docs/UI_TEAMMATE_HANDOFF.md`.
- **Reason:** `"Ensure UI teammate builds a dynamic Book selection menu followed by a dynamic Lesson 1..N list derived from LessonRepository/LessonBuilderService without hardcoding book titles or lesson counts."`

---

### [2026-11-07T17:25:00Z] — PHASE 2: Feature Expansion, Dynamic Lesson Page Builder & Interactive Preview
- **Agent Role:** Principal Flutter & Systems Software Architect
- **Commit:** `67806cb`
- **EventType:** `LOAD` / `PERSIST` / `NAVIGATE`
- **Action:** Upgraded data models, added plug-and-play modular services (`LessonBuilderService`, `BookmarkService`, `ThemeController`), expanded `PdfReaderController` with zoom and in-PDF search, and upgraded `StubScreen` into a full Admin Calibration & Interactive Preview harness.
- **Reason:** `"Enable in-app calibration of lesson start/end page numbers with JSON export, support cross-book bookmarking, provide Light/Dark/Sepia eye-care reading themes, add PDF zoom and text search, and display a live collapsible AppLogger panel inside the app for instant multi-agent verification."`
- **Detailed File Audit Trail:**
  1. **`lib/core/constants/app_constants.dart` (UPDATED)**
     - **Reason:** `"Added SharedPreferences keys for lesson builder overrides (lesson_builder_overrides_json), bookmarks (user_bookmarks_json), reading theme mode (reading_theme_mode), and PDF zoom bounds (1.0x to 3.0x)."`
  2. **`lib/core/logging/app_logger.dart` (UPDATED)**
     - **Reason:** `"Added ValueNotifier<int> logCountNotifier to AppLogger so in-app live log panels in presentation layer rebuild reactively whenever any service records a structured log entry."`
  3. **`lib/data/models/lesson_model.dart` & `assets/data/lessons.json` (UPDATED)**
     - **Reason:** `"Added optional endPage (end_page) field to LessonModel alongside pageNumber (start page) with validation (endPage >= pageNumber) and pageRangeLabel helper for lesson boundary calibration."`
  4. **`lib/data/models/bookmark_model.dart` & `lib/data/services/bookmark_service.dart` (NEW)**
     - **Reason:** `"Created BookmarkModel and BookmarkService (ChangeNotifier) to add, remove, toggle, and list bookmarked pages across both PDF books with custom titles, timestamps, and AppLogger persistence tracing."`
  5. **`lib/data/services/lesson_builder_service.dart` (NEW)**
     - **Reason:** `"Created LessonBuilderService to allow adding or editing lessons (title, subject, bookPath, pageNumber, endPage), persisting calibration overrides in SharedPreferences, and exporting formatted JSON via exportJsonString() to clipboard and AppLogger."`
  6. **`lib/logic/controllers/theme_controller.dart` (NEW)**
     - **Reason:** `"Created ThemeController supporting Light, Dark, and Sepia eye-care modes persisted in SharedPreferences with full AppLogger audit entries."`
  7. **`lib/logic/controllers/pdf_reader_controller.dart` (UPDATED)**
     - **Reason:** `"Added zoomIn(), zoomOut(), resetZoom(), setZoomLevel(), searchText(), nextMatch(), prevMatch(), clearSearch(), switchBook(), and syncLessonsCatalog() with mandatory AppLogger calls and reason strings on every operation."`
  8. **`lib/presentation/stub_screen.dart` (UPDATED)**
     - **Reason:** `"Upgraded isolated presentation stub screen with Top Bar (Book 1/Book 2 quick switcher, Search dialog, Zoom +/- buttons, Theme selector, Bookmark toggle), Drawer (Lessons & Bookmarks tabs), Floating Lesson Page Builder calibration modal, and Collapsible Live Audit Log panel."`
  9. **`lib/main.dart` (UPDATED)**
     - **Reason:** `"Registered LessonRepository, UserProgressService, LessonBuilderService, BookmarkService, ThemeController, and PdfReaderController via MultiProvider for plug-and-play modularity."`

---

### [2026-11-07T17:14:00Z] — PHASE 1: Foundational Architecture & Core Logging Engine
- **Agent Role:** Principal Flutter & Systems Software Architect
- **Commit:** `27b26d6`
- **EventType:** `LOAD` / `PERSIST`
- **Action:** Created foundational offline PDF reader architecture for Android APK & Windows Desktop EXE.
- **Reason:** `"Establish zero-conflict folder isolation between data/logic and presentation, implement structured AppLogger with mandatory reason strings, and wire LessonRepository, UserProgressService, and PdfReaderController."`
