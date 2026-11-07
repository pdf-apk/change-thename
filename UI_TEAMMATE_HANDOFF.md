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
