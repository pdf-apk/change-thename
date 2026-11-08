// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Presentation / UI Layer (`lib/presentation/`).
// Clean reader interface:
// - Book Switcher (کتاب ۱ / کتاب ۲)
// - Dynamic lesson menu (درس ۱ تا N)
// - Jump to page, Zoom, In-PDF text search, Bookmark, Eye-care theme modes
// - Pure offline reader: Lessons and PDF assets are fixed at build-time.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../core/constants/app_constants.dart';
import '../core/logging/app_logger.dart';
import '../data/models/bookmark_model.dart';
import '../data/models/lesson_model.dart';
import '../data/services/bookmark_service.dart';
import '../logic/controllers/pdf_reader_controller.dart';
import '../logic/controllers/theme_controller.dart';

class StubScreen extends StatefulWidget {
  const StubScreen({super.key});

  @override
  State<StubScreen> createState() => _StubScreenState();
}

class _StubScreenState extends State<StubScreen> {
  bool _isLogPanelExpanded = false;
  LogEventType? _selectedLogFilter;

  void _openSearchDialog(BuildContext context, PdfReaderController controller) {
    final TextEditingController searchController =
        TextEditingController(text: controller.searchQuery);

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('جستجو در متن PDF'),
          content: TextField(
            controller: searchController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'عبارت مورد نظر را وارد کنید',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (String value) {
              controller.searchText(
                value,
                reason: 'User submitted search query "$value" from Search Dialog',
              );
              Navigator.of(dialogContext).pop();
            },
          ),
          actions: <Widget>[
            if (controller.searchQuery.isNotEmpty)
              TextButton(
                onPressed: () {
                  controller.clearSearch(
                    reason: 'User clicked Clear Search inside Search Dialog',
                  );
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('پاک کردن جستجو'),
              ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('انصراف'),
            ),
            FilledButton.icon(
              icon: const Icon(Icons.search),
              label: const Text('جستجو'),
              onPressed: () {
                controller.searchText(
                  searchController.text,
                  reason:
                      'User clicked Search button in Search Dialog for "${searchController.text}"',
                );
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final PdfReaderController pdfController =
        context.watch<PdfReaderController>();
    final BookmarkService bookmarkService = context.watch<BookmarkService>();
    final ThemeController themeController = context.watch<ThemeController>();

    final LessonModel? activeLesson = pdfController.activeLesson;
    final bool isCurrentPageBookmarked = bookmarkService.isPageBookmarked(
      pdfController.loadedBookPath,
      pdfController.currentPageNumber,
    );

    return Scaffold(
      backgroundColor: themeController.scaffoldBackgroundColor,
      drawer: _ReaderNavigationDrawer(
        onSelectLesson: (LessonModel lesson) {
          pdfController.selectLesson(
            lesson,
            reason:
                'User selected lesson "${lesson.id}" (${lesson.title}) from Drawer',
          );
          Navigator.of(context).pop();
        },
        onSelectBookmark: (BookmarkModel bookmark) async {
          await pdfController.switchBook(
            bookmark.bookPath,
            targetPage: bookmark.pageNumber,
            reason:
                'User selected bookmark "${bookmark.title}" (p.${bookmark.pageNumber}) from Drawer',
          );
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        },
      ),
      appBar: AppBar(
        backgroundColor: themeController.surfaceColor,
        foregroundColor: themeController.primaryTextColor,
        elevation: 1,
        titleSpacing: 8,
        title: Row(
          children: <Widget>[
            // Book 1 / Book 2 Switcher
            SegmentedButton<String>(
              segments: const <ButtonSegment<String>>[
                ButtonSegment<String>(
                  value: AppConstants.defaultBook1Path,
                  label: Text('کتاب ۱'),
                  icon: Icon(Icons.menu_book_outlined, size: 16),
                ),
                ButtonSegment<String>(
                  value: AppConstants.defaultBook2Path,
                  label: Text('کتاب ۲'),
                  icon: Icon(Icons.book_outlined, size: 16),
                ),
              ],
              selected: <String>{pdfController.loadedBookPath},
              onSelectionChanged: (Set<String> selection) {
                final String targetBook = selection.first;
                pdfController.switchBook(
                  targetBook,
                  reason:
                      'User switched active book to "$targetBook" via AppBar SegmentedButton',
                );
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                activeLesson != null
                    ? '${activeLesson.subject}: ${activeLesson.title} (${activeLesson.pageRangeLabel})'
                    : pdfController.loadedBookPath,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          // Search Dialog Trigger
          IconButton(
            tooltip: 'جستجو در PDF',
            icon: const Icon(Icons.search),
            onPressed: () => _openSearchDialog(context, pdfController),
          ),

          // Zoom Out (-)
          IconButton(
            tooltip: 'کوچک‌نمایی',
            icon: const Icon(Icons.zoom_out),
            onPressed: () => pdfController.zoomOut(
              reason: 'User clicked Zoom Out button in AppBar',
            ),
          ),

          // Zoom Reset Indicator
          TextButton(
            onPressed: () => pdfController.resetZoom(
              reason: 'User clicked Zoom percentage indicator in AppBar to reset zoom',
            ),
            child: Text(
              '${(pdfController.zoomLevel * 100).round()}%',
              style: TextStyle(
                color: themeController.primaryTextColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Zoom In (+)
          IconButton(
            tooltip: 'بزرگ‌نمایی',
            icon: const Icon(Icons.zoom_in),
            onPressed: () => pdfController.zoomIn(
              reason: 'User clicked Zoom In button in AppBar',
            ),
          ),

          // Bookmark Current Page Toggle
          IconButton(
            tooltip: isCurrentPageBookmarked
                ? 'حذف نشان صفحه فعلی'
                : 'نشان کردن صفحه فعلی',
            icon: Icon(
              isCurrentPageBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: isCurrentPageBookmarked ? Colors.amber.shade700 : null,
            ),
            onPressed: () {
              final String defaultTitle = activeLesson != null
                  ? '${activeLesson.subject} — ${activeLesson.title} (صفحه ${pdfController.currentPageNumber})'
                  : 'صفحه ${pdfController.currentPageNumber}';
              bookmarkService.toggleBookmarkForPage(
                bookPath: pdfController.loadedBookPath,
                pageNumber: pdfController.currentPageNumber,
                defaultTitle: defaultTitle,
                lessonId: activeLesson?.id,
                reason:
                    'User clicked Bookmark toggle in AppBar for ${pdfController.loadedBookPath} p.${pdfController.currentPageNumber}',
              );
            },
          ),

          // Reading Mode Theme Switcher (Light / Dark / Sepia)
          PopupMenuButton<ReadingThemeMode>(
            tooltip: 'حالت مطالعه',
            icon: const Icon(Icons.palette_outlined),
            initialValue: themeController.themeMode,
            onSelected: (ReadingThemeMode mode) {
              themeController.setThemeMode(
                mode,
                reason: 'User selected "${mode.name}" reading mode from AppBar menu',
              );
            },
            itemBuilder: (BuildContext context) =>
                const <PopupMenuEntry<ReadingThemeMode>>[
              PopupMenuItem<ReadingThemeMode>(
                value: ReadingThemeMode.light,
                child: Text('روشن (Light)'),
              ),
              PopupMenuItem<ReadingThemeMode>(
                value: ReadingThemeMode.dark,
                child: Text('تاریک (Dark)'),
              ),
              PopupMenuItem<ReadingThemeMode>(
                value: ReadingThemeMode.sepia,
                child: Text('سپیا / محافظ چشم (Sepia)'),
              ),
            ],
          ),
        ],
      ),
      body: pdfController.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Active Search Match Bar
                if (pdfController.searchQuery.isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    color: Colors.amber.shade900,
                    child: Row(
                      children: <Widget>[
                        const Icon(Icons.manage_search, color: Colors.white, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'جستجو: "${pdfController.searchQuery}"  |  نتیجه ${pdfController.currentSearchMatchIndex} از ${pdfController.totalSearchMatchesCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'نتیجه قبلی',
                          icon: const Icon(Icons.keyboard_arrow_up, color: Colors.white),
                          onPressed: () => pdfController.prevMatch(
                            reason: 'User clicked Previous Search Match in Search Bar',
                          ),
                        ),
                        IconButton(
                          tooltip: 'نتیجه بعدی',
                          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white),
                          onPressed: () => pdfController.nextMatch(
                            reason: 'User clicked Next Search Match in Search Bar',
                          ),
                        ),
                        IconButton(
                          tooltip: 'بستن جستجو',
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => pdfController.clearSearch(
                            reason: 'User closed active search bar in StubScreen',
                          ),
                        ),
                      ],
                    ),
                  ),

                // Status & Quick Page Navigation Bar
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  color: themeController.surfaceColor,
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        'صفحه فعلی: ${pdfController.currentPageNumber}'
                        '${pdfController.totalPagesCount > 0 ? " از ${pdfController.totalPagesCount}" : ""}  ·  '
                        'حالت: ${themeController.themeLabel}',
                        style: TextStyle(
                          color: themeController.primaryTextColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          OutlinedButton.icon(
                            icon: const Icon(Icons.chevron_left, size: 16),
                            label: const Text('صفحه قبل'),
                            onPressed: () {
                              final int prev =
                                  (pdfController.currentPageNumber - 1)
                                      .clamp(1, 9999);
                              pdfController.jumpToPage(
                                prev,
                                reason:
                                    'User clicked Previous Page button in StubScreen toolbar',
                              );
                            },
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.chevron_right, size: 16),
                            label: const Text('صفحه بعد'),
                            onPressed: () {
                              final int next =
                                  pdfController.currentPageNumber + 1;
                              pdfController.jumpToPage(
                                next,
                                reason:
                                    'User clicked Next Page button in StubScreen toolbar',
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                if (pdfController.errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.red.shade900,
                    child: Text(
                      'خطا: ${pdfController.errorMessage}',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),

                // Main PDF Viewer Canvas with Reading Color Filter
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
                ),

                // Collapsible Live AppLogger Panel for Audit Verification
                _buildCollapsibleLogPanel(),
              ],
            ),
    );
  }

  ColorFilter _buildReadingColorFilter(ReadingThemeMode mode) {
    switch (mode) {
      case ReadingThemeMode.light:
        return const ColorFilter.mode(Colors.transparent, BlendMode.dst);
      case ReadingThemeMode.sepia:
        return const ColorFilter.mode(
          Color(0x28D4A359),
          BlendMode.multiply,
        );
      case ReadingThemeMode.dark:
        return const ColorFilter.matrix(<double>[
          -1,  0,  0, 0, 255,
           0, -1,  0, 0, 255,
           0,  0, -1, 0, 255,
           0,  0,  0, 1,   0,
        ]);
    }
  }

  Widget _buildCollapsibleLogPanel() {
    return ValueListenableBuilder<int>(
      valueListenable: AppLogger.logCountNotifier,
      builder: (BuildContext context, int totalCount, Widget? _) {
        final List<LogEntry> allLogs = AppLogger.auditHistory;
        final List<LogEntry> filtered = _selectedLogFilter == null
            ? allLogs
            : allLogs
                .where((LogEntry e) => e.eventType == _selectedLogFilter)
                .toList();

        return Container(
          color: const Color(0xFF0F172A),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              InkWell(
                onTap: () {
                  setState(() {
                    _isLogPanelExpanded = !_isLogPanelExpanded;
                  });
                },
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        _isLogPanelExpanded
                            ? Icons.keyboard_arrow_down
                            : Icons.keyboard_arrow_up,
                        color: Colors.tealAccent,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'AUDIT LOG (${filtered.length} / $totalCount events)',
                        style: const TextStyle(
                          color: Colors.tealAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const Spacer(),
                      Wrap(
                        spacing: 6,
                        children: <Widget>[
                          _buildFilterChip(null, 'ALL'),
                          _buildFilterChip(LogEventType.NAVIGATE, 'NAVIGATE'),
                          _buildFilterChip(LogEventType.LOAD, 'LOAD'),
                          _buildFilterChip(LogEventType.PERSIST, 'PERSIST'),
                          _buildFilterChip(LogEventType.ERROR, 'ERROR'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (_isLogPanelExpanded)
                SizedBox(
                  height: 190,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    itemCount: filtered.length,
                    itemBuilder: (BuildContext context, int index) {
                      final LogEntry entry =
                          filtered[filtered.length - 1 - index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: SelectableText(
                          entry.toFormattedConsoleBlock(),
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(LogEventType? type, String label) {
    final bool isSelected = _selectedLogFilter == type;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedLogFilter = type;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: isSelected ? Colors.tealAccent.withAlpha(40) : Colors.white10,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isSelected ? Colors.tealAccent : Colors.white24,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 10,
            color: isSelected ? Colors.tealAccent : Colors.white70,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// DRAWER: DYNAMIC LESSON MENU (درس ۱ تا N) & BOOKMARKS
// ============================================================================

class _ReaderNavigationDrawer extends StatelessWidget {
  final ValueChanged<LessonModel> onSelectLesson;
  final ValueChanged<BookmarkModel> onSelectBookmark;

  const _ReaderNavigationDrawer({
    required this.onSelectLesson,
    required this.onSelectBookmark,
  });

  @override
  Widget build(BuildContext context) {
    final PdfReaderController pdfController =
        context.watch<PdfReaderController>();
    final BookmarkService bookmarkService = context.watch<BookmarkService>();

    // Dynamic lessons for the currently selected book
    final List<LessonModel> currentBookLessons = pdfController.lessons
        .where((LessonModel l) => l.bookPath == pdfController.loadedBookPath)
        .toList();

    return Drawer(
      width: 320,
      child: DefaultTabController(
        length: 2,
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                alignment: Alignment.centerRight,
                child: Text(
                  'فهرست درس‌های ${pdfController.loadedBookPath == AppConstants.defaultBook1Path ? "کتاب ۱" : "کتاب ۲"}',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
              const TabBar(
                tabs: <Widget>[
                  Tab(
                    icon: Icon(Icons.list_alt),
                    text: 'درس‌ها',
                  ),
                  Tab(
                    icon: Icon(Icons.bookmarks_outlined),
                    text: 'نشان‌شده‌ها',
                  ),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: <Widget>[
                    // Tab 1: Dynamic Lessons List for Current Book
                    currentBookLessons.isEmpty
                        ? const Center(
                            child: Text('هیچ درسی برای این کتاب تعریف نشده است.'),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(12),
                            itemCount: currentBookLessons.length,
                            separatorBuilder: (_, __) => const Divider(height: 1),
                            itemBuilder: (BuildContext context, int index) {
                              final LessonModel lesson = currentBookLessons[index];
                              final bool isSelected =
                                  pdfController.activeLesson?.id == lesson.id;
                              return ListTile(
                                selected: isSelected,
                                title: Text(
                                  lesson.title,
                                  textDirection: TextDirection.rtl,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                subtitle: Text(
                                  lesson.pageRangeLabel,
                                  style: const TextStyle(fontSize: 11),
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => onSelectLesson(lesson),
                              );
                            },
                          ),

                    // Tab 2: Bookmarks List
                    bookmarkService.bookmarks.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Text(
                                'هیچ صفحه‌ای نشان نشده است.\nبا زدن آیکون نشان در نوار بالا، صفحه فعلی را ذخیره کنید.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(12),
                            itemCount: bookmarkService.bookmarks.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (BuildContext context, int index) {
                              final BookmarkModel bm =
                                  bookmarkService.bookmarks[index];
                              return ListTile(
                                leading: const Icon(
                                  Icons.bookmark,
                                  color: Colors.amber,
                                ),
                                title: Text(
                                  bm.title,
                                  textDirection: TextDirection.rtl,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                subtitle: Text(
                                  'صفحه ${bm.pageNumber}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                                trailing: IconButton(
                                  tooltip: 'حذف نشان',
                                  icon: const Icon(Icons.delete_outline, size: 18),
                                  onPressed: () {
                                    bookmarkService.removeBookmark(
                                      bm.id,
                                      reason:
                                          'User deleted bookmark "${bm.id}" from Drawer Bookmarks tab',
                                    );
                                  },
                                ),
                                onTap: () => onSelectBookmark(bm),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
