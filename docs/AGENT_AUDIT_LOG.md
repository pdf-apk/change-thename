# گزارش نظارت معماری و تاریخچه کامل سورس (`docs/AGENT_AUDIT_LOG.md`)

> **قانون نظارتی پروژه (Multi-Agent Supervision Rule):**
> تمام تغییرات معماری، وضعیت فایل‌های سورس و تصمیمات فنی در این فایل (`docs/AGENT_AUDIT_LOG.md`) ثبت می‌شوند تا همکار پروژه و سیستم اطلاع‌رسانی دید کاملی به وضعیت لحظه‌ای سورس داشته باشند.

---

## ۱. ساختار پوشه توضیحات (`docs/`)

- **`docs/PROJECT_EXPLANATION.md`**: توضیحات کامل و جامع همه بخش‌های پروژه (معماری، فایل‌های PDF و JSON درس‌ها، لایه Core، لایه Data، لایه Logic، فایل `main.dart` و دستورات بیلد).
- **`docs/UI_EXPLANATION.md`**: فایل توضیحاتی اختصاصی درباره **UI (رابط کاربری)** شامل وضعیت صفحه خام `lib/presentation/stub_screen.dart`، قوانین UI و راهنمای کامل اتصال ویجت‌های گرافیکی جدید به کنترلرها برای همکار بخش UI.
- **`docs/AGENT_AUDIT_LOG.md`**: گزارش نظارت بر پروژه و تاریخچه تغییرات سورس (همین فایل).
- **`docs/latest_changes.json`**: خلاصه آخرین وضعیت و تغییرات پروژه به فرمت JSON برای رصد ۱۰ دقیقه‌ای بات تلگرام.

---

## ۲. مرزبندی قفل‌شده پوشه‌های سورس (`lib/` و `assets/`)

1. **بخش هسته، داده و منطق (دیباگ‌شده و قفل‌شده — بدون حق تغییر توسط تیم UI):**
   - `lib/core/constants/app_constants.dart` — مسیرهای ثابت `assets/data/lessons.json`، `assets/pdfs/book1.pdf`، `assets/pdfs/book2.pdf`، کلیدهای `SharedPreferences` و محدوده زوم (`1.0x` تا `3.0x`).
   - `lib/core/logging/app_logger.dart` — موتور ثبت لاگ ساخت‌یافته با `logCountNotifier` و خروجی جدولی کنسول.
   - `lib/data/models/lesson_model.dart` — مدل درس شامل `id`، `title`، `bookPath`، `pageNumber` (شروع)، `endPage` (پایان)، `subject` (نام کتاب) و متد `containsPage`.
   - `lib/data/models/bookmark_model.dart` — مدل نشان‌گذاری صفحات شامل `id`، `bookPath`، `pageNumber`، `title`، `lessonId` و `createdAt`.
   - `lib/data/repositories/lesson_repository.dart` — خواندن و اعتبارسنجی لیست درس‌ها از `assets/data/lessons.json` در زمان اجرای برنامه (فقط خواندنی).
   - `lib/data/services/user_progress_service.dart` — ذخیره و بازیابی آخرین کتاب، آخرین درس و آخرین صفحه مطالعه‌شده کاربر.
   - `lib/data/services/bookmark_service.dart` — مدیریت افزودن، حذف و لیست کردن صفحات نشان‌شده در هر دو کتاب PDF.
   - `lib/logic/controllers/pdf_reader_controller.dart` — کنترلر اصلی مدیریت PDF، تعویض بین کتاب ۱ و کتاب ۲، پرش به درس، متدهای `nextPage`/`previousPage`/`currentBookLessons`، بزرگ‌نمایی/کوچک‌نمایی و جستجو در متن PDF.
   - `lib/logic/controllers/theme_controller.dart` — مدیریت تم مطالعه (روشن `light`، تاریک `dark`، سپیا `sepia`) به همراه فیلتر رنگی آماده `pdfReadingColorFilter`.
   - `assets/data/lessons.json` و `assets/pdfs/book1.pdf`, `book2.pdf` — فایل‌های PDF و لیست درس‌ها که صرفاً قبل از بیلد تنظیم می‌شوند.

2. **بخش رابط کاربری (`lib/presentation/` — مخصوص همکار UI):**
   - `lib/presentation/stub_screen.dart` از تمام UIهای قبلی پاک‌سازی شد و به صورت یک `Scaffold` خام و تمیز آماده تحویل به همکار UI است (توضیحات کامل در `docs/UI_EXPLANATION.md`).
   - **قانون مهم:** در داخل رابط کاربری و تنظیمات برنامه، هیچ گزینه‌ای برای تغییر فایل PDF یا ویرایش درس‌ها نباید وجود داشته باشد. درس‌ها و PDFها در زمان بیلد مشخص و قفل می‌شوند.

---

## ۳. تاریخچه زمانی تغییرات (Chronological Audit Trail)

