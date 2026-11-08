# گزارش نظارت معماری و تاریخچه کامل سورس (`docs/AGENT_AUDIT_LOG.md`)

> **قانون نظارتی پروژه (Multi-Agent Supervision Rule):**
> تمام تغییرات معماری، وضعیت فایل‌های سورس و تصمیمات فنی باید در این فایل (`docs/AGENT_AUDIT_LOG.md`)، در فایل لاگ زنجیره‌ای (`docs/system_audit_trail.log`) و در فراخوانی‌های `AppLogger` با ذکر صریح `reason: "..."` ثبت شوند تا همکار پروژه و بات تلگرام دید کاملی به وضعیت لحظه‌ای سورس داشته باشند.

---

## ۱. مرزبندی قفل‌شده پوشه‌ها بر اساس سورس کنونی

1. **بخش هسته، داده و منطق (قفل‌شده — بدون حق تغییر توسط تیم UI):**
   - `lib/core/constants/app_constants.dart` — مسیرهای ثابت `assets/data/lessons.json`، `assets/pdfs/book1.pdf`، `assets/pdfs/book2.pdf`، کلیدهای `SharedPreferences` و محدوده زوم (`1.0x` تا `3.0x`).
   - `lib/core/logging/app_logger.dart` — موتور ثبت لاگ ساخت‌یافته با `logCountNotifier` و خروجی جدولی کنسول.
   - `lib/data/models/lesson_model.dart` — مدل درس شامل `id`، `title`، `bookPath`، `pageNumber` (شروع)، `endPage` (پایان) و `subject` (نام کتاب).
   - `lib/data/models/bookmark_model.dart` — مدل نشان‌گذاری صفحات شامل `id`، `bookPath`، `pageNumber`، `title`، `lessonId` و `createdAt`.
   - `lib/data/repositories/lesson_repository.dart` — خواندن و اعتبارسنجی لیست درس‌ها از `assets/data/lessons.json` در زمان اجرای برنامه (فقط خواندنی).
   - `lib/data/services/user_progress_service.dart` — ذخیره و بازیابی آخرین کتاب، آخرین درس و آخرین صفحه مطالعه‌شده کاربر.
   - `lib/data/services/bookmark_service.dart` — مدیریت افزودن، حذف و لیست کردن صفحات نشان‌شده در هر دو کتاب PDF.
   - `lib/logic/controllers/pdf_reader_controller.dart` — کنترلر اصلی مدیریت PDF، تعویض بین کتاب ۱ و کتاب ۲، پرش به درس، بزرگ‌نمایی/کوچک‌نمایی و جستجو در متن PDF.
   - `lib/logic/controllers/theme_controller.dart` — مدیریت تم مطالعه (روشن `light`، تاریک `dark`، سپیا `sepia`).
   - `assets/data/lessons.json` و `assets/pdfs/book1.pdf`, `book2.pdf` — فایل‌های PDF و لیست درس‌ها که صرفاً قبل از بیلد تنظیم می‌شوند.

2. **بخش رابط کاربری (مخصوص همکار UI — `lib/presentation/`):**
   - `lib/presentation/stub_screen.dart` و سایر صفحات گرافیکی آینده.
   - **قانون مهم:** در داخل رابط کاربری و تنظیمات برنامه، هیچ گزینه‌ای برای تغییر فایل PDF یا ویرایش درس‌ها وجود ندارد. درس‌ها و PDFها در زمان بیلد مشخص و قفل می‌شوند.

3. **پوشه اختصاصی اطلاعات، توضیحات و نظارت بات تلگرام (`docs/`):**
   - `docs/TELEGRAM_BOT_FEED.md` — خلاصه وضعیت سورس و آخرین تغییرات به زبان فارسی برای بات تلگرام.
   - `docs/latest_changes.json` — خروجی JSON ساختاریافته برای بررسی ۱۰ دقیقه‌ای بات تلگرام.
   - `docs/UI_TEAMMATE_HANDOFF.md` — راهنمای فنی کامل سورس کنونی برای همکار بخش UI.
   - `docs/AGENT_AUDIT_LOG.md` — این فایل (گزارش نظارتی و فهرست کامل فایل‌های سورس).
   - `docs/README.md` — راهنمای ساختار پروژه، نحوه تنظیم درس‌ها قبل از بیلد و دستورات ساخت `APK` و `EXE`.
   - `docs/system_audit_trail.log` — لاگ زنجیره‌ای تمام رخدادها و سینک‌های گیت‌هاب.

---

## ۲. تاریخچه زمانی تغییرات (Chronological Audit Trail)

### [2026-11-08T14:22:00Z] — بازگردانی لاگ نظارتی و همگام‌سازی کامل مستندات با سورس کنونی
- **Action:** `DocsFolder.RestoredAndSyncedWithCurrentSource`
- **Reason:** `"Restored docs/system_audit_trail.log and updated all documentation in docs/ (UI_TEAMMATE_HANDOFF.md, README.md, AGENT_AUDIT_LOG.md, TELEGRAM_BOT_FEED.md, latest_changes.json) to accurately document the current clean source code for the UI teammate."`

### [2026-11-08T14:15:00Z] — خالص‌سازی کامل سورس‌کد و حذف ویرایشگر درون‌برنامه‌ای (Commit `afcf7e5`)
- **Action:** `SourceCode.CleanedAndPurified`
- **Reason:** `"Removed placeholder textbook titles, deleted LessonBuilderService and in-app page calibration modal, and locked the architecture so the 2 PDFs and lessons.json are configured strictly at build-time."`

### [2026-11-07T18:42:00Z] — تجمیع فایل‌های اطلاعاتی و توضیحاتی در پوشه `docs/` (Commit `e681d46`)
- **Action:** `DocsFolder.CentralizedForTelegramBot`
- **Reason:** `"Moved all informational, explanatory, handoff, and audit log files into the dedicated docs/ folder for 10-minute Telegram bot monitoring."`

### [2026-11-07T17:14:00Z] — پیاده‌سازی معماری پایه و موتور لاگینگ (Commit `27b26d6`)
- **Action:** `Architecture.Bootstrap`
- **Reason:** `"Created foundational offline PDF reader architecture for Android APK & Windows Desktop EXE with strict folder isolation and structured AppLogger."`
