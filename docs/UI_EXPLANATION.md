# توضیحات کامل و اختصاصی بخش UI — رابط کاربری (`docs/UI_EXPLANATION.md`)

این فایل **منحصراً مربوط به توضیحات بخش UI (رابط کاربری)** پروژه است تا رفیق/همکار شما که روی ظاهر و صفحات برنامه کار می‌کند، هم **کدهای UI فعلی** را کامل بشناسد و هم **نحوه طراحی و اتصال بخش‌های گرافیکی جدید** را دقیق بداند.

---

## ۱. قوانین طلایی بخش UI که باید رعایت شوند

1. **محدوده فایل‌های UI (`lib/presentation/`):**
   - تمام فایل‌های مربوط به رابط کاربری، صفحات، ویجت‌ها و کامپوننت‌های ظاهری فقط در پوشهٔ **`lib/presentation/`** قرار دارند (در حال حاضر فایل `lib/presentation/stub_screen.dart`).
   - کدهای داخل `lib/core/`، `lib/data/` و `lib/logic/` نباید توسط بخش UI تغییر داده شوند؛ بخش UI فقط مصرف‌کنندهٔ کنترلرها و مدل‌ها از طریق `Provider` است.
2. **ممنوعیت تنظیمات تغییر PDF یا ویرایش درس‌ها در UI:**
   - همان‌طور که در منطق پروژه مشخص شده، ۲ فایل PDF و لیست درس‌ها قبل از بیلد بسته می‌شوند.
   - بنابراین در طراحی UI **نباید هیچ دکمه، فرم، مودال یا صفحه تنظیماتی برای تغییر فایل PDF، افزودن درس جدید یا تغییر شماره صفحات درس‌ها وجود داشته باشد**.
3. **ارسال پارامتر `reason` هنگام صدا زدن متدها:**
   - هر متدی که از کنترلرها در کد UI صدا زده می‌شود (مثل انتخاب درس، تغییر کتاب، زوم، جستجو یا نشان‌گذاری)، یک آرگومان الزامی `reason: '...'` می‌گیرد تا در لاگ نظارتی سیستم مشخص باشد کاربر روی کدام دکمه کلیک کرده است.

---

## ۲. کالبدشکافی کامل UI فعلی در سورس (`lib/presentation/stub_screen.dart`)

در حال حاضر، فایل `lib/presentation/stub_screen.dart` یک رابط کاربری تمیز و کامل پیاده‌سازی کرده است که از بخش‌های زیر تشکیل شده است:

### بخش ۱: نوار بالایی برنامه (`AppBar`)
در بالای صفحه (`Scaffold.appBar`)، ابزارهای اصلی کنترل مطالعه قرار دارند:
- **دکمه دوحالته انتخاب کتاب (`SegmentedButton<String>`):**
  - دو گزینه دارد: **«کتاب ۱»** (`AppConstants.defaultBook1Path`) و **«کتاب ۲»** (`AppConstants.defaultBook2Path`).
  - با کلیک کاربر روی هر کتاب، متد `pdfController.switchBook(targetBook, reason: ...)` فراخوانی می‌شود و بلافاصله فایل PDF و لیست درس‌های آن کتاب بارگذاری می‌گردد.
- **عنوان درس و بازه صفحات فعال:**
  - در کنار دکمه انتخاب کتاب، نام کتاب و درس فعلی به همراه بازه صفحات آن نمایش داده می‌شود:
    `${activeLesson.subject}: ${activeLesson.title} (${activeLesson.pageRangeLabel})`
