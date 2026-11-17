# توضیحات کامل همه بخش‌های پروژه بر اساس سورس کنونی (`docs/PROJECT_EXPLANATION.md`)

این سند، **توضیحات جامع و خط‌به‌خط تمام بخش‌های پروژه** (معماری کلی، فایل‌های دارت، مدل‌ها، ریپازیتوری، سرویس‌ها، کنترلرهای دیباگ‌شده، فایل‌های PDF چندصفحه‌ای استاندارد و نحوه اجرا و بیلد گرفتن بدون خطا) بر اساس آخرین وضعیت خالص سورس‌کد است.
*(برای مطالعه توضیحات اختصاصی رابط کاربری و نحوه ساخت صفحات توسط همکار UI، به فایل `docs/UI_EXPLANATION.md` در همین پوشه مراجعه کنید.)*

---

## ۱. هدف و منطق کلی برنامه (قوانین اصلی پروژه)

1. **برنامه کتاب‌خوان آفلاین دوکتابه (Android APK & Windows EXE):**
   - این پروژه یک اپلیکیشن فلاتر کاملاً آفلاین است که **۲ فایل PDF** (`book1.pdf` و `book2.pdf`) و **فهرست درس‌های هر کتاب** (`lessons.json`) را در دل خود دارد.
2. **تنظیم PDFها و درس‌ها فقط قبل از بیلد (عدم تغییر در تنظیمات برنامه):**
   - ما قبل از بیلد گرفتن، ۲ فایل PDF را در پوشهٔ `assets/pdfs/` قرار می‌دهیم و شماره صفحات شروع و پایان هر درس را در فایل `assets/data/lessons.json` مشخص می‌کنیم و سپس خروجی می‌گیریم.
   - **قانون مهم:** در داخل تنظیمات خود برنامه (سمت کاربر نهایی)، هیچ امکانی برای عوض کردن فایل PDF، اضافه/حذف کردن درس یا تغییر شماره صفحات وجود ندارد. همه چیز در زمان بیلد قفل و نهایی می‌شود.
3. **تفکیک کامل بک‌اند و رابط کاربری (معماری لایه‌ای):**
   - کدهای هسته، مدل‌ها، ذخیره‌سازی و کنترلرها در پوشه‌های `lib/core/`، `lib/data/` و `lib/logic/` قرار دارند و به طور کامل دیباگ و آماده شده‌اند.
   - پوشهٔ `lib/presentation/` (`stub_screen.dart`) از تمام UIهای قبلی پاک‌سازی شده و به صورت یک نقطه شروع تمیز در اختیار همکار UI قرار دارد.

---

## ۲. ساختار کلی پوشه‌ها و فایل‌های پروژه

```text
├── assets/
│   ├── data/
│   │   └── lessons.json                  # تعریف درس‌ها و صفحات شروع/پایان برای کتاب ۱ و کتاب ۲
│   └── pdfs/
│       ├── book1.pdf                     # فایل PDF استاندارد ۲۰ صفحه‌ای برای کتاب اول (درس ۱: ۱-۱۰، درس ۲: ۱۱-۲۰)
│       └── book2.pdf                     # فایل PDF استاندارد ۳۰ صفحه‌ای برای کتاب دوم (درس ۱: ۱-۱۵، درس ۲: ۱۶-۳۰)
├── docs/                                 # پوشه اختصاصی توضیحات پروژه، توضیحات UI و نظارت
│   ├── PROJECT_EXPLANATION.md            # توضیحات کامل همه بخش‌های پروژه و بک‌اند (همین فایل)
│   ├── UI_EXPLANATION.md                 # توضیحات کامل و اختصاصی بخش UI برای همکار رابط کاربری
│   ├── AGENT_AUDIT_LOG.md                # گزارش نظارت بر پروژه و تاریخچه تغییرات سورس
│   └── latest_changes.json               # خلاصه آخرین تغییرات برای رصد خودکار بات تلگرام
├── lib/
│   ├── core/
│   │   ├── constants/
│   │   │   └── app_constants.dart        # مقادیر ثابت، مسیر فایل‌ها و کلیدهای حافظه
│   │   └── logging/
│   │       └── app_logger.dart           # سیستم نظارت و ثبت لاگ رویدادهای برنامه
│   ├── data/
│   │   ├── models/
│   │   │   ├── lesson_model.dart         # مدل ساختار هر درس + متد containsPage (بدون نیاز به build_runner)
│   │   │   └── bookmark_model.dart       # مدل ساختار صفحات نشان‌شده (Bookmark)
│   │   ├── repositories/
│   │   │   └── lesson_repository.dart    # خواندن و اعتبارسنجی فایل lessons.json
│   │   └── services/
│   │       ├── user_progress_service.dart # ذخیره آخرین درس و آخرین صفحه مطالعه‌شده کاربر
│   │       └── bookmark_service.dart     # ذخیره و مدیریت صفحات نشان‌شده کاربر
│   ├── logic/
│   │   └── controllers/
│   │       ├── pdf_reader_controller.dart # کنترلر اصلی PDF، تعویض کتاب، درس‌ها، زوم و جستجو
│   │       └── theme_controller.dart     # کنترلر تم مطالعه و فیلتر رنگی محافظ چشم PDF
│   ├── presentation/
│   │   └── stub_screen.dart              # صفحه خام و تمیز آماده برای پیاده‌سازی UI توسط همکار
│   └── main.dart                         # نقطه شروع برنامه و اتصال سرویس‌ها با MultiProvider
└── pubspec.yaml                          # تعریف پکیج‌های خالص فلاتر و معرفی فایل‌های assets
```

