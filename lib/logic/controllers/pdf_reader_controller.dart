// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Logic Layer ONLY (`lib/logic/controllers/`).
// UI/Presentation agents working in `lib/presentation/` MUST NOT modify this file.
// UI agents must consume `PdfReaderController` via Provider (`context.watch` / `context.read`).
// ============================================================================

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../../core/constants/app_constants.dart';
import '../../core/logging/app_logger.dart';
import '../../data/models/lesson_model.dart';
import '../../data/repositories/lesson_repository.dart';
import '../../data/services/user_progress_service.dart';

class PdfReaderController extends ChangeNotifier {
  final LessonRepository _lessonRepository;
  final UserProgressService _userProgressService;
  final PdfViewerController pdfViewerController;

  List<LessonModel> _lessons = <LessonModel>[];
  LessonModel? _activeLesson;
  String _loadedBookPath = AppConstants.defaultBook1Path;
  int _currentPageNumber = AppConstants.defaultInitialPage;
  int _totalPagesCount = 0;
  int? _pendingTargetPageAfterDocumentLoad;
  String? _pendingJumpReason;
  bool _isLoading = false;
  bool _hasSavedSession = false;
  String? _errorMessage;

  // Zoom & In-PDF Text Search State
  double _zoomLevel = AppConstants.defaultZoomLevel;
  PdfTextSearchResult? _searchResult;
  String _searchQuery = '';
  bool _isSearching = false;
  Timer? _saveDebounceTimer;

  PdfReaderController({
    required LessonRepository lessonRepository,
    required UserProgressService userProgressService,
    PdfViewerController? viewerController,
  })  : _lessonRepository = lessonRepository,
        _userProgressService = userProgressService,
        pdfViewerController = viewerController ?? PdfViewerController();

  // ==========================================================================
  // PUBLIC READ-ONLY GETTERS FOR UI (`lib/presentation/`)
  // ==========================================================================

  List<LessonModel> get lessons => List<LessonModel>.unmodifiable(_lessons);

  /// Returns only the lessons belonging to the currently loaded PDF book.
  List<LessonModel> get currentBookLessons =>
      lessonsForBook(_loadedBookPath);

  /// Returns lessons belonging to a specific [bookPath].
  List<LessonModel> lessonsForBook(String bookPath) {
    return _lessons
        .where((LessonModel l) => l.bookPath == bookPath)
        .toList(growable: false);
  }

  /// Distinct PDF book paths defined in `assets/data/lessons.json`.
  List<String> get availableBooks {
    final Set<String> seen = <String>{};
    for (final LessonModel lesson in _lessons) {
      seen.add(lesson.bookPath);
    }
    if (seen.isEmpty) {
      return const <String>[
        AppConstants.defaultBook1Path,
        AppConstants.defaultBook2Path,
      ];
    }
    return List<String>.unmodifiable(seen);
  }

  /// Resolves the display title (`subject`) of a book from the loaded catalog.
  String getBookTitle(String bookPath) {
    for (final LessonModel lesson in _lessons) {
      if (lesson.bookPath == bookPath && lesson.subject.trim().isNotEmpty) {
        return lesson.subject;
      }
    }
    return bookPath == AppConstants.defaultBook1Path ? 'کتاب ۱' : 'کتاب ۲';
  }

  LessonModel? get activeLesson => _activeLesson;
  String get loadedBookPath => _loadedBookPath;
  int get currentPageNumber => _currentPageNumber;
  int get totalPagesCount => _totalPagesCount;
  bool get isLoading => _isLoading;
  bool get hasSavedSession => _hasSavedSession;
  String? get errorMessage => _errorMessage;
  List<LogEntry> get auditLogs => AppLogger.auditHistory;

  bool get hasPreviousPage => _currentPageNumber > 1;
  bool get hasNextPage =>
      _totalPagesCount == 0 || _currentPageNumber < _totalPagesCount;

  // Zoom & Search Getters
  double get zoomLevel => _zoomLevel;
  String get searchQuery => _searchQuery;
  bool get isSearching => _isSearching;
  int get currentSearchMatchIndex =>
      _searchResult != null && _searchResult!.totalInstanceCount > 0
          ? _searchResult!.currentInstanceIndex
          : 0;
  int get totalSearchMatchesCount =>
      _searchResult != null ? _searchResult!.totalInstanceCount : 0;
  bool get hasSearchMatches => totalSearchMatchesCount > 0;

