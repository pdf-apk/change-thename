# راهنمای کامل فنی و مستندات سورس کنونی برای همکار UI (`docs/UI_TEAMMATE_HANDOFF.md`)

> **توضیحات ویژه برای همکار / ایجنت بخش رابط کاربری (`lib/presentation/`):**
> این سند بر اساس **آخرین وضعیت خالص و نهایی سورس‌کد پروژه** بروزرسانی شده است تا بدون نیاز به بررسی فایل‌های بک‌اند، تمام مدل‌ها، کنترلرها، متدها و قوانین پروژه را در اختیار داشته باشید.

---

## ۱. منطق اصلی برنامه و قوانین طلایی معماری (Core Rules)

1. **معماری آفلاین مبتنی بر ۲ فایل PDF و لیست درس‌های ثابت در زمان بیلد (Build-Time Only):**
   - این برنامه دارای ۲ فایل PDF آفلاین (`assets/pdfs/book1.pdf` و `assets/pdfs/book2.pdf`) و یک فایل تعریف درس‌ها (`assets/data/lessons.json`) است که **قبل از بیلد گرفتن** توسط ما تنظیم می‌شوند.
   - **قانون اکید:** در داخل محیط برنامه و تنظیمات کاربر، **به هیچ عنوان** نباید امکانی برای عوض کردن فایل PDF، اضافه کردن درس، یا تغییر شماره صفحات درس‌ها وجود داشته باشد. کاربر نهایی فقط کتاب را انتخاب می‌کند، درس مورد نظر را از لیست می‌زند و مطالعه می‌کند.

2. **مرزبندی قفل‌شده پوشه‌ها (Strict Folder Isolation):**
   - **محدوده مجاز شما (UI Teammate):** فقط و فقط پوشهٔ `lib/presentation/`. شما می‌توانید هر تعداد صفحه، ویجت، دیالوگ یا کامپوننت گرافیکی جدید در `lib/presentation/` بسازید یا `stub_screen.dart` را بازطراحی کنید.
   - **محدوده ممنوعه (Locked Backend Scope):** پوشه‌های `lib/core/`، `lib/data/`، `lib/logic/`، `assets/` و فایل `pubspec.yaml` کاملاً قفل هستند و نباید ویرایش شوند.

3. **الزام ارسال `reason` در تمام فراخوانی‌ها (Mandatory Audit Reason):**
   - سیستم نظارت پروژه (`AppLogger`) تمام اکشن‌های برنامه را ثبت می‌کند. به همین دلیل، تمام متدهای کنترلرها و سرویس‌ها یک پارامتر الزامی `reason: "..."` دارند. هنگام صدا زدن هر متد از داخل UI، دلیل واضح آن اکشن را بنویسید (مثلاً `reason: 'User tapped lesson item in drawer'`).

---

## ۲. ساختار داده و مدل‌های آماده مصرف در UI (`lib/data/models/`)

### الف) مدل درس (`LessonModel` در `lib/data/models/lesson_model.dart`)
هر آیتم درس که از `assets/data/lessons.json` بارگذاری می‌شود، دارای فیلدهای زیر است (فقط خواندنی / Immutable):
- `id` (`String`): شناسه یکتای درس (مثلاً `"book1_lesson_01"`)
- `title` (`String`): عنوان درس (مثلاً `"درس ۱"`, `"درس ۲"`, ...)
- `bookPath` (`String`): مسیر فایل PDF مربوط به این درس (`"assets/pdfs/book1.pdf"` یا `"assets/pdfs/book2.pdf"`)
- `pageNumber` (`int`): شماره صفحه شروع درس در PDF (شروع از `1`)
- `endPage` (`int?`): شماره صفحه پایان درس در PDF (اختیاری)
- `subject` (`String`): عنوان کتاب مربوطه (مثلاً `"کتاب ۱"` یا `"کتاب ۲"`)
- `pageRangeLabel` (`String` getter): متن آماده نمایش بازه صفحات به فارسی (مثلاً `"ص 1 تا 10"` یا `"ص 1"`)