---

## ۳. توضیحات کامل تک‌تک بخش‌ها و فایل‌های سورس

### بخش اول: فایل‌های داده و PDF (`assets/`)

#### ۱) فایل `assets/data/lessons.json`
این فایل لیست تمام درس‌های تعریف‌شده برای دو کتاب را نگه می‌دارد. ساختار هر درس در این فایل به شکل زیر است:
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
- `id`: شناسه یکتای درس.
- `title`: نام درس که در لیست درس‌ها نمایش داده می‌شود.
- `book_path`: مسیر فایل PDF آن درس (`assets/pdfs/book1.pdf` یا `assets/pdfs/book2.pdf`).
- `page_number`: شماره صفحه شروع درس در فایل PDF.
- `end_page`: شماره صفحه پایان درس در فایل PDF.
- `subject`: نام کتاب مربوط به این درس (`کتاب ۱` یا `کتاب ۲`).

#### ۲) فایل‌های `assets/pdfs/book1.pdf` و `assets/pdfs/book2.pdf`
- هر دو فایل دارای ساختار باینری معتبر `%PDF-1.4` و جدول `xref` استاندارد هستند (`book1.pdf` دارای ۲۰ صفحه و `book2.pdf` دارای ۳۰ صفحه) تا در زمان توسعه و تست UI، ویجت `SfPdfViewer.asset` بدون هیچ خطایی صفحات را رندر کند. قبل از بیلد نهایی می‌توانید فایل‌های PDF اصلی خودتان را جایگزین آن‌ها کنید.

---

### بخش دوم: لایه هسته (`lib/core/`)

#### ۱) فایل `lib/core/constants/app_constants.dart`
کلاس `AppConstants` تمام مقادیر ثابت برنامه را در یک نقطه نگه می‌دارد تا در هیچ جای کد مقادیر رشته‌ای به صورت دستی تکرار نشوند:
- **مسیر فایل‌ها:**
  - `lessonsJsonPath = 'assets/data/lessons.json'`
  - `defaultBook1Path = 'assets/pdfs/book1.pdf'`
  - `defaultBook2Path = 'assets/pdfs/book2.pdf'`
- **کلیدهای حافظه محلی (`SharedPreferences`):**
  - `prefLastLessonId = 'last_lesson_id'` (آخرین درس بازشده)
  - `prefLastBookPath = 'last_book_path'` (آخرین کتاب بازشده)
  - `prefLastPageNumber = 'last_page_number'` (آخرین شماره صفحه بازشده)
  - `prefBookmarksJson = 'user_bookmarks_json'` (لیست صفحات نشان‌شده کاربر)
  - `prefReadingThemeMode = 'reading_theme_mode'` (حالت رنگی مطالعه کاربر)
- **محدوده زوم PDF:**
  - زوم پیش‌فرض `1.0` (۱۰۰٪)، حداقل زوم `1.0`، حداکثر زوم `3.0` (۳۰۰٪) و گام تغییر زوم `0.25` (۲۵٪).

#### ۲) فایل `lib/core/logging/app_logger.dart`
موتور نظارت و ثبت رویدادهای داخلی برنامه (`AppLogger`):
- هر اتفاق مهم در برنامه در یکی از ۴ دسته زیر ثبت می‌شود (`LogEventType`):
  - `LOAD`: بارگذاری فایل JSON، باز شدن فایل PDF، یا خواندن اطلاعات اولیه.
  - `NAVIGATE`: تغییر صفحه، انتخاب درس، تعویض کتاب، تغییر زوم یا جستجو.
  - `PERSIST`: ذخیره شدن صفحه فعلی، نشان‌شده‌ها یا تم در حافظه دستگاه.
  - `ERROR`: ثبت هرگونه خطا به همراه جزئیات فنی.