### [2026-11-16T17:20:00Z] — ایجاد `package.json` و `server.js` برای سازگاری کامل با محیط ران‌تایم Bun در Google AI Studio
- **Action:** `AIStudio.BunCompatibilityAdded`
- **Reason:** `"Created package.json and a lightweight server.js so Google AI Studio's Bun container sandbox installs and runs without error while preserving Flutter architecture and serving project status."`
- **Modified Files:**
  - `package.json`: مانیفست استاندارد Node/Bun جهت گذراندن بدون خطای `bun install` و `bun run dev` در ساندباکس استودیو.
  - `server.js`: وب‌سرور داخلی Bun برای نمایش اطلاعات پروژه و لیست درس‌های `lessons.json` در تب پیش‌نمایش.
  - `docs/latest_changes.json`: به‌روزرسانی وضعیت فاز برای ابزارهای مانیتورینگ.
  - `docs/AGENT_AUDIT_LOG.md`: ثبت لاگ نظارتی.

### [2026-11-16T17:00:00Z] — افزودن پکیج‌های استاندارد سریال‌سازی JSON به پروژه (`pubspec.yaml`)
- **Action:** `Dependencies.JsonPackagesAdded`
- **Reason:** `"Added official Dart/Flutter JSON serialization packages json_annotation (^4.9.0) in dependencies and build_runner (^2.4.9) + json_serializable (^6.8.0) in dev_dependencies, fully compatible with Dart >=3.2.0 and existing models."`
- **Modified Files:**
  - `pubspec.yaml`: افزودن `json_annotation: ^4.9.0` به `dependencies` و افزودن `build_runner: ^2.4.9` و `json_serializable: ^6.8.0` به `dev_dependencies`.
  - `docs/latest_changes.json`: به‌روزرسانی وضعیت فاز و اکشن برای مانیتورینگ.
  - `docs/AGENT_AUDIT_LOG.md`: ثبت لاگ نظارتی تغییرات نیازمندی‌ها.

### [2026-11-08T15:10:00Z] — حذف کامل UIهای قبلی از `stub_screen.dart` و دیباگ کامل کنترلرها برای تحویل به همکار UI
- **Action:** `Presentation.ClearedAndBackendDebugged`
- **Reason:** `"Removed all pre-built UI widgets from lib/presentation/stub_screen.dart so the UI teammate can build the interface from scratch, and debugged/polished PdfReaderController, ThemeController, and LessonModel."`
- **Modified Files:**
  - `lib/presentation/stub_screen.dart`: حذف تمام ویجت‌های قبلی (AppBar، Drawer، دیالوگ جستجو و پنل لاگ) و تبدیل به یک `Scaffold` خام و تمیز مخصوص همکار UI.
  - `lib/logic/controllers/pdf_reader_controller.dart`: حذف متد مرده `syncLessonsCatalog`، ریست کردن `_totalPagesCount` هنگام تعویض کتاب، افزودن `pdfViewerController.dispose()`، و اضافه کردن متدها و پراپرتی‌های کمکی (`currentBookLessons`, `lessonsForBook`, `availableBooks`, `getBookTitle`, `nextPage`, `previousPage`, `hasNextPage`, `hasPreviousPage`).
  - `lib/logic/controllers/theme_controller.dart`: انتقال فیلتر رنگی محافظ چشم و حالت شب PDF (`pdfReadingColorFilter`) به داخل `ThemeController` تا کد آن آماده استفاده توسط همکار UI باشد.
  - `lib/data/models/lesson_model.dart`: مقاوم‌سازی پارس کردن اعداد در `fromJson` و افزودن متد `containsPage`.
  - `docs/UI_EXPLANATION.md` و `docs/PROJECT_EXPLANATION.md`: بروزرسانی کامل مستندات بر اساس وضعیت جدید.

### [2026-11-08T14:38:00Z] — تفکیک و تکمیل توضیحات کل پروژه (`PROJECT_EXPLANATION.md`) و توضیحات اختصاصی UI (`UI_EXPLANATION.md`)
- **Action:** `DocsFolder.ProjectAndUiExplanationsCompleted`
- **Reason:** `"Created comprehensive explanations of all project layers in docs/PROJECT_EXPLANATION.md and a dedicated, detailed UI explanation file in docs/UI_EXPLANATION.md based on the current clean source code."`

### [2026-11-08T14:15:00Z] — خالص‌سازی کامل سورس‌کد و حذف ویرایشگر درون‌برنامه‌ای (Commit `afcf7e5`)
- **Action:** `SourceCode.CleanedAndPurified`
- **Reason:** `"Removed placeholder textbook titles, deleted LessonBuilderService and in-app page calibration modal, and locked the architecture so the 2 PDFs and lessons.json are configured strictly at build-time."`

### [2026-11-07T17:14:00Z] — پیاده‌سازی معماری پایه و موتور لاگینگ (Commit `27b26d6`)
- **Action:** `Architecture.Bootstrap`
- **Reason:** `"Created foundational offline PDF reader architecture for Android APK & Windows Desktop EXE with strict folder isolation and structured AppLogger."`
