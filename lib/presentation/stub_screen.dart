// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Presentation / UI Layer ONLY (`lib/presentation/`).
// Complete Glassmorphism Offline PDF Reader UI connected to `PdfReaderController`,
// `BookmarkService`, and `ThemeController` via Provider.
// Strictly read-only: NO in-app PDF or lesson editing settings.
// ============================================================================

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../data/models/lesson_model.dart';
import '../data/services/bookmark_service.dart';
import '../logic/controllers/pdf_reader_controller.dart';
import '../logic/controllers/theme_controller.dart';
import 'widgets/glass_container.dart';
import 'widgets/reader_glass_drawer.dart';
import 'widgets/reader_search_bar.dart';

class StubScreen extends StatefulWidget {
  const StubScreen({super.key});

  @override
  State<StubScreen> createState() => _StubScreenState();
}

class _StubScreenState extends State<StubScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSearchVisible = false;
  bool _isImmersiveMode = false;

  Future<void> _showJumpToPageDialog(
    BuildContext context,
    GlassThemePalette palette,
    PdfReaderController pdfController,
  ) async {
    final TextEditingController pageInputController = TextEditingController(
      text: pdfController.currentPageNumber.toString(),
    );
    final int totalPages = pdfController.totalPagesCount;

    await showDialog<void>(
      context: context,
      barrierColor: Colors.black.withAlpha(115),
      builder: (BuildContext dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.symmetric(horizontal: 28),
            child: GlassContainer(
              palette: palette,
              borderRadius: BorderRadius.circular(24),
              padding: const EdgeInsets.all(20),
              blurSigma: 24,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.pin_rounded,
                        color: palette.accent,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'رفتن به صفحه',
                        style: TextStyle(
                          color: palette.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    totalPages > 0
                        ? 'شماره صفحه مورد نظر را بین ۱ تا $totalPages وارد کنید:'
                        : 'شماره صفحه مورد نظر را وارد کنید:',
                    style: TextStyle(
                      color: palette.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: pageInputController,
                    keyboardType: TextInputType.number,
                    autofocus: true,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: palette.textPrimary.withAlpha(14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: palette.glassBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: palette.glassBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: palette.accent,
                          width: 1.5,
                        ),
                      ),
                    ),
                    onSubmitted: (_) => _submitJumpPage(
                      dialogContext,
                      pageInputController.text,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          style: TextButton.styleFrom(
                            foregroundColor: palette.textSecondary,
                            padding: const EdgeInsets.symmetric(vertical: 11),
                          ),
                          child: const Text('انصراف'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _submitJumpPage(
                            dialogContext,
                            pageInputController.text,
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: palette.accent,
                            foregroundColor: palette.accentForeground,
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          child: const Text(
                            'برو به صفحه',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    pageInputController.dispose();
  }

  void _submitJumpPage(BuildContext dialogContext, String rawValue) {
    final int? parsed = int.tryParse(rawValue.trim());
    if (parsed != null && parsed >= 1) {
      context.read<PdfReaderController>().jumpToPage(
            parsed,
            reason: 'User entered page $parsed in Jump-to-Page Glass Dialog',
          );
      Navigator.of(dialogContext).pop();
    }
  }

  Future<void> _toggleCurrentPageBookmark(
    PdfReaderController pdfController,
    BookmarkService bookmarkService,
  ) async {
    final LessonModel? lesson = pdfController.activeLesson;
    final String bookTitle =
        pdfController.getBookTitle(pdfController.loadedBookPath);
    final String defaultTitle = lesson != null
        ? '$bookTitle — ${lesson.title} (صفحه ${pdfController.currentPageNumber})'
        : '$bookTitle — صفحه ${pdfController.currentPageNumber}';

    final bool added = await bookmarkService.toggleBookmarkForPage(
      bookPath: pdfController.loadedBookPath,
      pageNumber: pdfController.currentPageNumber,
      lessonId: lesson?.id,
      defaultTitle: defaultTitle,
      reason: 'User tapped Bookmark button in Glass Top Bar',
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Text(
            added
                ? 'صفحه ${pdfController.currentPageNumber} به نشان‌شده‌ها اضافه شد.'
                : 'صفحه ${pdfController.currentPageNumber} از نشان‌شده‌ها حذف شد.',
            textDirection: TextDirection.rtl,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final PdfReaderController pdfController =
        context.watch<PdfReaderController>();
    final BookmarkService bookmarkService = context.watch<BookmarkService>();
    final ThemeController themeController = context.watch<ThemeController>();

    final GlassThemePalette palette =
        GlassThemePalette.of(themeController.themeMode);
    final LessonModel? activeLesson = pdfController.activeLesson;
    final bool isBookmarked = bookmarkService.isPageBookmarked(
      pdfController.loadedBookPath,
      pdfController.currentPageNumber,
    );
    final bool showSearchBar =
        _isSearchVisible || pdfController.searchQuery.isNotEmpty;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Colors.transparent,
        drawer: ReaderGlassDrawer(palette: palette),
        body: GlassAmbientBackdrop(
          palette: palette,
          child: SafeArea(
            child: Stack(
              children: <Widget>[
                // 1. Main Full-Height PDF Reading Canvas
                AnimatedPadding(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  padding: _isImmersiveMode
                      ? const EdgeInsets.all(6)
                      : EdgeInsets.fromLTRB(
                          12,
                          showSearchBar ? 150 : 80,
                          12,
                          84,
                        ),
                  child: _buildPdfViewport(
                    pdfController: pdfController,
                    themeController: themeController,
                    palette: palette,
                  ),
                ),

                // 2. Floating Glass Top Bar
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  top: _isImmersiveMode ? -110 : 10,
                  left: 12,
                  right: 12,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _isImmersiveMode ? 0 : 1,
                    child: IgnorePointer(
                      ignoring: _isImmersiveMode,
                      child: _buildGlassTopBar(
                        context: context,
                        pdfController: pdfController,
                        bookmarkService: bookmarkService,
                        themeController: themeController,
                        activeLesson: activeLesson,
                        isBookmarked: isBookmarked,
                        palette: palette,
                      ),
                    ),
                  ),
                ),

                // 3. Floating Glass Search Bar (when active)
                if (!_isImmersiveMode && showSearchBar)
                  Positioned(
                    top: 78,
                    left: 12,
                    right: 12,
                    child: ReaderSearchBar(
                      palette: palette,
                      onClose: () => setState(() => _isSearchVisible = false),
                    ),
                  ),

                // 4. Floating Glass Bottom Control Dock
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  bottom: _isImmersiveMode ? -110 : 12,
                  left: 12,
                  right: 12,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _isImmersiveMode ? 0 : 1,
                    child: IgnorePointer(
                      ignoring: _isImmersiveMode,
                      child: _buildGlassBottomDock(
                        context: context,
                        pdfController: pdfController,
                        palette: palette,
                      ),
                    ),
                  ),
                ),

                // 5. Restore Chrome Floating Glass Pill (when in Focus / Immersive Mode)
                if (_isImmersiveMode)
                  Positioned(
                    bottom: 16,
                    left: 16,
                    child: GlassContainer(
                      palette: palette,
                      borderRadius: BorderRadius.circular(18),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      blurSigma: 20,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            pdfController.totalPagesCount > 0
                                ? '${pdfController.currentPageNumber} / ${pdfController.totalPagesCount}'
                                : 'صفحه ${pdfController.currentPageNumber}',
                            style: TextStyle(
                              color: palette.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          GlassIconButton(
                            icon: Icons.fullscreen_exit_rounded,
                            tooltip: 'نمایش نوار ابزار',
                            onPressed: () =>
                                setState(() => _isImmersiveMode = false),
                            palette: palette,
                            isActive: true,
                            size: 32,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassTopBar({
    required BuildContext context,
    required PdfReaderController pdfController,
    required BookmarkService bookmarkService,
    required ThemeController themeController,
    required LessonModel? activeLesson,
    required bool isBookmarked,
    required GlassThemePalette palette,
  }) {
    final String bookTitle =
        pdfController.getBookTitle(pdfController.loadedBookPath);
    final List<String> books = pdfController.availableBooks;
    final bool isWideScreen = MediaQuery.of(context).size.width >= 640;

    return GlassContainer(
      palette: palette,
      borderRadius: BorderRadius.circular(20),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      blurSigma: 22,
      child: Row(
        children: <Widget>[
          // Drawer Menu Button
          GlassIconButton(
            icon: Icons.menu_rounded,
            tooltip: 'فهرست کتاب‌ها و درس‌ها',
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            palette: palette,
          ),
          const SizedBox(width: 10),

          // Active Lesson & Book Title
          Expanded(
            child: GestureDetector(
              onTap: () => _scaffoldKey.currentState?.openDrawer(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    activeLesson != null ? activeLesson.title : bookTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    activeLesson != null
                        ? '$bookTitle · ${activeLesson.pageRangeLabel}'
                        : bookTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: palette.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Quick Book 1 / Book 2 Switcher on Tablet / Desktop widths
          if (isWideScreen && books.length >= 2) ...<Widget>[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: palette.textPrimary.withAlpha(14),
                border: Border.all(
                  color: palette.glassBorder.withAlpha(110),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: books.map((String bookPath) {
                  final bool isSelected =
                      pdfController.loadedBookPath == bookPath;
                  final String label = pdfController.getBookTitle(bookPath);
                  return GestureDetector(
                    onTap: () => context.read<PdfReaderController>().switchBook(
                          bookPath,
                          reason:
                              'User switched to "$label" from Glass Top Bar',
                        ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(9),
                        color:
                            isSelected ? palette.accent : Colors.transparent,
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? palette.accentForeground
                              : palette.textSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          const SizedBox(width: 6),

          // Search Button
          GlassIconButton(
            icon: Icons.search_rounded,
            tooltip: 'جستجو در متن PDF',
            isActive: _isSearchVisible || pdfController.searchQuery.isNotEmpty,
            palette: palette,
            onPressed: () {
              setState(() {
                _isSearchVisible = !_isSearchVisible;
              });
              if (!_isSearchVisible && pdfController.searchQuery.isNotEmpty) {
                context.read<PdfReaderController>().clearSearch(
                      reason: 'User toggled off search from Glass Top Bar',
                    );
              }
            },
          ),
          const SizedBox(width: 6),

          // Bookmark Toggle Button
          GlassIconButton(
            icon: isBookmarked
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
            tooltip: isBookmarked ? 'حذف نشان صفحه' : 'نشان‌گذاری صفحه فعلی',
            isActive: isBookmarked,
            activeColor: palette.bookmarkActive,
            palette: palette,
            onPressed: () =>
                _toggleCurrentPageBookmark(pdfController, bookmarkService),
          ),
          const SizedBox(width: 6),

          // Theme Mode Cycle Button (Light -> Dark -> Sepia)
          GlassIconButton(
            icon: _themeIcon(themeController.themeMode),
            tooltip: 'تغییر حالت مطالعه (${themeController.themeLabel})',
            palette: palette,
            onPressed: () => context.read<ThemeController>().cycleThemeMode(
                  reason: 'User cycled reading theme from Glass Top Bar',
                ),
          ),
        ],
      ),
    );
  }

  IconData _themeIcon(ReadingThemeMode mode) {
    switch (mode) {
      case ReadingThemeMode.light:
        return Icons.wb_sunny_rounded;
      case ReadingThemeMode.sepia:
        return Icons.auto_awesome_rounded;
      case ReadingThemeMode.dark:
        return Icons.nightlight_round;
    }
  }

  Widget _buildPdfViewport({
    required PdfReaderController pdfController,
    required ThemeController themeController,
    required GlassThemePalette palette,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: palette.glassBorder.withAlpha(140),
          width: 1.1,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: palette.glassShadow,
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            ColorFiltered(
              colorFilter: themeController.pdfReadingColorFilter,
              child: KeyedSubtree(
                key: ValueKey<String>(pdfController.loadedBookPath),
                child: SfPdfViewer.asset(
                  pdfController.loadedBookPath,
                  controller: pdfController.pdfViewerController,
                  onDocumentLoaded: pdfController.onPdfDocumentLoaded,
                  onDocumentLoadFailed: pdfController.onPdfDocumentLoadFailed,
                  onPageChanged: pdfController.onPdfPageChanged,
                  canShowScrollHead: true,
                  canShowScrollStatus: true,
                ),
              ),
            ),

            // Loading Glass Overlay
            if (pdfController.isLoading)
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Center(
                  child: GlassContainer(
                    palette: palette,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 18,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        CircularProgressIndicator(color: palette.accent),
                        const SizedBox(height: 12),
                        Text(
                          'در حال آماده‌سازی کتاب...',
                          style: TextStyle(
                            color: palette.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Error Glass Overlay
            if (pdfController.errorMessage != null)
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: GlassContainer(
                      palette: palette,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            Icons.error_outline_rounded,
                            color: Colors.redAccent,
                            size: 38,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'خطا در بارگذاری فایل PDF',
                            style: TextStyle(
                              color: palette.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            pdfController.errorMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: palette.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: () {
                              context.read<PdfReaderController>().initialize(
                                    reason:
                                        'User tapped Retry button in Error Overlay',
                                  );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: palette.accent,
                              foregroundColor: palette.accentForeground,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('تلاش مجدد'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassBottomDock({
    required BuildContext context,
    required PdfReaderController pdfController,
    required GlassThemePalette palette,
  }) {
    final int zoomPercent = (pdfController.zoomLevel * 100).round();

    return GlassContainer(
      palette: palette,
      borderRadius: BorderRadius.circular(22),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      blurSigma: 22,
      child: Row(
        children: <Widget>[
          // Previous Page Button
          GlassIconButton(
            icon: Icons.chevron_right_rounded,
            tooltip: 'صفحه قبل',
            palette: palette,
            onPressed: pdfController.hasPreviousPage
                ? () => context.read<PdfReaderController>().previousPage(
                      reason: 'User tapped Previous Page in Glass Bottom Dock',
                    )
                : null,
          ),
          const SizedBox(width: 6),

          // Tappable Page Indicator -> Opens Jump-to-Page Glass Dialog
          Expanded(
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _showJumpToPageDialog(
                    context,
                    palette,
                    pdfController,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: palette.textPrimary.withAlpha(14),
                      border: Border.all(
                        color: palette.glassBorder.withAlpha(110),
                      ),
                    ),
                    child: Text(
                      pdfController.totalPagesCount > 0
                          ? 'صفحه ${pdfController.currentPageNumber} از ${pdfController.totalPagesCount}'
                          : 'صفحه ${pdfController.currentPageNumber}',
                      style: TextStyle(
                        color: palette.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 6),

          // Next Page Button
          GlassIconButton(
            icon: Icons.chevron_left_rounded,
            tooltip: 'صفحه بعد',
            palette: palette,
            onPressed: pdfController.hasNextPage
                ? () => context.read<PdfReaderController>().nextPage(
                      reason: 'User tapped Next Page in Glass Bottom Dock',
                    )
                : null,
          ),

          Container(
            width: 1,
            height: 24,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            color: palette.glassBorder.withAlpha(110),
          ),

          // Zoom Controls (- / 100% / +)
          GlassIconButton(
            icon: Icons.remove_rounded,
            tooltip: 'کوچک‌نمایی',
            palette: palette,
            size: 34,
            onPressed: pdfController.zoomLevel > 1.0
                ? () => context.read<PdfReaderController>().zoomOut(
                      reason: 'User tapped Zoom Out in Glass Bottom Dock',
                    )
                : null,
          ),
          GestureDetector(
            onTap: () => context.read<PdfReaderController>().resetZoom(
                  reason: 'User tapped Zoom % to reset zoom to 100%',
                ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                '$zoomPercent%',
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          GlassIconButton(
            icon: Icons.add_rounded,
            tooltip: 'بزرگ‌نمایی',
            palette: palette,
            size: 34,
            onPressed: pdfController.zoomLevel < 3.0
                ? () => context.read<PdfReaderController>().zoomIn(
                      reason: 'User tapped Zoom In in Glass Bottom Dock',
                    )
                : null,
          ),

          const SizedBox(width: 6),

          // Fullscreen / Immersive Focus Reading Mode Toggle
          GlassIconButton(
            icon: Icons.fullscreen_rounded,
            tooltip: 'حالت مطالعه تمام‌صفحه',
            palette: palette,
            size: 34,
            onPressed: () => setState(() => _isImmersiveMode = true),
          ),
        ],
      ),
    );
  }
}
