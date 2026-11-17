# توضیحات کامل و اختصاصی بخش UI — راهنمای پیاده‌سازی رابط کاربری (`docs/UI_EXPLANATION.md`)

این فایل **منحصراً مربوط به توضیحات بخش UI (رابط کاربری)** پروژه است تا رفیق/همکار شما که مسئول طراحی و کدنویسی ظاهر برنامه در پوشهٔ `lib/presentation/` است، تمام قوانین، متدها، کنترلرها، نحوه اتصال ویجت‌های گرافیکی و **نحوه اجرای بدون ارور پروژه فلاتر** را دقیق و یک‌جا در اختیار داشته باشد.

---

## ۰. نکات مهم برای جلوگیری از ارور هنگام توسعه و تست UI

1. **این پروژه یک اپلیکیشن خالص Flutter (Dart) است (نیاز به `package.json` یا `server.js` یا `Bun` ندارد):**
   - کدهای UI باید فقط با **Flutter/Dart** و در داخل پوشهٔ **`lib/presentation/`** (شروع از فایل `lib/presentation/stub_screen.dart`) نوشته شوند.
   - اضافه کردن `package.json` یا `server.js` با دستورات `bun` باعث ارور `bun: command not found` در محیط‌های Node/استودیو می‌شود و ارتباطی با کامپایل فلاتر ندارد.
2. **مدل‌های JSON کامل هستند و نیازی به `json_serializable` یا `build_runner` ندارند:**
   - کلاس‌های `LessonModel` و `BookmarkModel` در `lib/data/models/` از قبل متدهای `fromJson` و `toJson` کامل و بدون باگ دارند.
   - بنابراین نباید پکیج‌های `json_annotation`، `json_serializable` یا `build_runner` به `pubspec.yaml` اضافه شوند تا تداخل نسخه (Dependency Conflict) در فلاتر رخ ندهد.
3. **فایل‌های PDF واقعی و چندصفحه‌ای آماده برای تست (`assets/pdfs/`):**
   - فایل `assets/pdfs/book1.pdf` یک فایل PDF استاندارد **۲۰ صفحه‌ای** است (درس ۱: ص ۱ تا ۱۰ | درس ۲: ص ۱۱ تا ۲۰).
   - فایل `assets/pdfs/book2.pdf` یک فایل PDF استاندارد **۳۰ صفحه‌ای** است (درس ۱: ص ۱ تا ۱۵ | درس ۲: ص ۱۶ تا ۳۰).
   - بنابراین ویجت `SfPdfViewer.asset` بدون هیچ اروری هر دو کتاب را باز می‌کند، ورق می‌زند، زوم می‌کند و متن داخل آن‌ها را جستجو می‌نماید.
4. **دستورات اجرای بدون ارور پروژه فلاتر روی سیستم:**
   چون پوشه‌های پلتفرم (`android/` و `windows/`) روی گیت قرار ندارند، بار اول بعد از `git clone` این ۳ دستور را به ترتیب بزنید:
   ```bash
   flutter create .
   flutter pub get
   flutter run -d windows   # یا flutter run -d apk / android
   ```

---

## ۱. وضعیت فعلی پوشهٔ UI (`lib/presentation/stub_screen.dart`)

- **نقطه شروع تمیز (`StubScreen`):**
  فایل `lib/presentation/stub_screen.dart` یک `StatelessWidget` خالص به نام `StubScreen` دارد که در `lib/main.dart` به عنوان `home: const StubScreen()` معرفی شده است:
  ```dart
  import 'package:flutter/material.dart';

  class StubScreen extends StatelessWidget {
    const StubScreen({super.key});

    @override
    Widget build(BuildContext context) {
      return const Scaffold(
        body: SizedBox.shrink(),
      );
    }
  }
  ```
- همکار UI می‌تواند مستقیماً داخل `StubScreen` کدنویسی کند یا صفحات و ویجت‌های جدید خود را در پوشهٔ `lib/presentation/` بسازد و از `StubScreen` به آن‌ها هدایت کند.

---

## ۲. قوانین طلایی که همکار UI باید رعایت کند

1. **مرزبندی پوشه‌ها:**
   - تمامی کدهای گرافیکی، صفحات (`Screens`) و ویجت‌ها (`Widgets`) فقط در پوشهٔ **`lib/presentation/`** نوشته شوند.
   - فایل‌های داخل `lib/core/`، `lib/data/`، `lib/logic/` و `pubspec.yaml` دیباگ‌شده، کامل و قفل‌شده هستند و نیازی به ویرایش آن‌ها نیست. بخش UI فقط از طریق `Provider` به کنترلرها وصل می‌شود.
