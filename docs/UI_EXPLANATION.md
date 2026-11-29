# توضیحات کامل و اختصاصی بخش UI — رابط کاربری Glassmorphism (`docs/UI_EXPLANATION.md`)

این فایل **منحصراً مربوط به توضیحات بخش UI (رابط کاربری)** پروژه است. رابط کاربری کامل اپلیکیشن با سبک **گلس‌مورفیزم (Glassmorphism)** در پوشهٔ `lib/presentation/` پیاده‌سازی و به تمام کنترلرهای بک‌اند متصل شده است.

---

## ۱. ساختار فایل‌های بخش UI (`lib/presentation/`)

1. **`lib/presentation/stub_screen.dart` (صفحه اصلی کتاب‌خوان):**
   - طراحی کاملاً راست‌به‌چپ (RTL فارسی) با پس‌زمینه گرادیانت و گوی‌های نوری ملایم (`GlassAmbientBackdrop`).
   - **نوار بالایی شیشه‌ای معلق (Floating Glass Top Bar):** دکمه باز کردن منو، نمایش عنوان درس و کتاب فعلی، تعویض سریع کتاب ۱ و ۲ در نمایشگرهای عریض، جستجو، نشان‌گذاری صفحه (Bookmark) و دکمه تغییر سریع حالت مطالعه (روشن / سپیا / شب).
   - **بوم نمایش PDF (`SfPdfViewer.asset`):** محصور در کادر شیشه‌ای با گوشه‌های گرد، اعمال خودکار فیلتر رنگی محافظ چشم (`themeController.pdfReadingColorFilter`) و نمایش لودینگ یا خطای شیشه‌ای در صورت نیاز.
   - **نوار کنترل پایینی شیشه‌ای معلق (Floating Glass Bottom Dock):** دکمه‌های صفحه قبل/بعد، نمایشگر شماره صفحه قابل کلیک (برای باز کردن دیالوگ شیشه‌ای **«رفتن به صفحه»**)، دکمه‌های زوم (`-` / `100%` / `+`) و دکمه **حالت مطالعه تمام‌صفحه (Focus Mode)**.
2. **`lib/presentation/widgets/glass_container.dart` (اجزای پایه گلس‌مورفیزم):**
   - `GlassThemePalette.of(mode)`: پالت رنگ هماهنگ شیشه‌ای برای هر ۳ حالت **روشن (`Light`)**، **سپیا (`Sepia`)** و **شب (`Dark`)**.
   - `GlassContainer`، `GlassIconButton` و `GlassAmbientBackdrop` با `BackdropFilter(ImageFilter.blur)`.
3. **`lib/presentation/widgets/reader_glass_drawer.dart` (منوی کشویی شیشه‌ای):**
   - انتخابگر شیشه‌ای بین **کتاب ۱** و **کتاب ۲**.
   - تب **«درس‌ها»:** نمایش فهرست داینامیک درس‌های کتاب فعال (`pdfController.currentBookLessons`) به همراه بازه صفحات و علامت درس فعال.
   - تب **«نشان‌شده‌ها»:** لیست تمام صفحات Bookmark شده با قابلیت پرش مستقیم یا حذف نشان.
   - فوتر تغییر حالت مطالعه (روشن / سپیا / شب) — **بدون هیچ گزینه یا تنظیماتی برای تغییر فایل PDF یا ویرایش درس‌ها**.
4. **`lib/presentation/widgets/reader_search_bar.dart` (نوار جستجوی شیشه‌ای در متن PDF):**
   - جستجوی مستقیم داخل متن PDF فعلی، نمایش تعداد نتایج (`نتیجه X از Y`) و دکمه‌های حرکت بین نتایج (`prevMatch` / `nextMatch`).

---

## ۲. بیلد خودکار APK اندروید در گیت‌هاب (GitHub Actions)

فایل **`.github/workflows/build-apk.yml`** به ریپازیتوری اضافه شده است و با هر Push روی برنچ `main`:
1. پروژه فلاتر و پلتفرم اندروید را آماده می‌کند.
2. `flutter pub get` و `flutter analyze` را اجرا می‌کند.
3. فایل نصبی نهایی `flutter build apk --release` را می‌سازد.
4. فایل خروجی **`offline-pdf-reader.apk`** را هم در بخش **GitHub Actions Artifacts** و هم در بخش **GitHub Releases (`latest-apk`)** برای دانلود مستقیم قرار می‌دهد.
