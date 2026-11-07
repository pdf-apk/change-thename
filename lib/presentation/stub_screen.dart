// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Presentation / UI Layer (`lib/presentation/`).
// Phase 2 Upgraded Interactive Preview & Admin Calibration Screen.
// Strictly isolated in `lib/presentation/stub_screen.dart` — consumes
// `PdfReaderController`, `LessonBuilderService`, `BookmarkService`, and
// `ThemeController` without modifying `lib/data/` or `lib/logic/`.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../core/constants/app_constants.dart';
import '../core/logging/app_logger.dart';
import '../data/models/bookmark_model.dart';
import '../data/models/lesson_model.dart';
import '../data/services/bookmark_service.dart';
import '../data/services/lesson_builder_service.dart';
import '../logic/controllers/pdf_reader_controller.dart';
import '../logic/controllers/theme_controller.dart';

class StubScreen extends StatefulWidget {
  const StubScreen({super.key});

  @override
  State<StubScreen> createState() => _StubScreenState();
}

class _StubScreenState extends State<StubScreen> {
  bool _isLogPanelExpanded = true;
  LogEventType? _selectedLogFilter;

  void _openSearchDialog(BuildContext context, PdfReaderController controller) {
    final TextEditingController searchController =
        TextEditingController(text: controller.searchQuery);

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('جستجو در متن PDF (In-PDF Search)'),
          content: TextField(
            controller: searchController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'عبارت مورد نظر را وارد کنید',
              hintText: 'مثال: مثلثات یا انرژی',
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

  void _openLessonBuilderModal(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext modalContext) {
        return const _LessonPageBuilderModal();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final PdfReaderController pdfController =
        context.watch<PdfReaderController>();
    final BookmarkService bookmarkService = context.watch<BookmarkService>();
    final ThemeController themeController = context.watch<ThemeController>();
    final LessonBuilderService builderService =
        context.watch<LessonBuilderService>();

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
                'User selected lesson "${lesson.id}" (${lesson.title}) from Drawer Lessons tab',
          );
          Navigator.of(context).pop();
        },
        onSelectBookmark: (BookmarkModel bookmark) async {
          await pdfController.switchBook(
            bookmark.bookPath,
            targetPage: bookmark.pageNumber,
            reason:
                'User selected bookmark "${bookmark.title}" (p.${bookmark.pageNumber}) from Drawer Bookmarks tab',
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
            // Quick Book 1 / Book 2 Switcher
            SegmentedButton<String>(
              segments: const <ButtonSegment<String>>[
                ButtonSegment<String>(
                  value: AppConstants.defaultBook1Path,
                  label: Text('کتاب ۱ (ریاضی)'),
                  icon: Icon(Icons.menu_book_outlined, size: 16),
                ),
                ButtonSegment<String>(
                  value: AppConstants.defaultBook2Path,
                  label: Text('کتاب ۲ (فیزیک)'),
                  icon: Icon(Icons.science_outlined, size: 16),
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
                    ? '${activeLesson.title} (${activeLesson.pageRangeLabel})'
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
            tooltip: 'جستجو در PDF (Search)',
            icon: const Icon(Icons.search),
            onPressed: () => _openSearchDialog(context, pdfController),
          ),

          // Zoom Out (-)
          IconButton(
            tooltip: 'کوچک‌نمایی (Zoom Out)',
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
            tooltip: 'بزرگ‌نمایی (Zoom In)',
            icon: const Icon(Icons.zoom_in),
            onPressed: () => pdfController.zoomIn(
              reason: 'User clicked Zoom In button in AppBar',
            ),
          ),

          // Bookmark Current Page Toggle
          IconButton(
            tooltip: isCurrentPageBookmarked
                ? 'حذف نشان صفحه فعلی'
                : 'نشان کردن صفحه فعلی (Bookmark)',
            icon: Icon(
              isCurrentPageBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: isCurrentPageBookmarked ? Colors.amber.shade700 : null,
            ),
            onPressed: () {
              final String defaultTitle = activeLesson != null
                  ? '${activeLesson.title} — صفحه ${pdfController.currentPageNumber}'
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
            tooltip: 'تغییر حالت مطالعه (Light / Dark / Sepia)',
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
                child: Text('روشن (Light Mode)'),
              ),
              PopupMenuItem<ReadingThemeMode>(
                value: ReadingThemeMode.dark,
                child: Text('تاریک (Dark Mode)'),
              ),
              PopupMenuItem<ReadingThemeMode>(
                value: ReadingThemeMode.sepia,
                child: Text('سپیا / محافظ چشم (Sepia Mode)'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openLessonBuilderModal(context),
        icon: const Icon(Icons.tune),
        label: const Text('پنل تنظیم صفحات (Lesson Page Builder)'),
      ),
      body: pdfController.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Active Search Match Bar (if search query is active)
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
                        'فایل: ${pdfController.loadedBookPath}  ·  '
                        'صفحه فعلی: ${pdfController.currentPageNumber}'
                        '${pdfController.totalPagesCount > 0 ? " / ${pdfController.totalPagesCount}" : ""}  ·  '
                        'حالت: ${themeController.themeLabel}'
                        '${builderService.hasLocalOverrides ? "  ·  [دارای تغییرات کالیبراسیون محلی]" : ""}',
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

                // Main PDF Viewer Canvas with Sepia / Dark Eye-Care Filter Overlay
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

                // Collapsible Live AppLogger Panel (Bottom Sheet / Panel)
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
              // Header Strip with Expand/Collapse Toggle & Event Filter Chips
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
                        'LIVE AUDIT LOG PANEL (${filtered.length} / $totalCount events)',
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
// DRAWER WITH TABS FOR "LESSONS (درس‌ها)" AND "BOOKMARKS (نشان‌شده‌ها)"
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

    return Drawer(
      width: 340,
      child: DefaultTabController(
        length: 2,
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                alignment: Alignment.centerRight,
                child: const Text(
                  'فهرست دروس و نشان‌شده‌ها',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const TabBar(
                tabs: <Widget>[
                  Tab(
                    icon: Icon(Icons.list_alt),
                    text: 'درس‌ها (Lessons)',
                  ),
                  Tab(
                    icon: Icon(Icons.bookmarks_outlined),
                    text: 'نشان‌شده‌ها (Bookmarks)',
                  ),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: <Widget>[
                    // Tab 1: Lessons List
                    ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: pdfController.lessons.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (BuildContext context, int index) {
                        final LessonModel lesson = pdfController.lessons[index];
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
                            '${lesson.subject} · ${lesson.bookPath} · ${lesson.pageRangeLabel}',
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
                                  '${bm.bookPath} · صفحه ${bm.pageNumber}',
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

// ============================================================================
// LESSON PAGE BUILDER & ADMIN CALIBRATION MODAL (پنل تنظیم صفحات)
// ============================================================================

class _LessonPageBuilderModal extends StatefulWidget {
  const _LessonPageBuilderModal();

  @override
  State<_LessonPageBuilderModal> createState() =>
      _LessonPageBuilderModalState();
}

class _LessonPageBuilderModalState extends State<_LessonPageBuilderModal> {
  String? _selectedLessonId;
  bool _isCreatingNewLesson = false;

  final TextEditingController _idController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _startPageController = TextEditingController();
  final TextEditingController _endPageController = TextEditingController();
  String _selectedBookPath = AppConstants.defaultBook1Path;
  String? _exportedJsonPreview;
  String? _statusBanner;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final PdfReaderController pdfController =
          context.read<PdfReaderController>();
      final LessonModel? initial = pdfController.activeLesson ??
          (pdfController.lessons.isNotEmpty
              ? pdfController.lessons.first
              : null);
      if (initial != null) {
        _populateFormFromLesson(initial);
      }
    });
  }

  void _populateFormFromLesson(LessonModel lesson) {
    setState(() {
      _isCreatingNewLesson = false;
      _selectedLessonId = lesson.id;
      _idController.text = lesson.id;
      _titleController.text = lesson.title;
      _subjectController.text = lesson.subject;
      _selectedBookPath = lesson.bookPath;
      _startPageController.text = lesson.pageNumber.toString();
      _endPageController.text = lesson.endPage?.toString() ?? '';
    });
  }

  void _prepareNewLessonForm(PdfReaderController pdfController) {
    final int nextIndex = pdfController.lessons.length + 1;
    setState(() {
      _isCreatingNewLesson = true;
      _selectedLessonId = null;
      _idController.text =
          'lesson_${nextIndex.toString().padLeft(2, '0')}';
      _titleController.text = '';
      _subjectController.text =
          pdfController.loadedBookPath == AppConstants.defaultBook1Path
              ? 'ریاضی پایه دهم'
              : 'فیزیک پایه دهم';
      _selectedBookPath = pdfController.loadedBookPath;
      _startPageController.text = pdfController.currentPageNumber.toString();
      _endPageController.text = '';
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    _titleController.dispose();
    _subjectController.dispose();
    _startPageController.dispose();
    _endPageController.dispose();
    super.dispose();
  }

  Future<void> _saveCalibration(
    LessonBuilderService builderService,
    PdfReaderController pdfController,
  ) async {
    final int? parsedStart = int.tryParse(_startPageController.text.trim());
    final int? parsedEnd = _endPageController.text.trim().isEmpty
        ? null
        : int.tryParse(_endPageController.text.trim());

    if (parsedStart == null || parsedStart < 1) {
      setState(() {
        _statusBanner = 'خطا: شماره صفحه شروع باید عددی بزرگتر یا مساوی ۱ باشد.';
      });
      return;
    }

    try {
      final LessonModel saved = await builderService.saveOrUpdateLesson(
        id: _idController.text,
        title: _titleController.text.isEmpty
            ? 'درس بدون عنوان'
            : _titleController.text,
        bookPath: _selectedBookPath,
        pageNumber: parsedStart,
        endPage: parsedEnd,
        subject: _subjectController.text.isEmpty
            ? 'عمومی'
            : _subjectController.text,
        reason:
            'Admin saved lesson "${_idController.text}" (start: $parsedStart, end: $parsedEnd) in Lesson Page Builder modal',
      );

      pdfController.syncLessonsCatalog(
        builderService.lessons,
        reason:
            'Synchronized PdfReaderController catalog after editing "${saved.id}" in Lesson Page Builder',
      );

      setState(() {
        _isCreatingNewLesson = false;
        _selectedLessonId = saved.id;
        _statusBanner =
            'تغییرات درس "${saved.title}" (صفحه ${saved.pageNumber}${saved.endPage != null ? " تا ${saved.endPage}" : ""}) ذخیره شد.';
      });
    } catch (error) {
      setState(() {
        _statusBanner = 'خطا در ذخیره‌سازی: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final PdfReaderController pdfController =
        context.watch<PdfReaderController>();
    final LessonBuilderService builderService =
        context.watch<LessonBuilderService>();

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                const Text(
                  'پنل تنظیم صفحات و کالیبراسیون دروس (Lesson Page Builder)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Current Live PDF Page Banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blueGrey.shade900,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    'در حال مشاهده: ${pdfController.loadedBookPath}  |  صفحه فعلی PDF: ${pdfController.currentPageNumber}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      FilledButton.tonalIcon(
                        icon: const Icon(Icons.first_page, size: 16),
                        label: Text(
                          'تنظیم صفحه ${pdfController.currentPageNumber} به عنوان شروع درس',
                        ),
                        onPressed: () {
                          setState(() {
                            _startPageController.text =
                                pdfController.currentPageNumber.toString();
                            _selectedBookPath = pdfController.loadedBookPath;
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      FilledButton.tonalIcon(
                        icon: const Icon(Icons.last_page, size: 16),
                        label: Text(
                          'تنظیم صفحه ${pdfController.currentPageNumber} به عنوان پایان درس',
                        ),
                        onPressed: () {
                          setState(() {
                            _endPageController.text =
                                pdfController.currentPageNumber.toString();
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Select Existing Lesson or Create New Lesson
            Row(
              children: <Widget>[
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _isCreatingNewLesson ? null : _selectedLessonId,
                    decoration: const InputDecoration(
                      labelText: 'انتخاب درس برای ویرایش',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: builderService.lessons.map((LessonModel lesson) {
                      return DropdownMenuItem<String>(
                        value: lesson.id,
                        child: Text(
                          '[$lesson.id] ${lesson.title} (${lesson.pageRangeLabel})',
                        ),
                      );
                    }).toList(),
                    onChanged: (String? lessonId) {
                      if (lessonId == null) return;
                      final LessonModel found = builderService.lessons
                          .firstWhere((LessonModel l) => l.id == lessonId);
                      _populateFormFromLesson(found);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('افزودن درس جدید'),
                  onPressed: () => _prepareNewLessonForm(pdfController),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Form Fields: ID, Book Path, Title, Subject, Start Page, End Page
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _idController,
                    readOnly: !_isCreatingNewLesson,
                    decoration: const InputDecoration(
                      labelText: 'شناسه درس (Lesson ID)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedBookPath,
                    decoration: const InputDecoration(
                      labelText: 'فایل کتاب (Book Asset Path)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: const <DropdownMenuItem<String>>[
                      DropdownMenuItem<String>(
                        value: AppConstants.defaultBook1Path,
                        child: Text(AppConstants.defaultBook1Path),
                      ),
                      DropdownMenuItem<String>(
                        value: AppConstants.defaultBook2Path,
                        child: Text(AppConstants.defaultBook2Path),
                      ),
                    ],
                    onChanged: (String? val) {
                      if (val != null) {
                        setState(() {
                          _selectedBookPath = val;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: <Widget>[
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _titleController,
                    textDirection: TextDirection.rtl,
                    decoration: const InputDecoration(
                      labelText: 'عنوان درس (Persian Title)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _subjectController,
                    textDirection: TextDirection.rtl,
                    decoration: const InputDecoration(
                      labelText: 'نام کتاب / درس (Subject)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _startPageController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'صفحه شروع (page_number)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _endPageController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'صفحه پایان (end_page - اختیاری)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (_statusBanner != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _statusBanner!,
                  style: const TextStyle(
                    color: Colors.teal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            // Action Buttons: Save Calibration, Export & Copy JSON, Reset Overrides
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: <Widget>[
                FilledButton.icon(
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('ذخیره در حافظه محلی (Save Calibration)'),
                  onPressed: () =>
                      _saveCalibration(builderService, pdfController),
                ),
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.copy_all),
                  label: const Text('کپی JSON بروزشده (Copy Updated JSON)'),
                  onPressed: () async {
                    final String jsonStr =
                        await builderService.exportJsonString(
                      copyToClipboard: true,
                      reason:
                          'Admin clicked "Copy Updated JSON" in Lesson Page Builder modal',
                    );
                    setState(() {
                      _exportedJsonPreview = jsonStr;
                      _statusBanner =
                          'فایل JSON تولید شد، در کلیپ‌بورد کپی گردید و در AppLogger ثبت شد.';
                    });
                  },
                ),
                if (builderService.hasLocalOverrides)
                  TextButton.icon(
                    icon: const Icon(Icons.restore),
                    label: const Text('بازنشانی به فایل پیش‌فرض'),
                    onPressed: () async {
                      final List<LessonModel> restored =
                          await builderService.resetOverridesToDefaults(
                        reason:
                            'Admin clicked Reset Overrides to Defaults in Lesson Page Builder modal',
                      );
                      pdfController.syncLessonsCatalog(
                        restored,
                        reason:
                            'Restored default lessons catalog after reset in Lesson Page Builder',
                      );
                      if (restored.isNotEmpty) {
                        _populateFormFromLesson(restored.first);
                      }
                      setState(() {
                        _statusBanner =
                            'تغییرات محلی پاک شد و مقادیر پیش‌فرض lessons.json بازگردانی شد.';
                      });
                    },
                  ),
              ],
            ),

            if (_exportedJsonPreview != null) ...<Widget>[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                constraints: const BoxConstraints(maxHeight: 180),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    _exportedJsonPreview!,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: Colors.tealAccent,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