### ب) مدل نشان‌شده‌ها (`BookmarkModel` در `lib/data/models/bookmark_model.dart`)
برای ذخیره صفحاتی که کاربر هنگام مطالعه نشان (Bookmark) می‌کند:
- `id` (`String`): شناسه یکتای نشان
- `bookPath` (`String`): مسیر کتاب (`book1.pdf` یا `book2.pdf`)
- `pageNumber` (`int`): شماره صفحه نشان‌شده
- `title` (`String`): عنوان نشان (مثلاً `"کتاب ۱ — درس ۱ (صفحه 5)"`)
- `lessonId` (`String?`): شناسه درس مربوطه
- `createdAt` (`DateTime`): زمان ثبت نشان

---

## ۳. کنترلرها و سرویس‌های تزریق‌شده در `main.dart` (از طریق `MultiProvider`)

در فایل `lib/main.dart`، تمام سرویس‌ها مقداردهی اولیه (Initialize) شده‌اند و در کل درخت ویجت‌ها با `context.watch<T>()` یا `context.read<T>()` در دسترس هستند:

### ۱) کنترلر اصلی PDF و درس‌ها: `PdfReaderController`
(`lib/logic/controllers/pdf_reader_controller.dart`)

**فیلدها و Getterهای وضعیت (State):**
- `lessons` (`List<LessonModel>`): کل لیست درس‌های بارگذاری‌شده از `assets/data/lessons.json`.
  - *نکته برای فیلتر کردن درس‌های کتاب فعلی:*
    ```dart
    final currentBookLessons = pdfController.lessons
        .where((l) => l.bookPath == pdfController.loadedBookPath)
        .toList();
    ```
- `activeLesson` (`LessonModel?`): درس فعلی که کاربر در حال مطالعه آن است (با اسکرول کردن صفحات PDF نیز به‌صورت هوشمند و خودکار بر اساس بازه صفحات آپدیت می‌شود).
- `loadedBookPath` (`String`): مسیر فایل PDF کتابی که هم‌اکنون باز است (`AppConstants.defaultBook1Path` یا `AppConstants.defaultBook2Path`).
- `currentPageNumber` (`int`): شماره صفحه فعلی در PDF.
- `totalPagesCount` (`int`): تعداد کل صفحات فایل PDF فعلی (پس از لود شدن سند مقدار می‌گیرد).
- `isLoading` (`bool`): وضعیت بارگذاری اولیه.
- `errorMessage` (`String?`): متن خطا در صورت بروز مشکل در باز کردن فایل PDF.
- `zoomLevel` (`double`): میزان بزرگ‌نمایی فعلی (بین `1.0` تا `3.0`).
- `searchQuery` (`String`): عبارت جستجوشده فعلی در متن PDF.
- `isSearching` (`bool`): آیا جستجو در حال انجام است.
- `hasSearchMatches` (`bool`): آیا نتیجه‌ای برای جستجو پیدا شده است.
- `currentSearchMatchIndex` (`int`): شماره نتیجه فعلی جستجو.
- `totalSearchMatchesCount` (`int`): کل تعداد نتایج پیداشده در PDF.
- `pdfViewerController` (`PdfViewerController`): کنترلر مستقیم ویجت `SfPdfViewer.asset`.

**متدهای عملیاتی (همگی نیازمند `reason`):**
- **تعویض کتاب (بین کتاب ۱ و کتاب ۲):**
  ```dart
  await pdfController.switchBook(
    AppConstants.defaultBook1Path, // یا AppConstants.defaultBook2Path
    targetPage: null, // اگر null باشد به اولین درس آن کتاب می‌رود
    reason: 'User switched active book from top bar',
  );
  ```
- **انتخاب یک درس از منوی درس‌ها:**
  ```dart
  await pdfController.selectLesson(
    lesson,
    reason: 'User selected ${lesson.title} from lessons menu',
  );
  ```
- **پرش به صفحه دلخواه (صفحه بعد / قبل / شماره صفحه):**
  ```dart
  await pdfController.jumpToPage(
    targetPageNumber,
    reason: 'User navigated to page $targetPageNumber',
  );
  ```
- **بزرگ‌نمایی و کوچک‌نمایی (Zoom):**
  ```dart
  pdfController.zoomIn(reason: 'User tapped zoom in');
  pdfController.zoomOut(reason: 'User tapped zoom out');
  pdfController.resetZoom(reason: 'User reset zoom to 100%');
  pdfController.setZoomLevel(1.5, reason: 'User set custom zoom');
  ```