- **اکشن‌های سمت چپ نوار بالا (`actions`):**
  1. **آیکون جستجو (`Icons.search`):** دیالوگ جستجو در متن PDF (`_openSearchDialog`) را باز می‌کند.
  2. **دکمه کوچک‌نمایی (`Icons.zoom_out`):** متد `pdfController.zoomOut` را صدا می‌زند.
  3. **نمایشگر درصد زوم (`TextButton`):** درصد بزرگ‌نمایی فعلی (مثلاً `100%` یا `125%`) را نشان می‌دهد و با کلیک روی آن، متد `pdfController.resetZoom` زوم را به ۱۰۰٪ برمی‌گرداند.
  4. **دکمه بزرگ‌نمایی (`Icons.zoom_in`):** متد `pdfController.zoomIn` را صدا می‌زند.
  5. **دکمه نشان‌گذاری صفحه فعلی (`Icons.bookmark` / `Icons.bookmark_border`):**
     بررسی می‌کند آیا صفحه فعلی نشان شده است یا خیر (`isCurrentPageBookmarked`). اگر نشان شده باشد به رنگ طلایی/کهربایی درمی‌آید و با کلیک روی آن، متد `bookmarkService.toggleBookmarkForPage` صفحه فعلی را نشان یا از حالت نشان خارج می‌کند.
  6. **منوی تغییر حالت مطالعه (`PopupMenuButton<ReadingThemeMode>`):**
     به کاربر اجازه می‌دهد بین ۳ حالت **روشن (`Light`)**، **تاریک (`Dark`)** و **سپیا / محافظ چشم (`Sepia`)** انتخاب کند و متد `themeController.setThemeMode` را صدا می‌زند.

---

### بخش ۲: منوی کشویی کناری (`_ReaderNavigationDrawer`)
وقتی کاربر منوی کشویی (`Drawer`) را باز می‌کند، یک `DefaultTabController` با ۲ تب نمایش داده می‌شود:
1. **تب اول — «درس‌ها» (`Icons.list_alt`):**
   - درس‌های مربوط به کتاب فعلی را به صورت داینامیک فیلتر و نمایش می‌دهد:
     ```dart
     final List<LessonModel> currentBookLessons = pdfController.lessons
         .where((LessonModel l) => l.bookPath == pdfController.loadedBookPath)
         .toList();
     ```
   - هر درس در یک `ListTile` نمایش داده می‌شود که شامل عنوان درس (`lesson.title`)، بازه صفحات (`lesson.pageRangeLabel`) و وضعیت انتخاب‌شده (`selected: isSelected`) است.
   - با کلیک روی هر درس، `pdfController.selectLesson(lesson, reason: ...)` اجرا شده، منوی کشویی بسته می‌شود و PDF مستقیماً به صفحه شروع آن درس می‌رود.
2. **تب دوم — «نشان‌شده‌ها» (`Icons.bookmarks_outlined`):**
   - لیست تمام صفحاتی که کاربر با دکمه Bookmark ذخیره کرده است (`bookmarkService.bookmarks`) را نشان می‌دهد.
   - با کلیک روی هر آیتم، برنامه به کتاب و صفحه مربوطه پرش می‌کند (`switchBook`)، و با زدن آیکون سطل زباله (`Icons.delete_outline`)، آن نشان با `bookmarkService.removeBookmark` حذف می‌شود.

---

### بخش ۳: نوار وضعیت و جابه‌جایی سریع صفحه (Status & Page Bar)
در بالای صفحهٔ PDF، یک نوار افقی قرار دارد که:
- در سمت راست: شماره صفحه فعلی از کل صفحات فایل PDF (`صفحه فعلی: X از Y`) و نام تم مطالعه فعلی را نشان می‌دهد.
- در سمت چپ: دو دکمه **«صفحه قبل»** و **«صفحه بعد»** قرار دارد که با فراخوانی `pdfController.jumpToPage` یک صفحه به عقب یا جلو می‌روند.

---

### بخش ۴: نوار نتایج جستجو در متن (Active Search Bar)
این نوار فقط زمانی ظاهر می‌شود که کاربر عبارتی را جستجو کرده باشد (`pdfController.searchQuery.isNotEmpty`):
- عبارت جستجوشده و شماره نتیجه فعلی از کل نتایج پیداشده (`نتیجه ۱ از ۴`) را نمایش می‌دهد.
- دارای دکمه‌های فلش بالا (`prevMatch`) و پایین (`nextMatch`) برای پرش بین کلمات هایلایت‌شده در PDF و دکمه ضربدر (`clearSearch`) برای بستن جستجو است.

