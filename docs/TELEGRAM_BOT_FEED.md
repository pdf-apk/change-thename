# 📢 گزارش وضعیت سورس کنونی و تغییرات پروژه (`docs/TELEGRAM_BOT_FEED.md`)

> این فایل و کل پوشهٔ `docs/` به‌صورت اختصاصی برای پایش خودکار **بات تلگرام (هر ۱۰ دقیقه)** و اطلاع‌رسانی دقیق به همکار پروژه تنظیم شده‌اند.

---

## 📌 شناسنامه آخرین بروزرسانی
- **نام مخزن (Repository):** `pdf-apk/change-thename` (شاخه `main`)
- **پوشه اختصاصی اطلاعات و نظارت:** `docs/`
- **بازه بررسی بات تلگرام:** هر ۱۰ دقیقه
- **آخرین زمان بروزرسانی (UTC):** `2026-11-08T14:22:00Z`
- **وضعیت سورس‌کد:** خالص، تمیز و بدون هیچ‌گونه کد اضافی؛ آماده توسعه UI توسط همکار در `lib/presentation/` و آماده بیلد `APK` / `EXE`.

---

## ✅ خلاصه وضعیت فعلی سورس‌کد (Current Source Code Summary)

1. **معماری خالص ۲ کتاب PDF با درس‌های ثابت در زمان بیلد (`Build-Time Only`):**
   - فایل‌های `assets/pdfs/book1.pdf` و `assets/pdfs/book2.pdf` به همراه لیست درس‌ها در `assets/data/lessons.json` قبل از بیلد در سورس قرار می‌گیرند.
   - تمام قابلیت‌های ویرایشگر درون‌برنامه‌ای دروس/صفحات (`LessonBuilderService` و مودال کالیبراسیون) و عناوین درسی تستی به‌طور کامل از سورس حذف شدند تا کاربر نهایی نتواند در تنظیمات برنامه PDF یا درس‌ها را تغییر دهد.

2. **ساختار فعلی فایل‌های هسته و منطق (`lib/`):**
   - `lib/core/constants/app_constants.dart`: مسیرهای ثابت فایل‌های PDF و کلیدهای ذخیره‌سازی آخرین صفحه مطالعه، نشان‌شده‌ها و تم مطالعه.
   - `lib/core/logging/app_logger.dart`: موتور ثبت لاگ نظارتی (`NAVIGATE`, `LOAD`, `PERSIST`, `ERROR`) با الزام پارامتر `reason`.
   - `lib/data/models/lesson_model.dart` و `bookmark_model.dart`: مدل‌های داده غیرقابل تغییر (Immutable) برای درس‌ها و نشان‌شده‌ها.
   - `lib/data/repositories/lesson_repository.dart`: بارگذاری و اعتبارسنجی لیست درس‌ها از `assets/data/lessons.json`.
   - `lib/data/services/user_progress_service.dart` و `bookmark_service.dart`: ذخیره خودکار آخرین درس/صفحه مطالعه‌شده و لیست نشان‌شده‌ها در `SharedPreferences`.
   - `lib/logic/controllers/pdf_reader_controller.dart`: کنترلر کامل نمایش PDF، تعویض کتاب ۱ و ۲، پرش به درس، بزرگ‌نمایی (`1.0x` تا `3.0x`) و جستجو در متن PDF.
   - `lib/logic/controllers/theme_controller.dart`: کنترلر حالت مطالعه (روشن، تاریک، سپیا).
   - `lib/presentation/stub_screen.dart`: پوسته اولیه و تمیز رابط کاربری که همکار شما می‌تواند آن را در پوشه `lib/presentation/` توسعه دهد.

3. **مستندات کامل همکار در پوشه `docs/`:**
   - فایل `docs/system_audit_trail.log`: لاگ زنجیره‌ای کامل تمام مراحل پروژه (بازگردانی و تکمیل شد).
   - فایل `docs/UI_TEAMMATE_HANDOFF.md`: مستندات کامل تمامی کلاس‌ها، متدها و فیلدهای سورس کنونی برای رفیق/همکار بخش UI.
   - فایل `docs/AGENT_AUDIT_LOG.md`: گزارش نظارتی کامل فایل‌به‌فایل بر اساس سورس کنونی.
   - فایل `docs/README.md`: راهنمای ساختار فعلی پروژه، نحوه جایگذاری PDFها و بیلد گرفتن خروجی اندروید و ویندوز.

---

## 🔗 لینک‌های مستقیم Raw برای بات تلگرام
- **JSON وضعیت آخرین تغییرات:**
  `https://raw.githubusercontent.com/pdf-apk/change-thename/main/docs/latest_changes.json`
- **گزارش کامل فارسی تلگرام:**
  `https://raw.githubusercontent.com/pdf-apk/change-thename/main/docs/TELEGRAM_BOT_FEED.md`
- **راهنمای کامل همکار UI:**
  `https://raw.githubusercontent.com/pdf-apk/change-thename/main/docs/UI_TEAMMATE_HANDOFF.md`
- **لاگ زنجیره‌ای نظارت سیستم:**
  `https://raw.githubusercontent.com/pdf-apk/change-thename/main/docs/system_audit_trail.log`
