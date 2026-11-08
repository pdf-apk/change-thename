# UI Teammate & AI Agent Handoff Guide (`docs/UI_TEAMMATE_HANDOFF.md`)

> **بخش اطلاعاتی و راهنمای اختصاصی همکار UI (`lib/presentation/`)**

---

## 1. Strict Folder Boundary Rule (قانون مرزبندی پوشه‌ها)
- **ALLOWED SCOPE (مجاز برای تیم UI):** شما فقط مجاز به ایجاد، ویرایش یا حذف فایل‌ها در داخل پوشهٔ `lib/presentation/` هستید.
- **FORBIDDEN SCOPE (ممنوع برای تیم UI):** به هیچ عنوان فایل‌های داخل `lib/core/`، `lib/data/`، `lib/logic/`، `assets/` یا `pubspec.yaml` را تغییر ندهید.
- **LOGGING RULE (قانون ثبت لاگ با دلیل):** تمام متدهای کنترلرها و سرویس‌ها یک پارامتر الزامی `reason: "..."` دریافت می‌کنند تا `AppLogger` دقیقاً ثبت کند به چه دلیلی آن متد از سمت UI فراخوانی شده است.

---

## 2. Available Providers (سرویس‌های آماده در `main.dart`)

ویجت‌های شما در `lib/presentation/` می‌توانند مستقیماً از طریق `Provider` به سرویس‌های زیر متصل شوند:

1. **`context.watch<PdfReaderController>()`**
   - **State:** `lessons`, `activeLesson`, `loadedBookPath`, `currentPageNumber`, `totalPagesCount`, `zoomLevel`, `searchQuery`, `currentSearchMatchIndex`, `totalSearchMatchesCount`
   - **Methods:**
     - `selectLesson(lesson, reason: '...')`
     - `switchBook(bookPath, targetPage: ..., reason: '...')`
     - `jumpToPage(pageNumber, reason: '...')`
     - `zoomIn(reason: '...')`, `zoomOut(reason: '...')`, `resetZoom(reason: '...')`
     - `searchText(query, reason: '...')`, `nextMatch(reason: '...')`, `prevMatch(reason: '...')`, `clearSearch(reason: '...')`

2. **`context.watch<BookmarkService>()`**
   - **State:** `bookmarks`, `isPageBookmarked(bookPath, pageNumber)`
   - **Methods:**
     - `toggleBookmarkForPage(bookPath: ..., pageNumber: ..., defaultTitle: ..., lessonId: ..., reason: '...')`
     - `removeBookmark(id, reason: '...')`

3. **`context.watch<ThemeController>()`**
   - **State:** `themeMode` (`ReadingThemeMode.light`, `dark`, `sepia`), `themeLabel`, `scaffoldBackgroundColor`, `surfaceColor`, `primaryTextColor`
   - **Methods:**
     - `setThemeMode(mode, reason: '...')`, `cycleThemeMode(reason: '...')`

---

## 3. قانون کلیدی: عدم ویرایش دروس یا تعویض PDF در داخل برنامه (Build-Time Only)

- فایل‌های PDF (`assets/pdfs/book1.pdf` و `assets/pdfs/book2.pdf`) و درس‌های مربوط به هر کتاب در `assets/data/lessons.json` در زمان بیلد مشخص می‌شوند.
- در داخل رابط کاربری برنامه نباید هیچ بخش تنظیمی برای تغییر دادن فایل PDF یا ویرایش درس‌ها وجود داشته باشد.
- وظیفه رابط کاربری فقط نمایش کتاب ۱ و کتاب ۲، نمایش منوی درس‌های تعریف‌شده (درس ۱ تا N)، و پرش به صفحه مربوطه است.