2. **ممنوعیت تغییر PDF و درس‌ها در داخل تنظیمات برنامه:**
   - طبق معماری پروژه، ۲ فایل PDF (`assets/pdfs/book1.pdf` و `assets/pdfs/book2.pdf`) و لیست درس‌ها (`assets/data/lessons.json`) قبل از بیلد بسته می‌شوند.
   - بنابراین در طراحی UI **نباید هیچ صفحه تنظیمات، فرم یا دکمه‌ای برای آپلود/تغییر فایل PDF یا افزودن/ویرایش درس‌ها و صفحاتشان وجود داشته باشد**.
3. **پارامتر الزامی `reason` در متدهای کنترلر:**
   - تمام متدهای تغییر وضعیت در کنترلرها یک آرگومان با نام `reason: '...'` دریافت می‌کنند تا سیستم لاگینگ (`AppLogger`) دلیل هر رویداد را ثبت کند (مثلاً `reason: 'User tapped lesson item'`).

---

## ۳. نحوه دسترسی به کنترلرها در ویجت‌های UI

در فایل `lib/main.dart`، سه سرویس اصلی با `MultiProvider` در ریشه برنامه تزریق شده‌اند. در هر جای `lib/presentation/` می‌توانید به شکل زیر به آن‌ها دسترسی داشته باشید:

```dart
final pdfController = context.watch<PdfReaderController>();
final bookmarkService = context.watch<BookmarkService>();
final themeController = context.watch<ThemeController>();
```
*(نکته: برای صدا زدن متدها داخل `onPressed` دکمه‌ها می‌توانید از `context.read<PdfReaderController>()` استفاده کنید تا ویجت بی‌مورد rebuild نشود).*

---

## ۴. راهنمای کامل پراپرتی‌ها و متدهای آماده برای استفاده در UI

### الف) کنترلر اصلی کتاب‌خوان (`PdfReaderController`)

#### ۱. پراپرتی‌های وضعیت (Getters):
- `pdfController.isInitialized` (`bool`): آیا بارگذاری اولیه درس‌ها و آخرین صفحه مطالعه تمام شده است؟
- `pdfController.isLoading` (`bool`): آیا کنترلر در حال بارگذاری است؟
- `pdfController.errorMessage` (`String?`): در صورت بروز خطا در بارگذاری PDF یا JSON، متن خطا را برمی‌گرداند (در حالت عادی `null` است).
- `pdfController.loadedBookPath` (`String`): مسیر فایل PDF کتابی که همین الان باز است (`AppConstants.defaultBook1Path` یا `AppConstants.defaultBook2Path`).
- `pdfController.availableBooks` (`List<String>`): لیست مسیر هر دو کتاب (`['assets/pdfs/book1.pdf', 'assets/pdfs/book2.pdf']`).
- `pdfController.getBookTitle(bookPath)` (`String`): عنوان فارسی کتاب را برمی‌گرداند (`"کتاب ۱"` یا `"کتاب ۲"`).
- `pdfController.lessons` (`List<LessonModel>`): کل درس‌های هر دو کتاب.
- `pdfController.currentBookLessons` (`List<LessonModel>`): **فقط درس‌های مربوط به کتابی که الان باز است** (آماده برای نمایش در لیست درس‌ها یا Drawer).
- `pdfController.lessonsForBook(bookPath)` (`List<LessonModel>`): لیست درس‌های یک کتاب مشخص.
- `pdfController.activeLesson` (`LessonModel?`): درسی که کاربر هم‌اکنون در حال مطالعه آن است (با ورق زدن صفحات PDF به صورت خودکار آپدیت می‌شود).
- `pdfController.currentPage` (`int`): شماره صفحه فعلی PDF.
- `pdfController.totalPagesCount` (`int`): تعداد کل صفحات فایل PDF فعلی.
- `pdfController.hasPreviousPage` / `pdfController.hasNextPage` (`bool`): آیا امکان رفتن به صفحه قبل / صفحه بعد وجود دارد؟ (مفید برای فعال/غیرفعال کردن دکمه‌های صفحه قبل و بعد).
- `pdfController.zoomLevel` (`double`): مقدار زوم فعلی (بین `1.0` تا `3.0`).
- `pdfController.searchQuery` (`String`): متن جستجوشده فعلی در PDF.
- `pdfController.isSearchActive` (`bool`): آیا جستجو فعال است؟
- `pdfController.currentMatchIndex` / `pdfController.totalSearchMatches` (`int`): شماره نتیجه فعلی و کل نتایج پیداشده در جستجو.

#### ۲. متدهای عملیاتی (Actions):
- **تعویض بین کتاب ۱ و کتاب ۲:**
  ```dart
  await pdfController.switchBook(
    AppConstants.defaultBook1Path, // یا AppConstants.defaultBook2Path
    reason: 'User switched book from UI',
  );
  ```
- **انتخاب یک درس از لیست درس‌ها:**
  ```dart
  await pdfController.selectLesson(
    lesson,
    reason: 'User selected lesson ${lesson.id}',
  );
  ```
