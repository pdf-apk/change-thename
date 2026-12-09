// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Presentation / UI Layer ONLY (`lib/presentation/`).
// High-Performance Offline PDF Reader Screen connected to `PdfReaderController`,
// `BookmarkService`, and `ThemeController` via isolated Selectors & RepaintBoundary
// so scrolling & zooming stay locked at 60/120fps with zero GPU blur lag.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../core/constants/app_constants.dart';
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
              enableBlur: true,
              blurSigma: 10,
              borderRadius: BorderRadius.circular(24),
              padding: const EdgeInsets.all(20),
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
            reason: 'User entered page $parsed in Jump-to-Page Dialog',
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
      reason: 'User tapped Bookmark button in Reader Top Bar',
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

  void _handleExitToHome() {
    context.read<PdfReaderController>().detachReaderSession();
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ReadingThemeMode themeMode = context.select<ThemeController, ReadingThemeMode>(
      (ThemeController c) => c.themeMode,
    );
    final GlassThemePalette palette = GlassThemePalette.of(themeMode);

    return PopScope(
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (didPop) {
          context.read<PdfReaderController>().detachReaderSession();
        }
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          key: _scaffoldKey,
          backgroundColor: Colors.transparent,
          drawer: ReaderGlassDrawer(
            palette: palette,
            onReturnHome: _handleExitToHome,
          ),
          body: GlassAmbientBackdrop(
            palette: palette,
            child: SafeArea(
              child: Stack(
                children: <Widget>[
                  Column(
                    children: <Widget>[
                      // 1. Lightweight Top Frosted Bar (hidden cleanly in fullscreen)
                      if (!_isImmersiveMode)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
                          child: _ReaderTopBar(
                            palette: palette,
                            isSearchVisible: _isSearchVisible,
                            onOpenDrawer: () =>
                                _scaffoldKey.currentState?.openDrawer(),
                            onBackHome: _handleExitToHome,
                            onToggleSearch: () {
                              setState(() {
                                _isSearchVisible = !_isSearchVisible;
                              });
                              if (!_isSearchVisible) {
                                context.read<PdfReaderController>().clearSearch(
                                      reason:
                                          'User toggled off search from Top Bar',
                                    );
                              }
                            },
                            onToggleBookmark: () {
                              _toggleCurrentPageBookmark(
                                context.read<PdfReaderController>(),
                                context.read<BookmarkService>(),
                              );
                            },
                          ),
                        ),

                      // 2. Optional Search Bar (non-overlapping for zero GPU blur stall)
                      if (!_isImmersiveMode && _isSearchVisible)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 0, 10, 6),
                          child: ReaderSearchBar(
                            palette: palette,
                            onClose: () =>
                                setState(() => _isSearchVisible = false),
                          ),
                        ),

                      // 3. Isolated Zero-Lag PDF Viewport
                      Expanded(
                        child: Padding(
                          padding: _isImmersiveMode
                              ? const EdgeInsets.all(4)
                              : const EdgeInsets.symmetric(horizontal: 10),
                          child: _IsolatedPdfViewport(palette: palette),
                        ),
                      ),

                      // 4. Lightweight Bottom Frosted Dock
                      if (!_isImmersiveMode)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
                          child: _ReaderBottomDock(
                            palette: palette,
                            onTapPageJump: () => _showJumpToPageDialog(
                              context,
                              palette,
                              context.read<PdfReaderController>(),
                            ),
                            onEnterFullscreen: () =>
                                setState(() => _isImmersiveMode = true),
                          ),
                        ),
                    ],
                  ),

                  // 5. Minimal Fullscreen Exit Pill
                  if (_isImmersiveMode)
                    Positioned(
                      bottom: 14,
                      left: 14,
                      child: Consumer<PdfReaderController>(
                        builder: (_, PdfReaderController pdfController, __) {
                          return GlassContainer(
                            palette: palette,
                            borderRadius: BorderRadius.circular(16),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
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
                                  tooltip: 'خروج از تمام‌صفحه',
                                  onPressed: () => setState(
                                    () => _isImmersiveMode = false,
                                  ),
                                  palette: palette,
                                  isActive: true,
                                  size: 32,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Completely isolated PDF viewer subtree wrapped in `RepaintBoundary`.
/// Defers mounting `SfPdfViewer` until the route transition settles (~260ms)
/// so page navigation stays locked at 60/120fps, with a smooth animated loader.
class _IsolatedPdfViewport extends StatefulWidget {
  final GlassThemePalette palette;

  const _IsolatedPdfViewport({required this.palette});

  @override
  State<_IsolatedPdfViewport> createState() => _IsolatedPdfViewportState();
}

class _IsolatedPdfViewportState extends State<_IsolatedPdfViewport> {
  bool _isTransitionSettled = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 260), () {
      if (mounted) {
        setState(() => _isTransitionSettled = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final String loadedBookPath = context.select<PdfReaderController, String>(
      (PdfReaderController c) => c.loadedBookPath,
    );
    final bool isLoading = context.select<PdfReaderController, bool>(
      (PdfReaderController c) => c.isLoading,
    );
    final String? errorMessage = context.select<PdfReaderController, String?>(
      (PdfReaderController c) => c.errorMessage,
    );
    final ReadingThemeMode themeMode =
        context.select<ThemeController, ReadingThemeMode>(
      (ThemeController c) => c.themeMode,
    );

    final PdfReaderController pdfController =
        context.read<PdfReaderController>();
    final ThemeController themeController = context.read<ThemeController>();
    final GlassThemePalette palette = widget.palette;
    final String bookTitle = pdfController.getBookTitle(loadedBookPath);

    Widget? viewer;
    if (_isTransitionSettled) {
      viewer = KeyedSubtree(
        key: ValueKey<String>(loadedBookPath),
        child: SfPdfViewer.asset(
          loadedBookPath,
          controller: pdfController.pdfViewerController,
          onDocumentLoaded: pdfController.onPdfDocumentLoaded,
          onDocumentLoadFailed: pdfController.onPdfDocumentLoadFailed,
          onPageChanged: pdfController.onPdfPageChanged,
          canShowScrollHead: true,
          canShowScrollStatus: false,
          pageSpacing: 6,
        ),
      );

      // Avoid GPU offscreen saveLayer in Light mode for locked 60/120fps scrolling.
      if (themeMode != ReadingThemeMode.light) {
        viewer = ColorFiltered(
          colorFilter: themeController.pdfReadingColorFilter,
          child: viewer,
        );
      }
    }

    final bool showLoader =
        (!_isTransitionSettled || isLoading) && errorMessage == null;

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: palette.glassBorder.withAlpha(140),
            width: 1.0,
          ),
          color: themeMode == ReadingThemeMode.dark
              ? const Color(0xFF0A1418)
              : Colors.white,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              if (viewer != null) viewer,
              IgnorePointer(
                ignoring: !showLoader,
                child: AnimatedOpacity(
                  opacity: showLoader ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOut,
                  child: _PrettyPdfLoadingOverlay(
                    palette: palette,
                    bookTitle: bookTitle,
                  ),
                ),
              ),
              if (errorMessage != null)
                ColoredBox(
                  color: palette.glassFillStart.withAlpha(235),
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
                              errorMessage,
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
                                          'User tapped Retry in Error Overlay',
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
      ),
    );
  }
}

class _PrettyPdfLoadingOverlay extends StatefulWidget {
  final GlassThemePalette palette;
  final String bookTitle;

  const _PrettyPdfLoadingOverlay({
    required this.palette,
    required this.bookTitle,
  });

  @override
  State<_PrettyPdfLoadingOverlay> createState() =>
      _PrettyPdfLoadingOverlayState();
}

class _PrettyPdfLoadingOverlayState extends State<_PrettyPdfLoadingOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _scaleAnim = Tween<double>(begin: 0.94, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GlassThemePalette palette = widget.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[
            palette.glassFillStart.withAlpha(248),
            palette.glassFillEnd.withAlpha(244),
          ],
        ),
      ),
      child: Center(
        child: GlassContainer(
          palette: palette,
          borderRadius: BorderRadius.circular(24),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: SizedBox(
            width: 210,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ScaleTransition(
                  scale: _scaleAnim,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: palette.accent.withAlpha(45),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.asset(
                        AppConstants.appIconAssetPath,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.bookTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'در حال آماده‌سازی صفحات...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    minHeight: 4.5,
                    backgroundColor: palette.textPrimary.withAlpha(18),
                    valueColor: AlwaysStoppedAnimation<Color>(palette.accent),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReaderTopBar extends StatelessWidget {
  final GlassThemePalette palette;
  final bool isSearchVisible;
  final VoidCallback onOpenDrawer;
  final VoidCallback onBackHome;
  final VoidCallback onToggleSearch;
  final VoidCallback onToggleBookmark;

  const _ReaderTopBar({
    required this.palette,
    required this.isSearchVisible,
    required this.onOpenDrawer,
    required this.onBackHome,
    required this.onToggleSearch,
    required this.onToggleBookmark,
  });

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

  @override
  Widget build(BuildContext context) {
    final PdfReaderController pdfController =
        context.watch<PdfReaderController>();
    final BookmarkService bookmarkService = context.watch<BookmarkService>();
    final ThemeController themeController = context.watch<ThemeController>();

    final LessonModel? activeLesson = pdfController.activeLesson;
    final String bookTitle =
        pdfController.getBookTitle(pdfController.loadedBookPath);
    final bool isBookmarked = bookmarkService.isPageBookmarked(
      pdfController.loadedBookPath,
      pdfController.currentPageNumber,
    );

    return GlassContainer(
      palette: palette,
      borderRadius: BorderRadius.circular(18),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      child: Row(
        children: <Widget>[
          GlassIconButton(
            icon: Icons.arrow_forward_rounded,
            tooltip: 'بازگشت به صفحه اصلی',
            onPressed: onBackHome,
            palette: palette,
            size: 36,
          ),
          const SizedBox(width: 6),
          GlassIconButton(
            icon: Icons.menu_rounded,
            tooltip: 'فهرست درس‌ها',
            onPressed: onOpenDrawer,
            palette: palette,
            size: 36,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onTap: onOpenDrawer,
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
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    activeLesson != null
                        ? '$bookTitle · ${activeLesson.pageRangeLabel}'
                        : bookTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: palette.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          GlassIconButton(
            icon: Icons.search_rounded,
            tooltip: 'جستجو در متن',
            isActive: isSearchVisible || pdfController.searchQuery.isNotEmpty,
            palette: palette,
            size: 36,
            onPressed: onToggleSearch,
          ),
          const SizedBox(width: 5),
          GlassIconButton(
            icon: isBookmarked
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
            tooltip: isBookmarked ? 'حذف نشان صفحه' : 'نشان‌گذاری صفحه',
            isActive: isBookmarked,
            activeColor: palette.bookmarkActive,
            palette: palette,
            size: 36,
            onPressed: onToggleBookmark,
          ),
          const SizedBox(width: 5),
          GlassIconButton(
            icon: _themeIcon(themeController.themeMode),
            tooltip: 'تغییر حالت مطالعه (${themeController.themeLabel})',
            palette: palette,
            size: 36,
            onPressed: () => context.read<ThemeController>().cycleThemeMode(
                  reason: 'User cycled theme from Reader Top Bar',
                ),
          ),
        ],
      ),
    );
  }
}

class _ReaderBottomDock extends StatelessWidget {
  final GlassThemePalette palette;
  final VoidCallback onTapPageJump;
  final VoidCallback onEnterFullscreen;

  const _ReaderBottomDock({
    required this.palette,
    required this.onTapPageJump,
    required this.onEnterFullscreen,
  });

  @override
  Widget build(BuildContext context) {
    final PdfReaderController pdfController =
        context.watch<PdfReaderController>();
    final int zoomPercent = (pdfController.zoomLevel * 100).round();

    return GlassContainer(
      palette: palette,
      borderRadius: BorderRadius.circular(18),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      child: Row(
        children: <Widget>[
          GlassIconButton(
            icon: Icons.chevron_right_rounded,
            tooltip: 'صفحه قبل',
            palette: palette,
            size: 36,
            onPressed: pdfController.hasPreviousPage
                ? () => context.read<PdfReaderController>().previousPage(
                      reason: 'User tapped Previous Page in Bottom Dock',
                    )
                : null,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(11),
                  onTap: onTapPageJump,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11),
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
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          GlassIconButton(
            icon: Icons.chevron_left_rounded,
            tooltip: 'صفحه بعد',
            palette: palette,
            size: 36,
            onPressed: pdfController.hasNextPage
                ? () => context.read<PdfReaderController>().nextPage(
                      reason: 'User tapped Next Page in Bottom Dock',
                    )
                : null,
          ),
          Container(
            width: 1,
            height: 22,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            color: palette.glassBorder.withAlpha(110),
          ),
          GlassIconButton(
            icon: Icons.remove_rounded,
            tooltip: 'کوچک‌نمایی',
            palette: palette,
            size: 32,
            onPressed: pdfController.zoomLevel > 1.0
                ? () => context.read<PdfReaderController>().zoomOut(
                      reason: 'User tapped Zoom Out in Bottom Dock',
                    )
                : null,
          ),
          GestureDetector(
            onTap: () => context.read<PdfReaderController>().resetZoom(
                  reason: 'User tapped Zoom % to reset',
                ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Text(
                '$zoomPercent%',
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          GlassIconButton(
            icon: Icons.add_rounded,
            tooltip: 'بزرگ‌نمایی',
            palette: palette,
            size: 32,
            onPressed: pdfController.zoomLevel < 3.0
                ? () => context.read<PdfReaderController>().zoomIn(
                      reason: 'User tapped Zoom In in Bottom Dock',
                    )
                : null,
          ),
          const SizedBox(width: 5),
          GlassIconButton(
            icon: Icons.fullscreen_rounded,
            tooltip: 'حالت تمام‌صفحه',
            palette: palette,
            size: 32,
            onPressed: onEnterFullscreen,
          ),
        ],
      ),
    );
  }
}
