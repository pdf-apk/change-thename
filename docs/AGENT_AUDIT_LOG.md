# گزارش نظارت معماری و تاریخچه کامل سورس (`docs/AGENT_AUDIT_LOG.md`)

> **قانون نظارتی پروژه (Multi-Agent Supervision Rule):**
> تمام تغییرات معماری، وضعیت فایل‌های سورس و تصمیمات فنی در این فایل (`docs/AGENT_AUDIT_LOG.md`) ثبت می‌شوند تا همکار پروژه و سیستم اطلاع‌رسانی دید کاملی به وضعیت لحظه‌ای سورس داشته باشند.

---

## ۱. ساختار پوشه توضیحات (`docs/`)

- **`docs/PROJECT_EXPLANATION.md`**: توضیحات کامل و جامع همه بخش‌های پروژه (معماری، فایل‌های PDF و JSON درس‌ها، لایه Core، لایه Data، لایه Logic، فایل `main.dart` و دستورات بیلد).
- **`docs/UI_EXPLANATION.md`**: فایل توضیحاتی اختصاصی درباره **UI گلس‌مورفیزم (Glassmorphism)** و بیلد خودکار APK در گیت‌هاب.
- **`docs/AGENT_AUDIT_LOG.md`**: گزارش نظارت بر پروژه و تاریخچه تغییرات سورس (همین فایل).
- **`docs/latest_changes.json`**: خلاصه آخرین وضعیت و تغییرات پروژه به فرمت JSON برای رصد ۱۰ دقیقه‌ای بات تلگرام.

---

## ۲. تاریخچه زمانی تغییرات (Chronological Audit Trail)

### [2026-12-01T09:58:00Z] — نسخه ۱.۱.۰: رفع کامل لگ، صفحه شروع جدید بدون پیش‌بارگذاری PDF، فونت وزیرمتن، نشان Parham ✦ Amir و سیستم بروزرسانی گیت‌هاب
- **Action:** `Release.V110PerformanceHomeScreenAndUpdater`
- **Reason:** `"Eliminated Android UI lag, introduced zero-preload HomeScreen, bundled Vazirmatn UI font, added Parham & Amir emerald-gold signature badge, renamed app/APK to تفسیر آیات دهم / tafsir-ayat-dahom.apk, and added in-app GitHub Releases update check."`
- **Modified & Added Files:**
  - `assets/fonts/Vazirmatn-Regular.ttf` و `Vazirmatn-Bold.ttf`: فونت استاندارد فارسی برای کل رابط کاربری.
  - `lib/presentation/home_screen.dart`: صفحه شروع جدید با تم زمردی-طلایی، انتخاب کتاب و فهرست درس‌ها بدون بارگذاری اولیه PDF و دکمه‌های نشان‌شده‌ها و بروزرسانی.
  - `lib/presentation/stub_screen.dart`: بهینه‌سازی عملکردی کامل (حذف `BackdropFilter` زنده روی PDF، حذف `ColorFiltered` در حالت روشن، جداسازی ویوئر با `RepaintBoundary` و `context.select`).
  - `lib/presentation/widgets/glass_container.dart`: افزودن سوئیچ `enableBlur` و کامپوننت `CreatorsSignatureBadge` (`Parham ✦ Amir`).
  - `lib/presentation/widgets/reader_glass_drawer.dart`: منوی کشویی سبک بدون لگ به همراه دکمه صفحه اصلی، بروزرسانی و نشان سازندگان.
  - `lib/data/services/app_update_service.dart` و `lib/presentation/widgets/update_check_dialog.dart`: بررسی دستی بروزرسانی از GitHub Releases و دانلود نسخه جدید.
  - `.github/workflows/build-apk.yml`: تنظیم نام برنامه (`تفسیر آیات دهم`)، نام خروجی APK (`tafsir-ayat-dahom.apk`)، افزودن مجوز اینترنت فقط برای چک آپدیت و درج خودکار نسخه در عنوان Release.

