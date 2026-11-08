# گزارش نظارت معماری و تاریخچه کامل سورس (`docs/AGENT_AUDIT_LOG.md`)

> **قانون نظارتی پروژه (Multi-Agent Supervision Rule):**
> تمام تغییرات معماری، وضعیت فایل‌های سورس و تصمیمات فنی در این فایل (`docs/AGENT_AUDIT_LOG.md`) ثبت می‌شوند تا همکار پروژه و سیستم اطلاع‌رسانی دید کاملی به وضعیت لحظه‌ای سورس داشته باشند.

---

## ۱. ساختار پوشه توضیحات (`docs/`)

- **`docs/PROJECT_EXPLANATION.md`**: توضیحات کامل و جامع همه بخش‌های پروژه (معماری، فایل‌های PDF و JSON درس‌ها، لایه Core، لایه Data، لایه Logic، فایل `main.dart` و دستورات بیلد).
- **`docs/UI_EXPLANATION.md`**: فایل توضیحاتی اختصاصی درباره **UI (رابط کاربری)** شامل کالبدشکافی کامل `lib/presentation/stub_screen.dart`، قوانین UI و نحوه اتصال ویجت‌ها به کنترلرها برای همکار بخش UI.
- **`docs/AGENT_AUDIT_LOG.md`**: گزارش نظارت بر پروژه و تاریخچه تغییرات سورس (همین فایل).
- **`docs/latest_changes.json`**: خلاصه آخرین وضعیت و تغییرات پروژه به فرمت JSON برای رصد ۱۰ دقیقه‌ای بات تلگرام.

---

## ۲. مرزبندی قفل‌شده پوشه‌های سورس (`lib/` و `assets/`)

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

2. **بخش رابط کاربری (`lib/presentation/` — مخصوص همکار UI):**
   - `lib/presentation/stub_screen.dart` و سایر صفحات گرافیکی آینده (توضیحات کامل در `docs/UI_EXPLANATION.md`).
   - **قانون مهم:** در داخل رابط کاربری و تنظیمات برنامه، هیچ گزینه‌ای برای تغییر فایل PDF یا ویرایش درس‌ها وجود ندارد. درس‌ها و PDFها در زمان بیلد مشخص و قفل می‌شوند.

---

## ۳. تاریخچه زمانی تغییرات (Chronological Audit Trail)

### [2026-11-08T14:38:00Z] — تفکیک و تکمیل توضیحات کل پروژه (`PROJECT_EXPLANATION.md`) و توضیحات اختصاصی UI (`UI_EXPLANATION.md`)
- **Action:** `DocsFolder.ProjectAndUiExplanationsCompleted`
- **Reason:** `"Created comprehensive explanations of all project layers in docs/PROJECT_EXPLANATION.md and a dedicated, detailed UI explanation file in docs/UI_EXPLANATION.md based on the current clean source code."`

### [2026-11-08T14:15:00Z] — خالص‌سازی کامل سورس‌کد و حذف ویرایشگر درون‌برنامه‌ای (Commit `afcf7e5`)
- **Action:** `SourceCode.CleanedAndPurified`
- **Reason:** `"Removed placeholder textbook titles, deleted LessonBuilderService and in-app page calibration modal, and locked the architecture so the 2 PDFs and lessons.json are configured strictly at build-time."`

### [2026-11-07T17:14:00Z] — پیاده‌سازی معماری پایه و موتور لاگینگ (Commit `27b26d6`)
- **Action:** `Architecture.Bootstrap`
- **Reason:** `"Created foundational offline PDF reader architecture for Android APK & Windows Desktop EXE with strict folder isolation and structured AppLogger."`
