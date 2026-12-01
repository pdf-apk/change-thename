// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Presentation / UI Layer ONLY (`lib/presentation/widgets/`).
// High-Performance Navigation Drawer for Book Switching, Lessons List,
// Bookmarks Management, Update Check, and Reading Theme Selection.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/bookmark_model.dart';
import '../../data/models/lesson_model.dart';
import '../../data/services/bookmark_service.dart';
import '../../logic/controllers/pdf_reader_controller.dart';
import '../../logic/controllers/theme_controller.dart';
import 'glass_container.dart';
import 'update_check_dialog.dart';

class ReaderGlassDrawer extends StatefulWidget {
  final GlassThemePalette palette;
  final VoidCallback? onReturnHome;

  const ReaderGlassDrawer({
    super.key,
    required this.palette,
    this.onReturnHome,
  });

  @override
  State<ReaderGlassDrawer> createState() => _ReaderGlassDrawerState();
}

class _ReaderGlassDrawerState extends State<ReaderGlassDrawer> {
  int _selectedTabIndex = 0; // 0 = درس‌ها , 1 = نشان‌شده‌ها

  @override
  Widget build(BuildContext context) {
    final PdfReaderController pdfController =
        context.watch<PdfReaderController>();
    final BookmarkService bookmarkService = context.watch<BookmarkService>();
    final ThemeController themeController = context.watch<ThemeController>();

    final GlassThemePalette palette = widget.palette;
    final List<String> books = pdfController.availableBooks;
    final List<LessonModel> currentBookLessons =
        pdfController.currentBookLessons;
    final List<BookmarkModel> bookmarks = bookmarkService.bookmarks;

    return Drawer(
      width: 320,
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ClipRRect(
        borderRadius: const BorderRadius.horizontal(
          left: Radius.circular(26),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: <Color>[
                palette.glassFillStart.withAlpha(248),
                palette.glassFillEnd.withAlpha(244),
              ],
            ),
            border: Border(
              left: BorderSide(
                color: palette.glassBorder,
                width: 1.2,
              ),
            ),
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // 1. Drawer Header & Book Switcher
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(13),
                              gradient: const LinearGradient(
                                colors: <Color>[
                                  Color(0xFF0F766E),
                                  Color(0xFF064E3B),
                                ],
                              ),
                              border: Border.all(
                                color: const Color(0x88FBBF24),
                              ),
                            ),
                            child: const Icon(
                              Icons.auto_stories_rounded,
                              color: Color(0xFFFDE68A),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  AppConstants.appDisplayName,
                                  style: TextStyle(
                                    color: palette.textPrimary,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  pdfController.totalPagesCount > 0
                                      ? '${pdfController.getBookTitle(pdfController.loadedBookPath)} · صفحه ${pdfController.currentPageNumber} از ${pdfController.totalPagesCount}'
                                      : '${pdfController.getBookTitle(pdfController.loadedBookPath)} · صفحه ${pdfController.currentPageNumber}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
                            tooltip: 'بستن منو',
                            onPressed: () => Navigator.of(context).pop(),
                            palette: palette,
                            size: 34,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Book 1 / Book 2 Selector
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: palette.textPrimary.withAlpha(14),
                          border: Border.all(
                            color: palette.glassBorder.withAlpha(120),
                          ),
                        ),
                        child: Row(
                          children: books.map((String bookPath) {
                            final bool isSelected =
                                pdfController.loadedBookPath == bookPath;
                            final String label =
                                pdfController.getBookTitle(bookPath);
                            return Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  context
                                      .read<PdfReaderController>()
                                      .switchBook(
                                        bookPath,
                                        reason:
                                            'User switched to "$label" from Drawer',
                                      );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 9,
                                    horizontal: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: isSelected
                                        ? palette.accent
                                        : Colors.transparent,
                                  ),
                                  child: Text(
                                    label,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected
                                          ? palette.accentForeground
                                          : palette.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Lessons / Bookmarks Tab Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      color: palette.textPrimary.withAlpha(12),
                      border: Border.all(
                        color: palette.glassBorder.withAlpha(100),
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        _buildTabButton(
                          index: 0,
                          icon: Icons.format_list_bulleted_rounded,
                          label: 'درس‌ها (${currentBookLessons.length})',
                          palette: palette,
                        ),
                        const SizedBox(width: 4),
                        _buildTabButton(
                          index: 1,
                          icon: Icons.bookmarks_rounded,
                          label: 'نشان‌شده‌ها (${bookmarks.length})',
                          palette: palette,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // 3. Scrollable Content Area
                Expanded(
                  child: _selectedTabIndex == 0
                      ? _buildLessonsList(
                          context: context,
                          lessons: currentBookLessons,
                          activeLesson: pdfController.activeLesson,
                          palette: palette,
                        )
                      : _buildBookmarksList(
                          context: context,
                          bookmarks: bookmarks,
                          pdfController: pdfController,
                          palette: palette,
                        ),
                ),

                // 4. Footer: Quick Nav (Home + Update), Theme Switcher, and Parham & Amir Badge
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          if (widget.onReturnHome != null)
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  widget.onReturnHome!();
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: palette.textPrimary,
                                  side: BorderSide(
                                    color: palette.glassBorder.withAlpha(140),
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: Icon(
                                  Icons.home_rounded,
                                  size: 16,
                                  color: palette.accent,
                                ),
                                label: const Text(
                                  'صفحه اصلی',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          if (widget.onReturnHome != null)
                            const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context).pop();
                                showAppUpdateDialog(context, palette);
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: palette.textPrimary,
                                side: BorderSide(
                                  color: palette.glassBorder.withAlpha(140),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: Icon(
                                Icons.system_update_rounded,
                                size: 16,
                                color: palette.accentSecondary,
                              ),
                              label: const Text(
                                'بروزرسانی',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: palette.textPrimary.withAlpha(12),
                          border: Border.all(
                            color: palette.glassBorder.withAlpha(110),
                          ),
                        ),
                        child: Row(
                          children: <Widget>[
                            _buildThemeChip(
                              context: context,
                              mode: ReadingThemeMode.light,
                              currentMode: themeController.themeMode,
                              icon: Icons.wb_sunny_rounded,
                              label: 'روشن',
                              palette: palette,
                            ),
                            const SizedBox(width: 5),
                            _buildThemeChip(
                              context: context,
                              mode: ReadingThemeMode.sepia,
                              currentMode: themeController.themeMode,
                              icon: Icons.auto_awesome_rounded,
                              label: 'سپیا',
                              palette: palette,
                            ),
                            const SizedBox(width: 5),
                            _buildThemeChip(
                              context: context,
                              mode: ReadingThemeMode.dark,
                              currentMode: themeController.themeMode,
                              icon: Icons.nightlight_round,
                              label: 'شب',
                              palette: palette,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      CreatorsSignatureBadge(
                        palette: palette,
                        compact: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabButton({
    required int index,
    required IconData icon,
    required String label,
    required GlassThemePalette palette,
  }) {
    final bool isSelected = _selectedTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTabIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            color:
                isSelected ? palette.activeHighlightFill : Colors.transparent,
            border: Border.all(
              color: isSelected
                  ? palette.accent.withAlpha(110)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 15,
                color: isSelected ? palette.accent : palette.textSecondary,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? palette.accent : palette.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLessonsList({
    required BuildContext context,
    required List<LessonModel> lessons,
    required LessonModel? activeLesson,
    required GlassThemePalette palette,
  }) {
    if (lessons.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'هیچ درسی برای این کتاب ثبت نشده است.',
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.textSecondary, fontSize: 13),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      itemCount: lessons.length,
      separatorBuilder: (_, __) => const SizedBox(height: 7),
      itemBuilder: (BuildContext context, int index) {
        final LessonModel lesson = lessons[index];
        final bool isActive = activeLesson?.id == lesson.id;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              context.read<PdfReaderController>().selectLesson(
                    lesson,
                    reason:
                        'User tapped lesson "${lesson.id}" (${lesson.title}) in Drawer',
                  );
              Navigator.of(context).pop();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: isActive
                    ? palette.activeHighlightFill
                    : palette.textPrimary.withAlpha(10),
                border: Border.all(
                  color: isActive
                      ? palette.accent.withAlpha(155)
                      : palette.glassBorder.withAlpha(110),
                  width: isActive ? 1.2 : 1.0,
                ),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: isActive
                          ? palette.accent
                          : palette.textPrimary.withAlpha(16),
                    ),
                    child: index == 0
                        ? Icon(
                            Icons.auto_stories_rounded,
                            size: 16,
                            color: isActive
                                ? palette.accentForeground
                                : palette.accentSecondary,
                          )
                        : Text(
                            '$index',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: isActive
                                  ? palette.accentForeground
                                  : palette.textPrimary,
                            ),
                          ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          lesson.title,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight:
                                isActive ? FontWeight.w800 : FontWeight.w600,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${lesson.subject} · ${lesson.pageRangeLabel}',
                          style: TextStyle(
                            fontSize: 11,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isActive)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: palette.accent,
                    )
                  else
                    Icon(
                      Icons.chevron_left_rounded,
                      size: 18,
                      color: palette.textSecondary.withAlpha(140),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBookmarksList({
    required BuildContext context,
    required List<BookmarkModel> bookmarks,
    required PdfReaderController pdfController,
    required GlassThemePalette palette,
  }) {
    if (bookmarks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.bookmark_border_rounded,
                size: 38,
                color: palette.textSecondary.withAlpha(130),
              ),
              const SizedBox(height: 8),
              Text(
                'هنوز صفحه‌ای نشان‌گذاری نشده است',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      itemCount: bookmarks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 7),
      itemBuilder: (BuildContext context, int index) {
        final BookmarkModel bookmark = bookmarks[index];
        final String bookTitle = pdfController.getBookTitle(bookmark.bookPath);

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              context.read<PdfReaderController>().switchBook(
                    bookmark.bookPath,
                    targetPage: bookmark.pageNumber,
                    reason:
                        'User opened bookmark "${bookmark.title}" from Drawer',
                  );
              Navigator.of(context).pop();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: palette.textPrimary.withAlpha(10),
                border: Border.all(
                  color: palette.glassBorder.withAlpha(110),
                ),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.bookmark_rounded,
                    size: 19,
                    color: palette.bookmarkActive,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          bookmark.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                          ),
                        ),
                        Text(
                          '$bookTitle · صفحه ${bookmark.pageNumber}',
                          style: TextStyle(
                            fontSize: 11,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'حذف نشان',
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: Colors.redAccent.withAlpha(210),
                    ),
                    onPressed: () {
                      context.read<BookmarkService>().removeBookmark(
                            bookmark.id,
                            reason:
                                'User deleted bookmark "${bookmark.id}" from Drawer',
                          );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildThemeChip({
    required BuildContext context,
    required ReadingThemeMode mode,
    required ReadingThemeMode currentMode,
    required IconData icon,
    required String label,
    required GlassThemePalette palette,
  }) {
    final bool isSelected = mode == currentMode;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          context.read<ThemeController>().setThemeMode(
                mode,
                reason: 'User selected "${mode.name}" theme in Drawer',
              );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: isSelected ? palette.accent : Colors.transparent,
            border: Border.all(
              color: isSelected
                  ? palette.accent
                  : palette.glassBorder.withAlpha(110),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 13,
                color: isSelected
                    ? palette.accentForeground
                    : palette.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? palette.accentForeground
                      : palette.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