- **رفتن به صفحه بعد / صفحه قبل / صفحه دلخواه:**
  ```dart
  await pdfController.nextPage(reason: 'User tapped next page button');
  await pdfController.previousPage(reason: 'User tapped previous page button');
  await pdfController.jumpToPage(12, reason: 'User entered page 12');
  ```
- **بزرگ‌نمایی و کوچک‌نمایی (Zoom):**
  ```dart
  pdfController.zoomIn(reason: 'User tapped zoom in');
  pdfController.zoomOut(reason: 'User tapped zoom out');
  pdfController.resetZoom(reason: 'User reset zoom to 100%');
  ```
- **جستجوی متن در داخل PDF:**
  ```dart
  pdfController.searchText('عبارت مورد نظر', reason: 'User searched text');
  pdfController.nextMatch(reason: 'Next search match');
  pdfController.prevMatch(reason: 'Previous search match');
  pdfController.clearSearch(reason: 'Clear search');
  ```

---

### ب) سرویس نشان‌گذاری صفحات (`BookmarkService`)

- `bookmarkService.bookmarks` (`List<BookmarkModel>`): لیست تمام صفحات نشان‌شده.
- `bookmarkService.bookmarksForBook(bookPath)` (`List<BookmarkModel>`): لیست نشان‌شده‌های یک کتاب خاص.
- `bookmarkService.isPageBookmarked(bookPath, pageNumber)` (`bool`): بررسی می‌کند آیا صفحه فعلی نشان شده است یا خیر (برای تغییر آیکون توپر/توخالی Bookmark).
- **افزودن یا حذف نشان صفحه فعلی (Toggle):**
  ```dart
  await bookmarkService.toggleBookmarkForPage(
    bookPath: pdfController.loadedBookPath,
    pageNumber: pdfController.currentPage,
    lessonId: pdfController.activeLesson?.id,
    defaultTitle: '${pdfController.getBookTitle(pdfController.loadedBookPath)} - صفحه ${pdfController.currentPage}',
    reason: 'User toggled bookmark button',
  );
  ```
- **حذف یک نشان خاص:**
  ```dart
  await bookmarkService.removeBookmark(bookmark.id, reason: 'User deleted bookmark');
  ```

---

### ج) کنترلر تم و فیلتر محافظ چشم (`ThemeController`)

- `themeController.themeMode` (`ReadingThemeMode`): حالت فعلی (`ReadingThemeMode.light`، `ReadingThemeMode.dark`، `ReadingThemeMode.sepia`).
- `themeController.themeLabelPersian` (`String`): نام فارسی حالت فعلی (`"روشن"`، `"تاریک (شب)"`، `"سپیا (محافظ چشم)"`).
- `themeController.pdfReadingColorFilter` (`ColorFilter`): **فیلتر رنگی آماده برای اعمال روی ویجت PDF** (در حالت روشن شفاف است، در حالت سپیا رنگ گرم کاغذی می‌دهد و در حالت تاریک رنگ صفحه PDF را معکوس و شبانه می‌کند).
- **تغییر حالت مطالعه:**
  ```dart
  await themeController.setThemeMode(
    ReadingThemeMode.sepia,
    reason: 'User selected sepia reading mode',
  );
  ```
- **چرخش ترتیبی بین ۳ حالت با یک دکمه:**
  ```dart
  await themeController.cycleThemeMode(
    reason: 'User tapped theme cycle button',
  );
  ```

---

## ۵. نمونه کد استاندارد اتصال ویجت PDF (`SfPdfViewer.asset`) در UI

همکار شما در هر جای صفحه که می‌خواهد خود فایل PDF را نمایش دهد، کافی است ویجت `SfPdfViewer.asset` را به شکل زیر با `pdfController` و `themeController` ترکیب کند:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../logic/controllers/pdf_reader_controller.dart';
import '../logic/controllers/theme_controller.dart';

Widget buildPdfCanvas(BuildContext context) {
  final pdfController = context.watch<PdfReaderController>();
  final themeController = context.watch<ThemeController>();

  return ColorFiltered(
    colorFilter: themeController.pdfReadingColorFilter,
    child: KeyedSubtree(
      // استفاده از ValueKey باعث می‌شود هنگام تعویض بین کتاب ۱ و کتاب ۲، فایل PDF جدید بلافاصله رندر شود
      key: ValueKey<String>(pdfController.loadedBookPath),
      child: SfPdfViewer.asset(
        pdfController.loadedBookPath,
        controller: pdfController.pdfViewerController,
        onDocumentLoaded: pdfController.onPdfDocumentLoaded,
        onDocumentLoadFailed: pdfController.onPdfDocumentLoadFailed,
        onPageChanged: pdfController.onPdfPageChanged,
      ),
    ),
  );
}
```
