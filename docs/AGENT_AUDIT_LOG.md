# Multi-Agent Architectural Audit & Change Log (`docs/AGENT_AUDIT_LOG.md`)

> **CRITICAL NOTICE FOR ALL AI AGENTS & TEAMMATES:**
> Every architectural change, file creation, model update, and controller expansion MUST be recorded in `docs/AGENT_AUDIT_LOG.md`, `docs/latest_changes.json`, AND in runtime `AppLogger` calls with an explicit `reason: "..."` string.

---

## Folder Boundary Lock (Strictly Enforced)

1. **Data, Core & Logic Agent Scope (LOCKED TO BACKEND/ARCH AGENT):**
   - `lib/core/` (`app_constants.dart`, `logging/app_logger.dart`)
   - `lib/data/` (`models/lesson_model.dart`, `models/bookmark_model.dart`, `repositories/lesson_repository.dart`, `services/user_progress_service.dart`, `services/bookmark_service.dart`)
   - `lib/logic/` (`controllers/pdf_reader_controller.dart`, `controllers/theme_controller.dart`)
   - `assets/` (`data/lessons.json`, `pdfs/book1.pdf`, `pdfs/book2.pdf`)
2. **Presentation / UI Agent Scope (LOCKED TO UI TEAMMATE AGENT):**
   - `lib/presentation/` (`stub_screen.dart` and future UI screens/widgets)
   - **Rule:** UI agents MUST NEVER modify `lib/core/`, `lib/data/`, or `lib/logic/`. They must only consume providers (`PdfReaderController`, `BookmarkService`, `ThemeController`) and pass an explicit `reason` string to every method call.
3. **Informational, Explanatory & Audit Scope (DEDICATED `docs/` FOLDER FOR TELEGRAM BOT):**
   - `docs/TELEGRAM_BOT_FEED.md` (Human-readable Persian change feed for Telegram notifications)
   - `docs/latest_changes.json` (Machine-readable JSON payload polled every 10 minutes by the Telegram bot)
   - `docs/AGENT_AUDIT_LOG.md` (This chronological architectural audit log)
   - `docs/UI_TEAMMATE_HANDOFF.md` (Complete explanatory guide & UX requirements for the UI teammate)
   - `docs/README.md` (Full project documentation, build commands, and Git remote instructions)
   - `docs/system_audit_trail.log` (Append-only structured audit log blocks)

---

## Chronological Agent Change Trail

### [2026-11-08T14:15:00Z] — PHASE 3: Source Code Cleanup & Purification (Pure Build-Time Offline App)
- **Agent Role:** Principal Flutter & Systems Software Architect
- **EventType:** `PERSIST` / `LOAD`
- **Action:** Stripped out in-app lesson calibration/editing features, removed mock course names (ریاضی و فیزیک), and established a pure offline reader architecture where PDFs and lessons are configured before build.
- **Reason:** `"User requested a clean, pure codebase without placeholder textbook names and strictly without any in-app settings to modify PDFs or lessons. PDFs and lesson boundaries are defined once at build-time in assets/data/lessons.json."`
- **Detailed File Audit Trail:**
  1. **`lib/data/services/lesson_builder_service.dart` (DELETED)**
     - **Reason:** `"Removed runtime lesson editor service to ensure lessons cannot be altered from inside the running app."`
  2. **`lib/core/constants/app_constants.dart` (CLEANED)**
     - **Reason:** `"Removed prefLessonOverridesJson key; only persistent bookmarks and theme mode remain."`
  3. **`assets/data/lessons.json` (CLEANED)**
     - **Reason:** `"Replaced placeholder 10th grade math/physics titles with clean neutral curriculum model: کتاب ۱ (درس ۱، درس ۲) and کتاب ۲ (درس ۱، درس ۲)."`
  4. **`lib/presentation/stub_screen.dart` (CLEANED)**
     - **Reason:** `"Removed LessonPageBuilderModal, removed floating action button, and streamlined drawer to dynamic lesson list for active book."`
  5. **`lib/main.dart` (CLEANED)**
     - **Reason:** `"Removed LessonBuilderService from MultiProvider; directly initialized PdfReaderController with bundled lessons manifest."`

---

### [2026-11-07T18:42:00Z] — PHASE 2.5: Dedicated `docs/` Folder for 10-Minute Telegram Bot Monitoring
- **Agent Role:** Principal Flutter & Systems Software Architect
- **EventType:** `PERSIST`
- **Action:** Consolidated all informational, explanatory, handoff, and audit log files into `/docs/`.
- **Reason:** `"User configured a Telegram bot that checks for project updates every 10 minutes; centralized all documentation, explanations, handoff guides, and structured change feeds into the dedicated docs/ folder."`

---

### [2026-11-07T17:14:00Z] — PHASE 1: Foundational Architecture & Core Logging Engine
- **Agent Role:** Principal Flutter & Systems Software Architect
- **Commit:** `27b26d6`
- **EventType:** `LOAD` / `PERSIST`
- **Action:** Created foundational offline PDF reader architecture for Android APK & Windows Desktop EXE.