  // ==========================================================================
  // INITIALIZATION & NAVIGATION
  // ==========================================================================

  /// Bootstraps bundled lessons from `LessonRepository` and restores saved progress.
  Future<void> initialize({
    required String reason,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    AppLogger.logLoad(
      action: 'PdfReaderController.initialize.start',
      reason: reason,
    );

    try {
      _lessons = await _lessonRepository.loadLessons(
        reason:
            'Initial catalog fetch triggered by PdfReaderController.initialize ($reason)',
      );

      if (_lessons.isEmpty) {
        throw StateError('No lessons were found in assets/data/lessons.json.');
      }

      final UserProgressSnapshot savedSnapshot =
          await _userProgressService.loadProgress(
        reason:
            'Check SharedPreferences for last active lesson and page ($reason)',
      );

      if (savedSnapshot.hasSavedProgress) {
        final LessonModel matchedLesson = _lessons.firstWhere(
          (LessonModel item) => item.id == savedSnapshot.lastLessonId,
          orElse: () => _lessons.first,
        );

        final bool bookExistsInCatalog = _lessons.any(
          (LessonModel item) => item.bookPath == savedSnapshot.lastBookPath,
        );

        _hasSavedSession = true;
        _loadedBookPath = bookExistsInCatalog
            ? savedSnapshot.lastBookPath!
            : matchedLesson.bookPath;
        _currentPageNumber =
            savedSnapshot.lastPageNumber ?? matchedLesson.pageNumber;
        _activeLesson = matchedLesson;
        _updateActiveLessonForPage(_currentPageNumber);

        _pendingTargetPageAfterDocumentLoad = _currentPageNumber;
        _pendingJumpReason =
            'Restored saved session from SharedPreferences ($reason)';

        AppLogger.logNavigate(
          action: 'PdfReaderController.initialize.restoreSession',
          reason:
              'Restored user session metadata to lesson "${_activeLesson?.id}" at page $_currentPageNumber ($reason)',
          metadata: <String, dynamic>{
            'lessonId': _activeLesson?.id,
            'bookPath': _loadedBookPath,
            'pageNumber': _currentPageNumber,
          },
        );
      } else {
        final LessonModel firstLesson = _lessons.first;
        _hasSavedSession = false;
        _activeLesson = firstLesson;
        _loadedBookPath = firstLesson.bookPath;
        _currentPageNumber = firstLesson.pageNumber;
        _pendingTargetPageAfterDocumentLoad = firstLesson.pageNumber;
        _pendingJumpReason =
            'Defaulted to first lesson metadata on clean install ($reason)';

        AppLogger.logNavigate(
          action: 'PdfReaderController.initialize.defaultFirstLesson',
          reason:
              'No previous SharedPreferences state found; prepared metadata for "${firstLesson.id}" without loading PDF ($reason)',
          metadata: <String, dynamic>{
            'lessonId': firstLesson.id,
            'bookPath': _loadedBookPath,
            'pageNumber': _currentPageNumber,
          },
        );
      }
    } catch (error, stackTrace) {
      _errorMessage = error.toString();
      AppLogger.logError(
        action: 'PdfReaderController.initialize.error',
        reason: 'Controller initialization failed ($reason)',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Prepares a book/lesson/page right before navigating from HomeScreen into
  /// the PDF Reader screen so `SfPdfViewer` loads lazily and jumps directly to
  /// the requested page once ready.
  Future<void> prepareToOpen({
    LessonModel? lesson,
    String? bookPath,
    int? targetPage,
    required String reason,
  }) async {
    final String resolvedBookPath =
        lesson?.bookPath ?? bookPath ?? _loadedBookPath;
    final LessonModel? fallbackLesson = _lessons
        .cast<LessonModel?>()
        .firstWhere(
          (LessonModel? l) => l != null && l.bookPath == resolvedBookPath,
          orElse: () => null,
        );

    final int resolvedPage =
        (targetPage ?? lesson?.pageNumber ?? fallbackLesson?.pageNumber ?? 1)
            .clamp(1, 99999);

    clearSearch(reason: 'Clear stale search before opening reader ($reason)');
    _loadedBookPath = resolvedBookPath;
    _currentPageNumber = resolvedPage;
    _totalPagesCount = 0;
    _zoomLevel = AppConstants.defaultZoomLevel;
    _errorMessage = null;
    _isLoading = true;
    _hasSavedSession = true;
    _activeLesson = lesson ?? fallbackLesson;
    _updateActiveLessonForPage(resolvedPage);

    _pendingTargetPageAfterDocumentLoad = resolvedPage;
    _pendingJumpReason = reason;

    AppLogger.logLoad(
      action: 'PdfReaderController.prepareToOpen',
      reason: reason,
      metadata: <String, dynamic>{
        'bookPath': _loadedBookPath,
        'targetPage': resolvedPage,
        'lessonId': _activeLesson?.id,
      },
    );

    if (_activeLesson != null) {
      _scheduleProgressSave(
        lessonId: _activeLesson!.id,
        bookPath: _loadedBookPath,
        pageNumber: resolvedPage,
        reason: 'Persist selected book/page before opening reader ($reason)',
      );
    }
    notifyListeners();
  }

  /// Cleans up transient viewer state when user returns from Reader to Home.
  void detachReaderSession() {
    _saveDebounceTimer?.cancel();
    _saveDebounceTimer = null;
    clearSearch(reason: 'Clear search upon returning to HomeScreen');
    _totalPagesCount = 0;
    _zoomLevel = AppConstants.defaultZoomLevel;
    _isLoading = false;
    _errorMessage = null;
  }

  /// Switches between PDF books (e.g., Book 1 and Book 2).
  Future<void> switchBook(
    String targetBookPath, {
    int? targetPage,
    required String reason,
  }) async {
    final LessonModel? matchingLessonForBook = _lessons
        .cast<LessonModel?>()
        .firstWhere(
          (LessonModel? l) => l != null && l.bookPath == targetBookPath,
          orElse: () => null,
        );

    if (matchingLessonForBook != null && targetPage == null) {
      await selectLesson(
        matchingLessonForBook,
        reason: 'Quick book switch to "$targetBookPath" ($reason)',
      );
      return;
    }

    final String previousBookPath = _loadedBookPath;
    final int resolvedPage = (targetPage ?? 1) < 1 ? 1 : (targetPage ?? 1);
    _loadedBookPath = targetBookPath;
    _currentPageNumber = resolvedPage;
    _errorMessage = null;

    if (matchingLessonForBook != null) {
      _activeLesson = matchingLessonForBook;
    }
    _updateActiveLessonForPage(resolvedPage);

    if (previousBookPath != targetBookPath) {
      clearSearch(
        reason: 'Clear active search before swapping PDF book to $targetBookPath',
      );
      _isLoading = true;
      _totalPagesCount = 0;
      _pendingTargetPageAfterDocumentLoad = resolvedPage;
      _pendingJumpReason =
          'Jump to page $resolvedPage after switching book to $targetBookPath ($reason)';

      AppLogger.logLoad(
        action: 'PdfReaderController.switchBook',
        reason: reason,
        metadata: <String, dynamic>{
          'previousBookPath': previousBookPath,
          'newBookPath': targetBookPath,
          'targetPage': resolvedPage,
        },
      );

      if (_activeLesson != null) {
        await _userProgressService.saveProgress(
          lessonId: _activeLesson!.id,
          bookPath: _loadedBookPath,
          pageNumber: resolvedPage,
          reason: 'Persist state after switching book to $targetBookPath ($reason)',
        );
      }
      notifyListeners();
    } else {
      await jumpToPage(
        resolvedPage,
        reason: reason,
      );
    }
  }

  /// Selects a lesson, swaps the active PDF asset if `bookPath` differs, and jumps to its starting page.
  Future<void> selectLesson(
    LessonModel lesson, {
    required String reason,
  }) async {
    final String previousBookPath = _loadedBookPath;
    final bool isDocumentSwapRequired = previousBookPath != lesson.bookPath;

    _activeLesson = lesson;
    _loadedBookPath = lesson.bookPath;
    _currentPageNumber = lesson.pageNumber;
    _errorMessage = null;

    if (isDocumentSwapRequired) {
      clearSearch(
        reason: 'Reset in-PDF search state before loading new book ${lesson.bookPath}',
      );
      _isLoading = true;
      _totalPagesCount = 0;
      _pendingTargetPageAfterDocumentLoad = lesson.pageNumber;
      _pendingJumpReason =
          'Deferred jump after swapping PDF document to ${lesson.bookPath} ($reason)';

      AppLogger.logLoad(
        action: 'PdfReaderController.selectLesson.swapDocument',
        reason:
            'Swapping PDF asset from "$previousBookPath" to "${lesson.bookPath}" for lesson "${lesson.id}" ($reason)',
        metadata: <String, dynamic>{
          'previousBookPath': previousBookPath,
          'newBookPath': lesson.bookPath,
          'targetLessonId': lesson.id,
          'targetPage': lesson.pageNumber,
          'endPage': lesson.endPage,
        },
      );

      await _userProgressService.saveProgress(
        lessonId: lesson.id,
        bookPath: lesson.bookPath,
        pageNumber: lesson.pageNumber,
        reason: 'Persisted state after switching to lesson "${lesson.id}" ($reason)',
      );
      notifyListeners();
    } else {
      AppLogger.logNavigate(
        action: 'PdfReaderController.selectLesson.sameDocument',
        reason:
            'Switching to lesson "${lesson.id}" within already loaded book "${lesson.bookPath}" ($reason)',
        metadata: <String, dynamic>{
          'lessonId': lesson.id,
          'bookPath': lesson.bookPath,
          'targetPage': lesson.pageNumber,
          'endPage': lesson.endPage,
        },
      );
      await jumpToPage(
        lesson.pageNumber,
        reason:
            'Jump to start of lesson "${lesson.id}" (${lesson.title}) ($reason)',
      );
    }
  }

  /// Jumps directly to [page] inside the active PDF viewer and records an audit trail entry.
  Future<void> jumpToPage(
    int page, {
    required String reason,
  }) async {
    if (page < 1) {
      AppLogger.logError(
        action: 'PdfReaderController.jumpToPage.invalidPage',
        reason:
            'Rejected jumpToPage($page) because page index must be >= 1 ($reason)',
        metadata: <String, dynamic>{
          'requestedPage': page,
          'activeBookPath': _loadedBookPath,
        },
      );
      return;
    }

    final int resolvedPage =
        (_totalPagesCount > 0 && page > _totalPagesCount)
            ? _totalPagesCount
            : page;

    final int previousPage = _currentPageNumber;
    _currentPageNumber = resolvedPage;

    try {
      pdfViewerController.jumpToPage(resolvedPage);
    } catch (error, stackTrace) {
      AppLogger.logError(
        action: 'PdfReaderController.jumpToPage.viewerWarning',
        reason:
            'PdfViewerController threw while executing jumpToPage($resolvedPage) ($reason)',
        error: error,
        stackTrace: stackTrace,
      );
    }

    _updateActiveLessonForPage(resolvedPage);

    AppLogger.logNavigate(
      action: 'PdfReaderController.jumpToPage',
      reason: reason,
      metadata: <String, dynamic>{
        'bookPath': _loadedBookPath,
        'activeLessonId': _activeLesson?.id,
        'fromPage': previousPage,
        'toPage': resolvedPage,
      },
    );

    if (_activeLesson != null) {
      await _userProgressService.saveProgress(
        lessonId: _activeLesson!.id,
        bookPath: _loadedBookPath,
        pageNumber: resolvedPage,
        reason: 'Persist page update after jumpToPage($resolvedPage) ($reason)',
      );
    }

    notifyListeners();
  }

  /// Advances one page forward if possible.
  Future<void> nextPage({required String reason}) async {
    if (!hasNextPage) return;
    await jumpToPage(_currentPageNumber + 1, reason: reason);
  }

  /// Moves one page backward if possible.
  Future<void> previousPage({required String reason}) async {
    if (!hasPreviousPage) return;
    await jumpToPage(_currentPageNumber - 1, reason: reason);
  }

  // ==========================================================================
  // ZOOM CONTROLS
  // ==========================================================================

  void zoomIn({required String reason}) {
    final double targetZoom = (_zoomLevel + AppConstants.zoomStep)
        .clamp(AppConstants.minZoomLevel, AppConstants.maxZoomLevel);
    setZoomLevel(targetZoom, reason: reason);
  }

  void zoomOut({required String reason}) {
    final double targetZoom = (_zoomLevel - AppConstants.zoomStep)
        .clamp(AppConstants.minZoomLevel, AppConstants.maxZoomLevel);
    setZoomLevel(targetZoom, reason: reason);
  }

  void resetZoom({required String reason}) {
    setZoomLevel(AppConstants.defaultZoomLevel, reason: reason);
  }

  void setZoomLevel(double newZoom, {required String reason}) {
    final double clampedZoom = newZoom.clamp(
      AppConstants.minZoomLevel,
      AppConstants.maxZoomLevel,
    );
    final double previousZoom = _zoomLevel;
    _zoomLevel = clampedZoom;

    try {
      pdfViewerController.zoomLevel = clampedZoom;
    } catch (error, stackTrace) {
      AppLogger.logError(
        action: 'PdfReaderController.setZoomLevel.viewerWarning',
        reason:
            'PdfViewerController could not apply zoomLevel=$clampedZoom ($reason)',
        error: error,
        stackTrace: stackTrace,
      );
    }

    AppLogger.logNavigate(
      action: 'PdfReaderController.setZoomLevel',
      reason: reason,
      metadata: <String, dynamic>{
        'bookPath': _loadedBookPath,
        'previousZoom': previousZoom,
        'newZoom': _zoomLevel,
      },
    );

    notifyListeners();
  }

  // ==========================================================================
  // IN-PDF TEXT SEARCH CONTROLS
  // ==========================================================================

  void searchText(String query, {required String reason}) {
    final String trimmed = query.trim();
    if (trimmed.isEmpty) {
      clearSearch(reason: 'Empty search query submitted ($reason)');
      return;
    }

    _searchQuery = trimmed;
    _isSearching = true;
    notifyListeners();

    AppLogger.logLoad(
      action: 'PdfReaderController.searchText.start',
      reason: reason,
      metadata: <String, dynamic>{
        'query': _searchQuery,
        'bookPath': _loadedBookPath,
      },
    );

    try {
      _searchResult?.removeListener(_onSearchResultChanged);
      _searchResult = pdfViewerController.searchText(_searchQuery);
      _searchResult?.addListener(_onSearchResultChanged);
      _isSearching = false;
      notifyListeners();
    } catch (error, stackTrace) {
      _isSearching = false;
      AppLogger.logError(
        action: 'PdfReaderController.searchText.failed',
        reason: 'In-PDF search failed for query "$_searchQuery" ($reason)',
        error: error,
        stackTrace: stackTrace,
      );
      notifyListeners();
    }
  }

  void _onSearchResultChanged() {
    if (_searchResult == null) return;
    AppLogger.logNavigate(
      action: 'PdfReaderController.searchText.resultUpdated',
      reason:
          'Search result updated for query "$_searchQuery" (${_searchResult!.currentInstanceIndex}/${_searchResult!.totalInstanceCount})',
      metadata: <String, dynamic>{
        'query': _searchQuery,
        'currentInstanceIndex': _searchResult!.currentInstanceIndex,
        'totalInstanceCount': _searchResult!.totalInstanceCount,
        'isSearchCompleted': _searchResult!.isSearchCompleted,
      },
    );
    notifyListeners();
  }

  void nextMatch({required String reason}) {
    if (_searchResult == null || _searchResult!.totalInstanceCount == 0) {
      AppLogger.logError(
        action: 'PdfReaderController.nextMatch.noActiveMatches',
        reason: 'Cannot advance to next search match because no matches exist ($reason)',
      );
      return;
    }
    _searchResult!.nextInstance();
    AppLogger.logNavigate(
      action: 'PdfReaderController.nextMatch',
      reason: reason,
      metadata: <String, dynamic>{
        'query': _searchQuery,
        'currentMatchIndex': _searchResult!.currentInstanceIndex,
        'totalMatches': _searchResult!.totalInstanceCount,
      },
    );
    notifyListeners();
  }

  void prevMatch({required String reason}) {
    if (_searchResult == null || _searchResult!.totalInstanceCount == 0) {
      AppLogger.logError(
        action: 'PdfReaderController.prevMatch.noActiveMatches',
        reason: 'Cannot move to previous search match because no matches exist ($reason)',
      );
      return;
    }
    _searchResult!.previousInstance();
    AppLogger.logNavigate(
      action: 'PdfReaderController.prevMatch',
      reason: reason,
      metadata: <String, dynamic>{
        'query': _searchQuery,
        'currentMatchIndex': _searchResult!.currentInstanceIndex,
        'totalMatches': _searchResult!.totalInstanceCount,
      },
    );
    notifyListeners();
  }

  void clearSearch({required String reason}) {
    if (_searchQuery.isEmpty && _searchResult == null) return;

    final String previousQuery = _searchQuery;
    _searchResult?.removeListener(_onSearchResultChanged);
    _searchResult?.clear();
    _searchResult = null;
    _searchQuery = '';
    _isSearching = false;

    AppLogger.logNavigate(
      action: 'PdfReaderController.clearSearch',
      reason: reason,
      metadata: <String, dynamic>{
        'clearedQuery': previousQuery,
        'bookPath': _loadedBookPath,
      },
    );
    notifyListeners();
  }

  // ==========================================================================
  // PDF VIEWER WIDGET CALLBACKS
  // ==========================================================================

  void onPdfDocumentLoaded(PdfDocumentLoadedDetails details) {
    final int totalPages = details.document.pages.count;
    _totalPagesCount = totalPages;
    _isLoading = false;

    AppLogger.logLoad(
      action: 'PdfReaderController.onPdfDocumentLoaded',
      reason:
          'PDF asset "$_loadedBookPath" loaded into SfPdfViewer ($totalPages pages)',
      metadata: <String, dynamic>{
        'bookPath': _loadedBookPath,
        'totalPages': totalPages,
        'pendingTargetPage': _pendingTargetPageAfterDocumentLoad,
      },
    );

    if (_pendingTargetPageAfterDocumentLoad != null) {
      final int targetPage = totalPages > 0
          ? _pendingTargetPageAfterDocumentLoad!.clamp(1, totalPages)
          : _pendingTargetPageAfterDocumentLoad!;
      final String jumpReason =
          _pendingJumpReason ?? 'Post-load jump to target page $targetPage';

      _pendingTargetPageAfterDocumentLoad = null;
      _pendingJumpReason = null;

      jumpToPage(
        targetPage,
        reason: jumpReason,
      );
    } else {
      notifyListeners();
    }
  }

  void onPdfDocumentLoadFailed(PdfDocumentLoadFailedDetails details) {
    _isLoading = false;
    _errorMessage = '${details.error}: ${details.description}';
    AppLogger.logError(
      action: 'PdfReaderController.onPdfDocumentLoadFailed',
      reason: 'SfPdfViewer failed to load PDF asset "$_loadedBookPath"',
      metadata: <String, dynamic>{
        'bookPath': _loadedBookPath,
        'error': details.error,
        'description': details.description,
      },
    );
    notifyListeners();
  }

  Future<void> onPdfPageChanged(PdfPageChangedDetails details) async {
    if (_currentPageNumber == details.newPageNumber) {
      return;
    }

    final int oldPage = details.oldPageNumber;
    final int newPage = details.newPageNumber;
    _currentPageNumber = newPage;
    _updateActiveLessonForPage(newPage);

    AppLogger.logNavigate(
      action: 'PdfReaderController.onPdfPageChanged',
      reason:
          'User or viewer scrolled from page $oldPage to page $newPage in "$_loadedBookPath"',
      metadata: <String, dynamic>{
        'bookPath': _loadedBookPath,
        'activeLessonId': _activeLesson?.id,
        'oldPage': oldPage,
        'newPage': newPage,
      },
    );

    notifyListeners();

    if (_activeLesson != null) {
      _scheduleProgressSave(
        lessonId: _activeLesson!.id,
        bookPath: _loadedBookPath,
        pageNumber: newPage,
        reason: 'Auto-persist page scroll to page $newPage',
      );
    }
  }

  void _updateActiveLessonForPage(int page) {
    final List<LessonModel> bookLessons = currentBookLessons;
    if (bookLessons.isEmpty) return;

    for (final LessonModel lesson in bookLessons.reversed) {
      final bool afterStart = page >= lesson.pageNumber;
      final bool beforeEnd = lesson.endPage == null || page <= lesson.endPage!;
      if (afterStart && beforeEnd) {
        _activeLesson = lesson;
        return;
      }
    }
  }

  void _scheduleProgressSave({
    required String lessonId,
    required String bookPath,
    required int pageNumber,
    required String reason,
  }) {
    _saveDebounceTimer?.cancel();
    _saveDebounceTimer = Timer(const Duration(milliseconds: 450), () {
      _userProgressService.saveProgress(
        lessonId: lessonId,
        bookPath: bookPath,
        pageNumber: pageNumber,
        reason: reason,
      );
    });
  }

  @override
  void dispose() {
    _saveDebounceTimer?.cancel();
    _searchResult?.removeListener(_onSearchResultChanged);
    pdfViewerController.dispose();
    super.dispose();
  }
}
