// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Presentation / UI Layer ONLY (`lib/presentation/`).
// Fast, zero-preload Home / Library Landing Screen for «تفسیر آیات دهم».
// Does NOT mount `SfPdfViewer` until the user explicitly opens a book or lesson.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_constants.dart';
import '../data/models/bookmark_model.dart';
import '../data/models/lesson_model.dart';
import '../data/services/bookmark_service.dart';
import '../logic/controllers/pdf_reader_controller.dart';
import '../logic/controllers/theme_controller.dart';
import 'stub_screen.dart';
import 'widgets/glass_container.dart';
import 'widgets/update_check_dialog.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _openReader(
    BuildContext context, {
    LessonModel? lesson,
    String? bookPath,
    int? targetPage,
    required String reason,
  }) async {
    final PdfReaderController pdfController =
        context.read<PdfReaderController>();

    await pdfController.prepareToOpen(
      lesson: lesson,
      bookPath: bookPath,
      targetPage: targetPage,
      reason: reason,
    );

    if (!context.mounted) return;
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 240),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (_, __, ___) => const StubScreen(),
        transitionsBuilder: (_, Animation<double> animation, __, Widget child) {
          final CurvedAnimation curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.025),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  void _showLessonsSheet(
    BuildContext context,
    GlassThemePalette palette,
    String bookPath,
    String bookTitle,
    List<LessonModel> lessons,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: DraggableScrollableSheet(
            initialChildSize: 0.68,
            minChildSize: 0.45,
            maxChildSize: 0.9,
            expand: false,
            builder: (_, ScrollController scrollController) {
              return Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: <Color>[
                      palette.glassFillStart.withAlpha(248),
                      palette.glassFillEnd.withAlpha(244),
                    ],
                  ),
                  border: Border(
                    top: BorderSide(color: palette.glassBorder, width: 1.2),
                  ),
                ),
                child: Column(
                  children: <Widget>[
                    const SizedBox(height: 10),
                    Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: palette.textSecondary.withAlpha(90),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: palette.accent.withAlpha(30),
                            ),
                            child: Icon(
                              Icons.menu_book_rounded,
                              color: palette.accent,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'فهرست درس‌های $bookTitle',
                                  style: TextStyle(
                                    color: palette.textPrimary,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'برای مطالعه مستقیم روی هر بخش ضربه بزنید',
                                  style: TextStyle(
                                    color: palette.textSecondary,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GlassIconButton(
                            icon: Icons.close_rounded,
                            tooltip: 'بستن',
                            palette: palette,
                            size: 34,
                            onPressed: () => Navigator.of(sheetContext).pop(),
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      height: 1,
                      color: palette.glassBorder.withAlpha(140),
                    ),
                    Expanded(
                      child: ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        itemCount: lessons.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, int index) {
                          final LessonModel lesson = lessons[index];
                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () {
                                Navigator.of(sheetContext).pop();
                                _openReader(
                                  context,
                                  lesson: lesson,
                                  reason:
                                      'User picked lesson "${lesson.id}" from HomeScreen bottom sheet',
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  color: palette.textPrimary.withAlpha(10),
                                  border: Border.all(
                                    color: palette.glassBorder.withAlpha(120),
                                  ),
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Container(
                                      width: 34,
                                      height: 34,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: index == 0
                                            ? palette.accentSecondary
                                                .withAlpha(38)
                                            : palette.accent.withAlpha(32),
                                      ),
                                      child: index == 0
                                          ? Icon(
                                              Icons.auto_stories_rounded,
                                              size: 17,
                                              color: palette.accentSecondary,
                                            )
                                          : Text(
                                              '$index',
                                              style: TextStyle(
                                                color: palette.accent,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            lesson.title,
                                            style: TextStyle(
                                              color: palette.textPrimary,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            lesson.pageRangeLabel,
                                            style: TextStyle(
                                              color: palette.textSecondary,
                                              fontSize: 11.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_left_rounded,
                                      color: palette.textSecondary
                                          .withAlpha(150),
                                    ),
                                  ],
                                ),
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
          ),
        );
      },
    );
  }

  void _showBookmarksSheet(
    BuildContext context,
    GlassThemePalette palette,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Consumer2<BookmarkService, PdfReaderController>(
            builder: (_, BookmarkService bookmarkService,
                PdfReaderController pdfController, __) {
              final List<BookmarkModel> bookmarks = bookmarkService.bookmarks;
              return Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.72,
                ),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: <Color>[
                      palette.glassFillStart.withAlpha(248),
                      palette.glassFillEnd.withAlpha(244),
                    ],
                  ),
                  border: Border(
                    top: BorderSide(color: palette.glassBorder, width: 1.2),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const SizedBox(height: 10),
                    Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: palette.textSecondary.withAlpha(90),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.bookmarks_rounded,
                            color: palette.bookmarkActive,
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'صفحات نشان‌شده (${bookmarks.length})',
                              style: TextStyle(
                                color: palette.textPrimary,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          GlassIconButton(
                            icon: Icons.close_rounded,
                            tooltip: 'بستن',
                            palette: palette,
                            size: 34,
                            onPressed: () => Navigator.of(sheetContext).pop(),
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      height: 1,
                      color: palette.glassBorder.withAlpha(140),
                    ),
                    if (bookmarks.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 42,
                        ),
                        child: Column(
                          children: <Widget>[
                            Icon(
                              Icons.bookmark_border_rounded,
                              size: 42,
                              color: palette.textSecondary.withAlpha(130),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'هنوز صفحه‌ای نشان‌گذاری نکرده‌اید',
                              style: TextStyle(
                                color: palette.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'داخل هر کتاب، با زدن آیکون نشان می‌توانید صفحات مهم را ذخیره کنید.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: palette.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                          itemCount: bookmarks.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, int index) {
                            final BookmarkModel bm = bookmarks[index];
                            final String bookTitle =
                                pdfController.getBookTitle(bm.bookPath);
                            return Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  Navigator.of(sheetContext).pop();
                                  _openReader(
                                    context,
                                    bookPath: bm.bookPath,
                                    targetPage: bm.pageNumber,
                                    reason:
                                        'User opened bookmark "${bm.id}" from HomeScreen',
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color: palette.textPrimary.withAlpha(10),
                                    border: Border.all(
                                      color:
                                          palette.glassBorder.withAlpha(120),
                                    ),
                                  ),
                                  child: Row(
                                    children: <Widget>[
                                      Icon(
                                        Icons.bookmark_rounded,
                                        color: palette.bookmarkActive,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              bm.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: palette.textPrimary,
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            Text(
                                              '$bookTitle · صفحه ${bm.pageNumber}',
                                              style: TextStyle(
                                                color: palette.textSecondary,
                                                fontSize: 11.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'حذف نشان',
                                        icon: Icon(
                                          Icons.delete_outline_rounded,
                                          color:
                                              Colors.redAccent.withAlpha(200),
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          bookmarkService.removeBookmark(
                                            bm.id,
                                            reason:
                                                'User deleted bookmark from HomeScreen',
                                          );
                                        },
                                      ),
                                    ],
                                  ),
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
          ),
        );
      },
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

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = context.watch<ThemeController>();
    final PdfReaderController pdfController =
        context.watch<PdfReaderController>();
    final BookmarkService bookmarkService = context.watch<BookmarkService>();

    final GlassThemePalette palette =
        GlassThemePalette.of(themeController.themeMode);

    final List<LessonModel> book1Lessons =
        pdfController.lessonsForBook(AppConstants.defaultBook1Path);
    final List<LessonModel> book2Lessons =
        pdfController.lessonsForBook(AppConstants.defaultBook2Path);

    final String book1Title =
        pdfController.getBookTitle(AppConstants.defaultBook1Path);
    final String book2Title =
        pdfController.getBookTitle(AppConstants.defaultBook2Path);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: GlassAmbientBackdrop(
          palette: palette,
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
              physics: const BouncingScrollPhysics(),
              children: <Widget>[
                // 1. Top App Header
                Row(
                  children: <Widget>[
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const <BoxShadow>[
                          BoxShadow(
                            color: Color(0x28064E3B),
                            blurRadius: 12,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          AppConstants.appIconAssetPath,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            AppConstants.appDisplayName,
                            style: TextStyle(
                              color: palette.textPrimary,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppConstants.appSubtitle,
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
                    GlassIconButton(
                      icon: _themeIcon(themeController.themeMode),
                      tooltip: 'تغییر تم (${themeController.themeLabel})',
                      palette: palette,
                      onPressed: () =>
                          context.read<ThemeController>().cycleThemeMode(
                                reason: 'User cycled theme from HomeScreen',
                              ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // 2. Continue Reading Card (only shown if user has opened a book before)
                if (pdfController.hasSavedSession) ...<Widget>[
                  _buildContinueReadingCard(
                    context: context,
                    palette: palette,
                    pdfController: pdfController,
                  ),
                  const SizedBox(height: 18),
                ],

                // 3. Section Title: Books
                Padding(
                  padding: const EdgeInsets.only(right: 4, bottom: 10),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.library_books_rounded,
                        size: 18,
                        color: palette.accent,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'انتخاب کتاب برای مطالعه',
                        style: TextStyle(
                          color: palette.textPrimary,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),

                // 4. Book 1 Card: Experimental & Math
                _buildBookCard(
                  context: context,
                  palette: palette,
                  title: book1Title,
                  subtitle: 'تفسیر آیات قرآنی دروس ۱ تا ۷ · ۴۰ صفحه',
                  badgeLabel: '۷ درس',
                  accentGradient: const <Color>[
                    Color(0xFF047857),
                    Color(0xFF065F46),
                  ],
                  icon: Icons.science_rounded,
                  bookPath: AppConstants.defaultBook1Path,
                  lessons: book1Lessons,
                ),

                const SizedBox(height: 14),

                // 5. Book 2 Card: Humanities
                _buildBookCard(
                  context: context,
                  palette: palette,
                  title: book2Title,
                  subtitle: 'تفسیر آیات قرآنی دروس ۱ تا ۸ · ۵۰ صفحه',
                  badgeLabel: '۸ درس',
                  accentGradient: const <Color>[
                    Color(0xFF0F766E),
                    Color(0xFF115E59),
                  ],
                  icon: Icons.menu_book_rounded,
                  bookPath: AppConstants.defaultBook2Path,
                  lessons: book2Lessons,
                ),

                const SizedBox(height: 18),

                // 6. Quick Utility Tiles (Bookmarks + Update Check)
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _buildQuickTile(
                        palette: palette,
                        icon: Icons.bookmarks_rounded,
                        iconColor: palette.bookmarkActive,
                        title: 'نشان‌شده‌ها',
                        subtitle: '${bookmarkService.bookmarks.length} صفحه ذخیره شده',
                        onTap: () => _showBookmarksSheet(context, palette),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickTile(
                        palette: palette,
                        icon: Icons.system_update_rounded,
                        iconColor: palette.accent,
                        title: 'بروزرسانی',
                        subtitle: 'بررسی نسخه جدید',
                        onTap: () => showAppUpdateDialog(context, palette),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // 7. Parham & Amir Styled Signature Badge
                CreatorsSignatureBadge(palette: palette),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContinueReadingCard({
    required BuildContext context,
    required GlassThemePalette palette,
    required PdfReaderController pdfController,
  }) {
    final String lastBookTitle =
        pdfController.getBookTitle(pdfController.loadedBookPath);
    final LessonModel? lastLesson = pdfController.activeLesson;

    return GlassContainer(
      palette: palette,
      borderRadius: BorderRadius.circular(22),
      padding: const EdgeInsets.all(14),
      borderColorOverride: palette.accent.withAlpha(120),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: palette.accent.withAlpha(30),
            ),
            child: Icon(
              Icons.history_edu_rounded,
              color: palette.accent,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'ادامه مطالعه قبلی',
                  style: TextStyle(
                    color: palette.accent,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  lastLesson != null
                      ? '$lastBookTitle · ${lastLesson.title}'
                      : lastBookTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'صفحه ${pdfController.currentPageNumber}',
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => _openReader(
              context,
              bookPath: pdfController.loadedBookPath,
              targetPage: pdfController.currentPageNumber,
              reason: 'User tapped Continue Reading on HomeScreen',
            ),
            style: FilledButton.styleFrom(
              backgroundColor: palette.accent,
              foregroundColor: palette.accentForeground,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            child: const Text(
              'ادامه',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookCard({
    required BuildContext context,
    required GlassThemePalette palette,
    required String title,
    required String subtitle,
    required String badgeLabel,
    required List<Color> accentGradient,
    required IconData icon,
    required String bookPath,
    required List<LessonModel> lessons,
  }) {
    return GlassContainer(
      palette: palette,
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: accentGradient,
                  ),
                  border: Border.all(
                    color: const Color(0x88FBBF24),
                    width: 1.0,
                  ),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFFFEF3C7),
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              color: palette.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            color: palette.accentSecondary.withAlpha(28),
                            border: Border.all(
                              color: palette.accentSecondary.withAlpha(90),
                            ),
                          ),
                          child: Text(
                            badgeLabel,
                            style: TextStyle(
                              color: palette.accentSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: palette.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                flex: 3,
                child: FilledButton.icon(
                  onPressed: () => _openReader(
                    context,
                    bookPath: bookPath,
                    targetPage: 1,
                    reason: 'User tapped Start Reading for "$title"',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: accentGradient.first,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.menu_book_rounded, size: 18),
                  label: const Text(
                    'شروع مطالعه',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  onPressed: () => _showLessonsSheet(
                    context,
                    palette,
                    bookPath,
                    title,
                    lessons,
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.textPrimary,
                    side: BorderSide(
                      color: palette.accent.withAlpha(110),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: Icon(
                    Icons.format_list_bulleted_rounded,
                    size: 18,
                    color: palette.accent,
                  ),
                  label: const Text(
                    'درس‌ها',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickTile({
    required GlassThemePalette palette,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: GlassContainer(
          palette: palette,
          borderRadius: BorderRadius.circular(20),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: iconColor.withAlpha(28),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.textSecondary,
                        fontSize: 11,
                      ),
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
