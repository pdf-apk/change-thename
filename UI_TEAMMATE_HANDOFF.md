# UI Teammate & AI Agent Handoff Guide (`lib/presentation/`)

## 1. Strict Folder Boundary Rule
- **ALLOWED SCOPE:** You may ONLY create, edit, or delete files inside `lib/presentation/`.
- **FORBIDDEN SCOPE:** Do **NOT** touch `lib/core/`, `lib/data/`, `lib/logic/`, `assets/`, or `pubspec.yaml`.
- **LOGGING RULE:** Every controller/service method requires a `reason: "..."` string so `AppLogger` records why the UI triggered the action.

## 2. Available Providers (Already Wired in `main.dart`)
Your UI widgets in `lib/presentation/` can directly consume:
1. **`context.watch<PdfReaderController>()`**
   - `lessons`, `activeLesson`, `loadedBookPath`, `currentPageNumber`, `totalPagesCount`, `zoomLevel`, `searchQuery`, `currentSearchMatchIndex`, `totalSearchMatchesCount`
   - `selectLesson(lesson, reason: '...')`
   - `switchBook(bookPath, targetPage: ..., reason: '...')`
   - `jumpToPage(pageNumber, reason: '...')`
   - `zoomIn(reason: '...')`, `zoomOut(reason: '...')`, `resetZoom(reason: '...')`
   - `searchText(query, reason: '...')`, `nextMatch(reason: '...')`, `prevMatch(reason: '...')`, `clearSearch(reason: '...')`
2. **`context.watch<BookmarkService>()`**
   - `bookmarks`, `isPageBookmarked(bookPath, pageNumber)`
   - `toggleBookmarkForPage(bookPath: ..., pageNumber: ..., defaultTitle: ..., lessonId: ..., reason: '...')`
   - `removeBookmark(id, reason: '...')`
3. **`context.watch<ThemeController>()`**
   - `themeMode` (`ReadingThemeMode.light`, `dark`, `sepia`), `themeLabel`, `scaffoldBackgroundColor`, `surfaceColor`, `primaryTextColor`
   - `setThemeMode(mode, reason: '...')`, `cycleThemeMode(reason: '...')`
4. **`context.watch<LessonBuilderService>()`**
   - `lessons`, `hasLocalOverrides`
   - `saveOrUpdateLesson(..., reason: '...')`
   - `exportJsonString(copyToClipboard: true, reason: '...')`
   - `resetOverridesToDefaults(reason: '...')`

---

## 3. Important UX Flow Note for UI Agent (Book Selection -> Dynamic Lessons Menu)
- **Book Names & Lesson Counts are Dynamic:** Never hardcode book names or a fixed number of lessons in the UI.
- **Expected Navigation Flow:**
  1. When the user enters the app or switches books, display the selectable **Books** (derived dynamically from the `subject` / `bookPath` in `lessons` catalog).
  2. Once a Book is selected, display its specific **Lessons Menu** (`درس ۱`, `درس ۲`, ... up to whatever number of lessons `N` are defined for that book).
  3. Clicking any lesson calls `pdfReaderController.selectLesson(lesson, reason: 'User selected lesson from book menu')` to jump directly to its calibrated start page.