### [2026-11-29T17:15:00Z] — جایگذاری هر دو فایل PDF اصلی و تکمیل دقیق `assets/data/lessons.json`
- **Action:** `Assets.RealPdfsAndLessonsJsonPopulated`
- **Reason:** `"Bundled real 40-page book1.pdf (دهم تجربی و ریاضی, 7 lessons) and 50-page book2.pdf (دهم انسانی, 8 lessons), populated assets/data/lessons.json with verified start/end pages, and pushed to GitHub to trigger final APK release build."`
- **Modified Files:**
  - `assets/pdfs/book1.pdf`: فایل اصلی «تفسیر آیات دین و زندگی پایه دهم تجربی و ریاضی» (۴۰ صفحه).
  - `assets/pdfs/book2.pdf`: فایل اصلی «تفسیر آیات دین و زندگی پایه دهم انسانی» (۵۰ صفحه).
  - `assets/data/lessons.json`: تعریف کامل مقدمه/فهرست و تمام ۷ درس کتاب اول و ۸ درس کتاب دوم با `page_number` و `end_page` دقیق.
  - `lib/presentation/widgets/reader_glass_drawer.dart`: تنظیم تک‌خطی و تمیز عنوان کتاب‌ها روی دکمه تعویض کتاب.

### [2026-11-29T10:35:00Z] — پیاده‌سازی کامل UI گلس‌مورفیزم (Glassmorphism) و راه‌اندازی بیلد خودکار APK روی GitHub Actions
- **Action:** `Presentation.GlassmorphismUiAndApkPipelineCompleted`
- **Reason:** `"Completed full Glassmorphism Flutter UI across lib/presentation/ (stub_screen.dart, glass_container.dart, reader_glass_drawer.dart, reader_search_bar.dart), updated pubspec.yaml to Flutter 3.50+ compatible package versions, and added .github/workflows/build-apk.yml for automatic APK build & direct GitHub Release download."`
- **Modified Files:**
  - `lib/presentation/widgets/glass_container.dart`: پالت رنگ و کامپوننت‌های پایه گلس‌مورفیزم برای ۳ تم روشن، سپیا و شب.
  - `lib/presentation/widgets/reader_glass_drawer.dart`: منوی کشویی شیشه‌ای با سوییچر کتاب ۱ و ۲، لیست درس‌ها، لیست نشان‌شده‌ها و انتخاب حالت مطالعه.
  - `lib/presentation/widgets/reader_search_bar.dart`: نوار جستجوی شیشه‌ای در متن PDF با پیمایش نتایج.
  - `lib/presentation/stub_screen.dart`: صفحه اصلی کتاب‌خوان با نوار بالا و پایین شیشه‌ای معلق، دیالوگ پرش به صفحه، کنترل زوم و حالت تمام‌صفحه.
  - `.github/workflows/build-apk.yml`: پایپ‌لاین خودکار GitHub Actions برای ساخت `app-release.apk` و انتشار لینک دانلود مستقیم در GitHub Releases (`latest-apk`).
  - `pubspec.yaml`: بروزرسانی نسخه‌های `syncfusion_flutter_pdfviewer` (`^35.2.13`)، `provider` و `shared_preferences` برای سازگاری کامل با Flutter Stable.

### [2026-11-17T13:50:00Z] — رفع کامل ارورهای گیت‌هاب، حذف فایل‌های معیوب Bun و جایگزینی فایل‌های PDF چندصفحه‌ای استاندارد
- **Action:** `Repository.ErrorsFixedAndValidPdfsGenerated`
- **Reason:** `"Removed broken Bun package.json and server.js, restored clean pubspec.yaml, and generated valid multi-page PDF 1.4 documents (20-page book1.pdf and 30-page book2.pdf)."`

### [2026-11-08T15:10:00Z] — دیباگ کامل کنترلرها و پاک‌سازی سورس
- **Action:** `Presentation.ClearedAndBackendDebugged`
- **Reason:** `"Debugged and polished PdfReaderController, ThemeController, and LessonModel."`