---

### بخش ۵: بوم اصلی نمایش PDF و فیلتر محافظ چشم (`SfPdfViewer.asset`)
در مرکز صفحه، ویجت اصلی نمایش PDF قرار دارد:
```dart
Expanded(
  flex: _isLogPanelExpanded ? 3 : 8,
  child: ColorFiltered(
    colorFilter: _buildReadingColorFilter(themeController.themeMode),
    child: KeyedSubtree(
      key: ValueKey<String>(pdfController.loadedBookPath),
      child: SfPdfViewer.asset(
        pdfController.loadedBookPath,
        controller: pdfController.pdfViewerController,
        onDocumentLoaded: pdfController.onPdfDocumentLoaded,
        onDocumentLoadFailed: pdfController.onPdfDocumentLoadFailed,
        onPageChanged: pdfController.onPdfPageChanged,
      ),
    ),
  ),
)
```
- **چرا از `KeyedSubtree` با `ValueKey(pdfController.loadedBookPath)` استفاده شده است؟**
  تا هر بار که کاربر بین `book1.pdf` و `book2.pdf` سوییچ می‌کند، ویجت PDF به صورت کاملاً تمیز فایل جدید را بارگذاری کند.
- **متد `_buildReadingColorFilter` چگونه کار می‌کند؟**
  - در حالت `light`: بدون فیلتر رنگی (شفاف).
  - در حالت `sepia`: اعمال لایه گرم کهربایی ملایم (`Color(0x28D4A359)`) با `BlendMode.multiply` روی صفحات PDF.
  - در حالت `dark`: اعمال ماتریس معکوس رنگی (`ColorFilter.matrix`) برای تبدیل صفحه سفید PDF به پس‌زمینه تیره و متون روشن در شب.

---

## ۳. راهنمای سریع متدها و پراپرتی‌ها برای طراحی صفحات جدید در UI

اگر همکار شما بخواهد صفحات جدیدی در `lib/presentation/` بسازد (مثلاً صفحه اسپلش، صفحه انتخاب کتاب کارت‌محور، یا نوار ابزار سفارشی)، کافی است در متد `build` ویجت خود بنویسد:

```dart
final pdfController = context.watch<PdfReaderController>();
final bookmarkService = context.watch<BookmarkService>();
final themeController = context.watch<ThemeController>();
```

### جدول خلاصه دستورات مورد نیاز در کدهای UI:

| کار مورد نظر در UI | کد فراخوانی در ویجت |
| :--- | :--- |
| گرفتن لیست کل درس‌ها | `pdfController.lessons` |
| گرفتن درس‌های کتاب فعلی | `pdfController.lessons.where((l) => l.bookPath == pdfController.loadedBookPath).toList()` |
| گرفتن درس فعال فعلی | `pdfController.activeLesson` |
| سوییچ به کتاب اول | `pdfController.switchBook(AppConstants.defaultBook1Path, reason: 'User selected Book 1')` |
| سوییچ به کتاب دوم | `pdfController.switchBook(AppConstants.defaultBook2Path, reason: 'User selected Book 2')` |
| باز کردن یک درس خاص | `pdfController.selectLesson(lesson, reason: 'User tapped lesson')` |
| رفتن به صفحه خاص | `pdfController.jumpToPage(15, reason: 'User jumped to page 15')` |
| بزرگ‌نمایی / کوچک‌نمایی | `pdfController.zoomIn(reason: 'Zoom in')` / `pdfController.zoomOut(reason: 'Zoom out')` |
| جستجوی متن در PDF | `pdfController.searchText('متن', reason: 'Search in PDF')` |
| نشان‌گذاری صفحه فعلی | `bookmarkService.toggleBookmarkForPage(bookPath: ..., pageNumber: ..., defaultTitle: ..., reason: 'Toggle bookmark')` |
| تغییر تم مطالعه | `themeController.setThemeMode(ReadingThemeMode.sepia, reason: 'Set sepia theme')` |
