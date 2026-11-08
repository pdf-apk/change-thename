# Offline Cross-Platform Flutter PDF Reader (`docs/README.md`)

برنامه کتاب‌خوان و جزوه‌خوان آفلاین کراس‌پلتفرم برای **اندروید (APK)** و **ویندوز دسکتاپ (EXE)** با معماری ماژولار، تفکیک کامل لایه‌های بک‌اند و UI، سیستم نظارت لاگ (`AppLogger`) و پوشه اختصاصی `docs/` برای اطلاع‌رسانی خودکار بات تلگرام.

---

## ۱. نحوه کارکرد و آماده‌سازی قبل از بیلد (Build-Time Configuration)

در این پروژه، **تغییر دادن فایل‌های PDF یا ویرایش درس‌ها از داخل تنظیمات خود برنامه غیرفعال است** تا کاربر نهایی نتواند ساختار درس‌ها را دستکاری کند. روند آماده‌سازی و بیلد گرفتن به این شکل است:

1. **قرار دادن ۲ فایل PDF:**
   دو فایل PDF مورد نظر خود را با نام‌های `book1.pdf` و `book2.pdf` در مسیر `assets/pdfs/` قرار دهید.
2. **مشخص کردن درس‌ها و صفحات در `assets/data/lessons.json`:**
   در فایل `assets/data/lessons.json`، عنوان هر کتاب (`subject`)، عنوان هر درس (`title`)، فایل کتاب (`book_path`) و شماره صفحه شروع (`page_number`) و پایان (`end_page`) را مشخص کنید:
   ```json
   [
     {
       "id": "book1_lesson_01",
       "title": "درس ۱",
       "book_path": "assets/pdfs/book1.pdf",
       "page_number": 1,
       "end_page": 10,
       "subject": "کتاب ۱"
     },
     {
       "id": "book2_lesson_01",
       "title": "درس ۱",
       "book_path": "assets/pdfs/book2.pdf",
       "page_number": 1,
       "end_page": 15,
       "subject": "کتاب ۲"
     }
   ]
   ```
3. **گرفتن خروجی نهایی (APK / EXE):**
   پس از تنظیم فایل بالا، خروجی اندروید یا ویندوز گرفته می‌شود.

---

## ۲. ساختار دقیق فایل‌های سورس کنونی (Repository Structure)

```text
├── docs/                                # پوشه اختصاصی اطلاعات، توضیحات همکار و بات تلگرام
│   ├── TELEGRAM_BOT_FEED.md             # خلاصه وضعیت سورس و آخرین تغییرات (مخصوص تلگرام)
│   ├── latest_changes.json              # خروجی JSON ساختاریافته برای رصد ۱۰ دقیقه‌ای بات تلگرام
│   ├── UI_TEAMMATE_HANDOFF.md           # مستندات کامل فنی سورس کنونی برای همکار بخش UI
│   ├── AGENT_AUDIT_LOG.md               # گزارش نظارت معماری و فهرست کامل فایل‌های سورس
│   ├── README.md                        # راهنمای کلی پروژه، تنظیم درس‌ها و دستورات بیلد
│   └── system_audit_trail.log           # لاگ زنجیره‌ای تمام عملیات‌ها و سینک‌های گیت‌هاب
├── lib/
│   ├── core/
│   │   ├── constants/
│   │   │   └── app_constants.dart       # مسیرهای ثابت فایل‌ها، کلیدهای ذخیره و محدوده زوم
│   │   └── logging/
│   │       └── app_logger.dart          # موتور لاگ نظارتی با الزام پارامتر reason
│   ├── data/
│   │   ├── models/
│   │   │   ├── lesson_model.dart        # مدل درس (فقط خواندنی / Immutable)
│   │   │   └── bookmark_model.dart      # مدل نشان‌گذاری صفحات
│   │   ├── repositories/
│   │   │   └── lesson_repository.dart   # بارگذاری لیست درس‌ها از assets/data/lessons.json
│   │   └── services/
│   │       ├── user_progress_service.dart # ذخیره آخرین صفحه و درس مطالعه‌شده
│   │       └── bookmark_service.dart    # سرویس افزودن و حذف صفحات نشان‌شده
│   ├── logic/
│   │   └── controllers/
│   │       ├── pdf_reader_controller.dart # کنترلر اصلی PDF، تعویض کتاب، پرش به درس، زوم و جستجو
│   │       └── theme_controller.dart    # کنترلر تم مطالعه (روشن، تاریک، سپیا)
│   ├── presentation/
│   │   └── stub_screen.dart             # صفحه رابط کاربری (مخصوص توسعه توسط همکار UI)
│   └── main.dart                        # نقطه ورود برنامه و تزریق وابستگی‌ها با MultiProvider
├── assets/
│   ├── data/
│   │   └── lessons.json                 # فایل تعریف درس‌ها و شماره صفحات (تنظیم در زمان بیلد)
│   └── pdfs/
│       ├── book1.pdf                    # فایل PDF کتاب اول
│       └── book2.pdf                    # فایل PDF کتاب دوم
└── pubspec.yaml                         # تنظیمات پکیج‌های فلاتر و تعریف فایل‌های assets
```

---

## ۳. دستورات اجرا و بیلد (Android APK + Windows EXE)

```bash
# فعال‌سازی پشتیبانی از ویندوز دسکتاپ
flutter config --enable-windows-desktop

# ساخت پوشه‌های اجرایی پلتفرم در صورت کلون روی سیستم جدید (بدون تغییر در کدهای lib/)
flutter create --platforms=android,windows .

# دریافت پکیج‌ها و بررسی صحت سورس
flutter pub get
flutter analyze

# اجرا روی ویندوز یا گرفتن خروجی APK اندروید
flutter run -d windows
flutter build apk --release
```

---

## ۴. بروزرسانی آدرس گیت در صورت تغییر نام سازمان یا ریپازیتوری

```bash
git remote set-url origin https://github.com/<NEW_ORG_NAME>/<NEW_REPO_NAME>.git
git remote -v
git fetch origin --prune
```
