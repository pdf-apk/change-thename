# Offline Cross-Platform PDF Reader (Android APK + Windows Desktop EXE)

Foundational codebase, data architecture, and structured audit logging engine for an offline cross-platform educational PDF reader built with Flutter.

---

## 1. Critical AI-Agent Teamwork & Folder Boundary Rules

To prevent merge conflicts and broken builds in a 100% AI-agent development workflow, strict directory ownership is enforced:

| Scope | Allowed Directories | Permitted Actions |
| :--- | :--- | :--- |
| **Data, Core & Logic Agent** | `lib/core/`, `lib/data/`, `lib/logic/`, `assets/` | Owns `AppLogger`, `LessonModel`, `LessonRepository`, `UserProgressService`, `PdfReaderController`, and offline assets. |
| **UI / Presentation Agent** | `lib/presentation/` | **Strictly restricted to `lib/presentation/`**. Must NEVER modify `lib/core/`, `lib/data/`, or `lib/logic/`. Consumes `PdfReaderController` and `LessonModel` as read-only contracts. |

### Structured Audit Logging Rule
Every state change, lesson switch, persistence operation, or error MUST be logged via `AppLogger` (`lib/core/logging/app_logger.dart`) with:
- `timestamp` (UTC ISO-8601)
- `eventType` (`NAVIGATE`, `LOAD`, `PERSIST`, `ERROR`)
- `action`
- Explicit `reason` string (`reason: "..."`)
- Optional `metadata`

---

## 2. Repository Structure

```text
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart
│   └── logging/
│       └── app_logger.dart
├── data/
│   ├── models/
│   │   └── lesson_model.dart
│   ├── repositories/
│   │   └── lesson_repository.dart
│   └── services/
│       └── user_progress_service.dart
├── logic/
│   └── controllers/
│       └── pdf_reader_controller.dart
├── presentation/
│   └── stub_screen.dart
└── main.dart
assets/
├── data/
│   └── lessons.json
└── pdfs/
    ├── book1.pdf
    └── book2.pdf
```

---

## 3. Flutter Platform Bootstrap (Android + Windows Desktop)

If cloning on a fresh machine where `android/` and `windows/` native runner folders have not yet been generated:

```bash
# Enable Windows Desktop support
flutter config --enable-windows-desktop

# Generate Android and Windows platform runners without overwriting existing lib/ or pubspec.yaml
flutter create --platforms=android,windows .

# Fetch dependencies and run static analysis
flutter pub get
flutter analyze

# Run on Windows Desktop or Android
flutter run -d windows
flutter build apk --release
```

---

## 4. Dynamic Git Remote Update (When Organization or Repository is Renamed)

Because `pdf-apk` (Organization) and `change-thename` (Repository) are temporary names and will be renamed in the future, team members and AI agents can dynamically update their local repository remote URL **without breaking local branches or upstream tracking**:

```bash
# 1. Inspect current remote URL
git remote -v

# 2. Update origin to the new Organization and Repository name
git remote set-url origin https://github.com/<NEW_ORG_NAME>/<NEW_REPO_NAME>.git

# 3. Verify the updated URL
git remote -v

# 4. Fetch latest refs and prune stale remote references safely
git fetch origin --prune

# 5. Verify branch tracking remains intact
git branch -vv
```
