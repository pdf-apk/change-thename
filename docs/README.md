# Offline Cross-Platform Flutter PDF Reader (`docs/README.md`)

A modular, offline-first educational PDF reader built for **Android (APK)** and **Windows Desktop (EXE)**. Designed for multi-agent collaboration with strict folder boundary isolation, structured reason-based action logging (`AppLogger`), and a centralized `docs/` directory for automated 10-minute Telegram bot notifications.

---

## 1. Architectural Boundaries & Multi-Agent Rules

- **Backend / Core / Data / Logic Scope (`lib/core/`, `lib/data/`, `lib/logic/`, `assets/`):**
  Managed exclusively by the Core/Architecture Agent.
- **UI / Presentation Scope (`lib/presentation/`):**
  Managed by the UI/Presentation Teammate Agent. UI widgets consume `PdfReaderController`, `LessonBuilderService`, `BookmarkService`, and `ThemeController` via `Provider` without modifying any files outside `lib/presentation/`.
- **Informational, Explanatory & Bot Monitoring Scope (`docs/`):**
  All project documentation, architectural explanations, UI handoff guides, audit logs, and Telegram bot feeds reside inside `docs/` so the Telegram bot can monitor changes every 10 minutes from a single dedicated folder.

---

## 2. Repository Structure

```text
├── docs/                                # پوشه اختصاصی اطلاعات، توضیحات و گزارش بات تلگرام
│   ├── TELEGRAM_BOT_FEED.md             # خلاصه تغییرات به زبان فارسی (آماده ارسال در تلگرام)
│   ├── latest_changes.json              # خروجی JSON ساختاریافته برای رصد ۱۰ دقیقه‌ای بات تلگرام
│   ├── AGENT_AUDIT_LOG.md               # تاریخچه کامل تغییرات معماری و ایجنت‌ها با ذکر دلیل
│   ├── UI_TEAMMATE_HANDOFF.md           # راهنمای فنی و توضیحات اتصال برای تیم UI
│   ├── README.md                        # مستندات کلی پروژه و نحوه بیلد گرفتن
│   └── system_audit_trail.log           # لاگ زنجیره‌ای تمام عملیات‌ها و سینک‌های گیت‌هاب
├── lib/
│   ├── core/
│   │   ├── constants/
│   │   │   └── app_constants.dart
│   │   └── logging/
│   │       └── app_logger.dart
│   ├── data/
│   │   ├── models/
│   │   │   ├── lesson_model.dart
│   │   │   └── bookmark_model.dart
│   │   ├── repositories/
│   │   │   └── lesson_repository.dart
│   │   └── services/
│   │       ├── user_progress_service.dart
│   │       ├── lesson_builder_service.dart
│   │       └── bookmark_service.dart
│   ├── logic/
│   │   └── controllers/
│   │       ├── pdf_reader_controller.dart
│   │       └── theme_controller.dart
│   ├── presentation/
│   │   └── stub_screen.dart
│   └── main.dart
├── assets/
│   ├── data/
│   │   └── lessons.json
│   └── pdfs/
│       ├── book1.pdf
│       └── book2.pdf
└── pubspec.yaml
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

# Run on Windows Desktop or build Android APK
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
```