- **جستجو در متن PDF (In-PDF Text Search):**
  ```dart
  pdfController.searchText('عبارت مورد نظر', reason: 'User searched text in PDF');
  pdfController.nextMatch(reason: 'User jumped to next search match');
  pdfController.prevMatch(reason: 'User jumped to previous search match');
  pdfController.clearSearch(reason: 'User closed search bar');
  ```

---

### ۲) سرویس نشان‌گذاری صفحات: `BookmarkService`
(`lib/data/services/bookmark_service.dart`)

گزینه‌ای که کاربر می‌تواند صفحات مهم مطالعه را نشان‌گذاری کند (در `SharedPreferences` ذخیره می‌شود):
- `bookmarks` (`List<BookmarkModel>`): لیست تمام صفحات نشان‌شده.
- `bookmarksForBook(String bookPath)`: لیست نشان‌شده‌های یک کتاب خاص.
- `isPageBookmarked(String bookPath, int pageNumber)` (`bool`): بررسی اینکه آیا صفحه فعلی نشان شده است یا خیر.
- `toggleBookmarkForPage(...)`: افزودن یا حذف نشان برای صفحه فعلی:
  ```dart
  await bookmarkService.toggleBookmarkForPage(
    bookPath: pdfController.loadedBookPath,
    pageNumber: pdfController.currentPageNumber,
    defaultTitle: '${activeLesson?.subject ?? "کتاب"} — صفحه ${pdfController.currentPageNumber}',
    lessonId: activeLesson?.id,
    reason: 'User toggled bookmark on current page',
  );
  ```
- `removeBookmark(String bookmarkId, {required String reason})`: حذف یک نشان از لیست.

---

### ۳) کنترلر تم مطالعه و محافظ چشم: `ThemeController`
(`lib/logic/controllers/theme_controller.dart`)

پشتیبانی از ۳ حالت مطالعه **روشن (`light`)**، **تاریک (`dark`)** و **سپیا / محافظ چشم (`sepia`)** که در حافظه دستگاه ذخیره می‌شود:
- `themeMode` (`ReadingThemeMode`): حالت فعلی (`ReadingThemeMode.light`, `dark`, `sepia`).
- `themeLabel` (`String`): برچسب فارسی حالت فعلی.
- `scaffoldBackgroundColor`, `surfaceColor`, `primaryTextColor`: رنگ‌های استاندارد هماهنگ با تم فعلی.
- `setThemeMode(ReadingThemeMode mode, {required String reason})`: تغییر مستقیم حالت مطالعه.
- `cycleThemeMode({required String reason})`: چرخش بین سه حالت مطالعه.

---

## ۴. نحوه اتصال ویجت `SfPdfViewer.asset` در صفحه UI

در هر صفحه‌ای که برای نمایش PDF می‌سازید، کافی است ویجت `SfPdfViewer.asset` را به شکل زیر به `PdfReaderController` وصل کنید:

```dart
KeyedSubtree(
  key: ValueKey<String>(pdfController.loadedBookPath),
  child: SfPdfViewer.asset(
    pdfController.loadedBookPath,
    controller: pdfController.pdfViewerController,
    onDocumentLoaded: pdfController.onPdfDocumentLoaded,
    onDocumentLoadFailed: pdfController.onPdfDocumentLoadFailed,
    onPageChanged: pdfController.onPdfPageChanged,
  ),
)
```

---

## ۵. جریان پیشنهادی تجربه کاربری (UX Flow) برای طراحی UI

1. **انتخاب کتاب (کتاب ۱ / کتاب ۲):**
   کاربر بتواند به‌راحتی بین ۲ کتاب تعریف‌شده جابه‌جا شود (نام کتاب‌ها از فیلد `subject` در `lessons.json` یا `AppConstants.defaultBook1Path` / `defaultBook2Path` خوانده می‌شود).
2. **منوی داینامیک درس‌های هر کتاب (`درس ۱` تا `درس N`):**
   بر اساس کتاب انتخاب‌شده، لیست درس‌های همان کتاب نمایش داده شود. با کلیک روی هر درس، متد `selectLesson` فراخوانی شود تا PDF روی صفحه شروع آن درس باز شود.
3. **امکانات مطالعه کاربر:**
   شامل دکمه‌های صفحه بعد/قبل، بزرگ‌نمایی، جستجو در متن PDF، نشان‌کردن صفحات مهم (Bookmarks)، و تغییر تم مطالعه (روشن / تاریک / سپیا).