- هر لاگ شامل `timestamp` (زمان دقیق)، `eventType` (نوع رویداد)، `action` (نام متد/اکشن)، `reason` (دلیل انجام شدن آن کار) و `metadata` (اطلاعات تکمیلی) است.

---

### بخش سوم: لایه داده‌ها، مدل‌ها و سرویس‌ها (`lib/data/`)

#### ۱) فایل `lib/data/models/lesson_model.dart`
کلاس غیرقابل تغییر (`@immutable`) به نام `LessonModel` که اطلاعات هر درس را از JSON به شیء دارت تبدیل می‌کند:
- در متد `LessonModel.fromJson` اعتبارسنجی کامل انجام می‌دهد (بدون نیاز به پکیج‌های اضافی مثل `json_serializable` یا `build_runner`).
- متد کمکی `containsPage(int page)` بررسی می‌کند آیا یک شماره صفحه در بازه آن درس قرار دارد یا خیر.
- پراپرتی کمکی `pageRangeLabel` بازه صفحات درس را به شکل آماده فارسی برمی‌گرداند (مثلاً `"ص 1 تا 10"`).

#### ۲) فایل `lib/data/models/bookmark_model.dart`
کلاس غیرقابل تغییر `BookmarkModel` برای نگهداری اطلاعات صفحاتی که کاربر در حین مطالعه نشان (Bookmark) می‌کند:
- شامل `id`، `bookPath` (کدام کتاب)، `pageNumber` (کدام صفحه)، `title` (عنوان نشان)، `lessonId` (شناسه درس مربوطه) و `createdAt` (تاریخ و ساعت ثبت).

#### ۳) فایل `lib/data/repositories/lesson_repository.dart`
کلاس `LessonRepository` مسئول خواندن فایل `assets/data/lessons.json` از باندل آفلاین برنامه (`rootBundle`) است:
- متد `loadLessons({required String reason})` فایل JSON را می‌خواند، تمام آیتم‌ها را به `LessonModel` تبدیل می‌کند و یک لیست غیرقابل تغییر (`List.unmodifiable`) برمی‌گرداند تا در طول اجرای برنامه هیچ کدی نتواند لیست درس‌ها را دستکاری کند.

#### ۴) فایل `lib/data/services/user_progress_service.dart`
کلاس `UserProgressService` مسئول حفظ پیشرفت مطالعه کاربر است:
- متد `saveProgress`: هر بار که کاربر درس یا صفحه را عوض می‌کند، شناسه درس، مسیر کتاب و شماره صفحه را در `SharedPreferences` ذخیره می‌کند.
- متد `loadProgress`: هنگام باز شدن مجدد برنامه، آخرین وضعیت کاربر را در قالب `UserProgressSnapshot` برمی‌گرداند تا برنامه دقیقاً از همان کتاب و صفحه‌ای که کاربر قبلاً بسته بود باز شود.

#### ۵) فایل `lib/data/services/bookmark_service.dart`
کلاس `BookmarkService` (مشتق‌شده از `ChangeNotifier`) مسئول مدیریت نشان‌شده‌های کاربر است:
- متد `initialize`: بارگذاری نشان‌های ذخیره‌شده کاربر از حافظه دستگاه هنگام شروع برنامه.
- متد `isPageBookmarked(bookPath, pageNumber)`: مشخص می‌کند آیا صفحه‌ای که الان باز است قبلاً نشان شده یا خیر.
- متد `toggleBookmarkForPage`: اگر صفحه فعلی نشان نشده باشد آن را به نشان‌شده‌ها اضافه می‌کند، و اگر قبلاً نشان شده باشد نشان آن را برمی‌دارد.
- متد `removeBookmark`: حذف یک نشان خاص بر اساس `id`.

---

### بخش چهارم: لایه منطق و کنترلرها (`lib/logic/controllers/`)

#### ۱) فایل `lib/logic/controllers/pdf_reader_controller.dart`
مغز متفکر و کنترلر اصلی برنامه (`PdfReaderController` مشتق‌شده از `ChangeNotifier`) که به طور کامل دیباگ و بهینه‌سازی شده است:
- **راه‌اندازی اولیه (`initialize`):**
  لیست درس‌ها را از `LessonRepository` می‌گیرد و سپس به سراغ `UserProgressService` می‌رود. اگر کاربر قبلاً صفحه‌ای را باز کرده بود، همان کتاب و صفحه را بازیابی می‌کند؛ وگرنه به صورت پیش‌فرض اولین درس از کتاب اول را باز می‌کند.
