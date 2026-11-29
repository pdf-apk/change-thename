// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Presentation / UI Layer ONLY (`lib/presentation/widgets/`).
// Frosted Glass Navigation Drawer for Book Switching, Lessons List,
// Bookmarks Management, and Reading Theme Selection.
// Strictly read-only: NO in-app PDF or lesson editing controls.
// ============================================================================

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/bookmark_model.dart';
import '../../data/models/lesson_model.dart';
import '../../data/services/bookmark_service.dart';
import '../../logic/controllers/pdf_reader_controller.dart';
import '../../logic/controllers/theme_controller.dart';
import 'glass_container.dart';

class ReaderGlassDrawer extends StatefulWidget {
  final GlassThemePalette palette;

  const ReaderGlassDrawer({
    super.key,
    required this.palette,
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
      width: 325,
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ClipRRect(
        borderRadius: const BorderRadius.horizontal(
          left: Radius.circular(28),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: <Color>[
                  palette.glassFillStart.withAlpha(235),
                  palette.glassFillEnd.withAlpha(220),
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
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: palette.accent.withAlpha(36),
                                border: Border.all(
                                  color: palette.accent.withAlpha(110),
                                ),
                              ),
                              child: Icon(
                                Icons.auto_stories_rounded,
                                color: palette.accent,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'کتاب‌خوان آفلاین',
                                    style: TextStyle(
                                      color: palette.textPrimary,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    pdfController.totalPagesCount > 0
                                        ? '${pdfController.getBookTitle(pdfController.loadedBookPath)} · صفحه ${pdfController.currentPageNumber} از ${pdfController.totalPagesCount}'
                                        : '${pdfController.getBookTitle(pdfController.loadedBookPath)} · صفحه ${pdfController.currentPageNumber}',
                                    style: TextStyle(
                                      color: palette.textSecondary,
                                      fontSize: 12,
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
                        const SizedBox(height: 14),

                        // Book 1 / Book 2 Frosted Segmented Selector
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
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
                                              'User switched to "$label" from Glass Drawer',
                                        );
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 9,
                                      horizontal: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(11),
                                      color: isSelected
                                          ? palette.accent
                                          : Colors.transparent,
                                      boxShadow: isSelected
                                          ? <BoxShadow>[
                                              BoxShadow(
                                                color: palette.accent
                                                    .withAlpha(70),
                                                blurRadius: 10,
                                                offset: const Offset(0, 3),
                                              ),
                                            ]
                                          : null,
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
                        borderRadius: BorderRadius.circular(14),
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

                  const SizedBox(height: 10),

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

                  // 4. Glass Footer: Reading Mode Switcher (Light / Sepia / Dark)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: palette.textPrimary.withAlpha(12),
                        border: Border.all(
                          color: palette.glassBorder.withAlpha(110),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'حالت مطالعه',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: palette.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: <Widget>[
                              _buildThemeChip(
                                context: context,
                                mode: ReadingThemeMode.light,
                                currentMode: themeController.themeMode,
                                icon: Icons.wb_sunny_rounded,
                                label: 'روشن',
                                palette: palette,
                              ),
                              const SizedBox(width: 6),
                              _buildThemeChip(
                                context: context,
                                mode: ReadingThemeMode.sepia,
                                currentMode: themeController.themeMode,
                                icon: Icons.auto_awesome_rounded,
                                label: 'سپیا',
                                palette: palette,
                              ),
                              const SizedBox(width: 6),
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
                        ],
                      ),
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
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: isSelected
                ? palette.activeHighlightFill
                : Colors.transparent,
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
              const SizedBox(width: 6),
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
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (BuildContext context, int index) {
        final LessonModel lesson = lessons[index];
        final bool isActive = activeLesson?.id == lesson.id;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              context.read<PdfReaderController>().selectLesson(
                    lesson,
                    reason:
                        'User tapped lesson "${lesson.id}" (${lesson.title}) in Glass Drawer',
                  );
              Navigator.of(context).pop();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: isActive
                    ? palette.activeHighlightFill
                    : palette.textPrimary.withAlpha(10),
                border: Border.all(
                  color: isActive
                      ? palette.accent.withAlpha(155)
                      : palette.glassBorder.withAlpha(110),
                  width: isActive ? 1.3 : 1.0,
                ),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11),
                      color: isActive
                          ? palette.accent
                          : palette.textPrimary.withAlpha(16),
                    ),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: isActive
                            ? palette.accentForeground
                            : palette.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          lesson.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight:
                                isActive ? FontWeight.w800 : FontWeight.w600,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${lesson.subject} · ${lesson.pageRangeLabel}',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isActive)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 19,
                      color: palette.accent,
                    )
                  else
                    Icon(
                      Icons.chevron_left_rounded,
                      size: 19,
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
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.bookmark_border_rounded,
                size: 40,
                color: palette.textSecondary.withAlpha(130),
              ),
              const SizedBox(height: 10),
              Text(
                'هنوز صفحه‌ای نشان‌گذاری نشده است',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'از آیکون نشان در نوار بالا برای ذخیره صفحات مهم استفاده کنید.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: palette.textSecondary,
                  fontSize: 12,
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
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (BuildContext context, int index) {
        final BookmarkModel bookmark = bookmarks[index];
        final String bookTitle = pdfController.getBookTitle(bookmark.bookPath);

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              context.read<PdfReaderController>().switchBook(
                    bookmark.bookPath,
                    targetPage: bookmark.pageNumber,
                    reason:
                        'User opened bookmark "${bookmark.title}" (page ${bookmark.pageNumber}) from Glass Drawer',
                  );
              Navigator.of(context).pop();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: palette.textPrimary.withAlpha(10),
                border: Border.all(
                  color: palette.glassBorder.withAlpha(110),
                ),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11),
                      color: palette.bookmarkActive.withAlpha(34),
                    ),
                    child: Icon(
                      Icons.bookmark_rounded,
                      size: 18,
                      color: palette.bookmarkActive,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          bookmark.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '$bookTitle · صفحه ${bookmark.pageNumber}',
                          style: TextStyle(
                            fontSize: 11.5,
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
                      size: 19,
                      color: Colors.redAccent.withAlpha(210),
                    ),
                    onPressed: () {
                      context.read<BookmarkService>().removeBookmark(
                            bookmark.id,
                            reason:
                                'User deleted bookmark "${bookmark.id}" from Glass Drawer',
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
                reason: 'User selected "${mode.name}" reading mode in Glass Drawer',
              );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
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
                size: 14,
                color: isSelected
                    ? palette.accentForeground
                    : palette.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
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
