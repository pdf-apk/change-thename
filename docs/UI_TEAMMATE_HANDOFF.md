# UI Teammate & AI Agent Handoff Guide (`docs/UI_TEAMMATE_HANDOFF.md`)

> **بخش اطلاعاتی و راهنمای اختصاصی همکار UI (`lib/presentation/`)**
> تمام مستندات و توضیحات پروژه در پوشهٔ `docs/` متمرکز شده‌اند تا بات تلگرام بتواند هر ۱۰ دقیقه تغییرات را رصد و گزارش کند.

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

4. **`context.watch<LessonBuilderService>()`**
   - **State:** `lessons`, `hasLocalOverrides`
   - **Methods:**
     - `saveOrUpdateLesson(..., reason: '...')`
     - `exportJsonString(copyToClipboard: true, reason: '...')`
     - `resetOverridesToDefaults(reason: '...')`

---

## 3. Important UX Flow Note for UI Agent (انتخاب داینامیک کتاب و منوی درس ۱ تا N)

- **نام کتاب‌ها و تعداد درس‌ها کاملاً پویا (Dynamic) هستند:** هرگز نام کتاب‌ها یا تعداد ثابتی از درس‌ها را در کدهای UI هاردکد (Hardcode) نکنید.
- **جریان ناوبری مورد انتظار در UI:**
  1. زمانی که کاربر وارد برنامه می‌شود یا قصد تعویض کتاب را دارد، لیست **کتاب‌های موجود** را به‌صورت داینامیک از روی فیلدهای `subject` و `bookPath` موجود در لیست `lessons` نمایش دهید.
  2. پس از انتخاب هر کتاب، **منوی درس‌های همان کتاب** (`درس ۱`، `درس ۲` تا هر تعداد درس `N` که برای آن کتاب تعریف شده است) نمایش داده شود.
  3. با کلیک کاربر روی هر درس، متد `pdfReaderController.selectLesson(lesson, reason: 'User selected lesson from book menu')` صدا زده شود تا مستقیم به صفحهٔ شروع (`pageNumber`) همان درس در فایل PDF پرش کند.