- **متدها و پراپرتی‌های کمکی برای UI (`currentBookLessons`, `lessonsForBook`, `availableBooks`, `getBookTitle`):**
  درس‌های کتاب فعال و عناوین کتاب‌ها را بدون نیاز به نوشتن منطق فیلتر در لایه UI آماده در اختیار ویجت‌ها قرار می‌دهد.
- **تعویض کتاب (`switchBook`):**
  وقتی کاربر بین `کتاب ۱` و `کتاب ۲` جابه‌جا می‌شود، فایل PDF فعال (`loadedBookPath`) را تغییر می‌دهد، شمارنده کل صفحات (`_totalPagesCount`) و جستجوی قبلی را ریست می‌کند و به اولین درس آن کتاب (یا صفحه مقصد) می‌رود.
- **انتخاب درس (`selectLesson`):**
  وقتی کاربر روی یکی از درس‌ها کلیک می‌کند، بررسی می‌کند که آیا آن درس در همین کتاب فعلی است یا کتاب دیگر؛ در صورت نیاز فایل PDF را عوض می‌کند و مستقیماً به صفحه شروع آن درس (`lesson.pageNumber`) پرش می‌کند.
- **پرش به صفحه و حرکت بین صفحات (`jumpToPage`, `nextPage`, `previousPage`, `onPdfPageChanged`):**
  دارای محافظ محدوده صفحات (`clamp`) است و هر زمان صفحه PDF عوض شود، متد `_updateActiveLessonForPage` بررسی می‌کند صفحه جدید در بازه کدام درس قرار دارد و `activeLesson` و حافظه پیشرفت کاربر را به صورت خودکار بروز می‌کند.
- **کنترل بزرگ‌نمایی (`zoomIn`, `zoomOut`, `resetZoom`, `setZoomLevel`):**
  تغییر بزرگ‌نمایی ویجت PDF بین ۱۰۰٪ تا ۳۰۰٪.
- **جستجو در متن PDF (`searchText`, `nextMatch`, `prevMatch`, `clearSearch`):**
  جستجوی کلمات در داخل فایل PDF فعلی و حرکت بین نتایج پیداشده به همراه آزادسازی کامل منابع (`dispose`).

#### ۲) فایل `lib/logic/controllers/theme_controller.dart`
کلاس `ThemeController` (مشتق‌شده از `ChangeNotifier`) برای مدیریت حالت ظاهری و محافظت از چشم هنگام مطالعه:
- دارای ۳ حالت در `enum ReadingThemeMode`:
  1. `light`: حالت روشن استاندارد.
  2. `dark`: حالت تاریک (شب).
  3. `sepia`: حالت گرم / کاغذ کاهی برای مطالعه طولانی‌مدت بدون خستگی چشم.
- علاوه بر `themeData` فلاتر، پراپرتی `pdfReadingColorFilter` (`ColorFilter`) را در اختیار UI قرار می‌دهد تا صفحات سفید PDF در حالت سپیا یا شب با فیلتر رنگی استاندارد نمایش داده شوند.

---

### بخش پنجم: نقطه شروع برنامه (`lib/main.dart`)، اجرای تست و بیلد گرفتن

در فایل `lib/main.dart`:
1. ابتدا `WidgetsFlutterBinding.ensureInitialized()` فراخوانی می‌شود.
2. نمونه‌های `LessonRepository`، `UserProgressService`، `BookmarkService`، `ThemeController` و `PdfReaderController` ساخته می‌شوند.
3. متد `initialize` هر کدام به ترتیب صدا زده می‌شود تا قبل از بالا آمدن صفحه اول، تم، نشان‌ها، لیست درس‌ها و آخرین صفحه مطالعه آماده باشند.
4. تمامی سرویس‌ها و کنترلرها با `MultiProvider` در ریشه برنامه قرار می‌گیرند و ویجت `OfflinePdfReaderApp` صفحه `StubScreen` را اجرا می‌کند.

#### دستورات راه‌اندازی اولیه و بیلد گرفتن خروجی نهایی:
1. **ساخت پوشه‌های پلتفرم (فقط یک بار بعد از کلون کردن پروژه):**
   ```bash
   flutter create .
   flutter pub get
   ```
2. **خروجی اندروید (APK):**
   ```bash
   flutter build apk --release
   ```
3. **خروجی ویندوز (EXE):**
   ```bash
   flutter config --enable-windows-desktop
   flutter build windows --release
   ```
