// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Logic Layer ONLY (`lib/logic/controllers/`).
// UI/Presentation agents working in `lib/presentation/` MUST NOT modify this file.
// UI agents must consume `PdfReaderController` via Provider (`context.watch` / `context.read`).
// ============================================================================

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
  int? _pendingTargetPageAfterDocumentLoad;
  String? _pendingJumpReason;
  bool _isLoading = false;
  String? _errorMessage;

  PdfReaderController({
    required LessonRepository lessonRepository,
    required UserProgressService userProgressService,
    PdfViewerController? viewerController,
  })  : _lessonRepository = lessonRepository,
        _userProgressService = userProgressService,
        pdfViewerController = viewerController ?? PdfViewerController();

  // Public Read-Only Getters for `lib/presentation/` consumers
  List<LessonModel> get lessons => _lessons;
  LessonModel? get activeLesson => _activeLesson;
  String get loadedBookPath => _loadedBookPath;
  int get currentPageNumber => _currentPageNumber;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<LogEntry> get auditLogs => AppLogger.auditHistory;

  /// Bootstraps lessons from `assets/data/lessons.json` and restores saved reading progress.
  Future<void> initialize({required String reason}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    AppLogger.logLoad(
      action: 'PdfReaderController.initialize.start',
      reason: reason,
    );

    try {
      _lessons = await _lessonRepository.loadLessons(
        reason: 'Initial catalog fetch triggered by PdfReaderController.initialize ($reason)',
      );

      if (_lessons.isEmpty) {
        throw StateError('No lessons were found in assets/data/lessons.json.');
      }

      final UserProgressSnapshot savedSnapshot = await _userProgressService.loadProgress(
        reason: 'Check SharedPreferences for last active lesson and page ($reason)',
      );

      if (savedSnapshot.hasSavedProgress) {
        final LessonModel matchedLesson = _lessons.firstWhere(
          (LessonModel item) => item.id == savedSnapshot.lastLessonId,
          orElse: () => _lessons.first,
        );

        _activeLesson = matchedLesson;
        _loadedBookPath = savedSnapshot.lastBookPath ?? matchedLesson.bookPath;
        _currentPageNumber = savedSnapshot.lastPageNumber ?? matchedLesson.pageNumber;
        _pendingTargetPageAfterDocumentLoad = _currentPageNumber;
        _pendingJumpReason = 'Restored saved session from SharedPreferences ($reason)';

        AppLogger.logNavigate(
          action: 'PdfReaderController.initialize.restoreSession',
          reason: 'Restored user session to lesson "${matchedLesson.id}" at page $_currentPageNumber ($reason)',
          metadata: <String, dynamic>{
            'lessonId': matchedLesson.id,
            'bookPath': _loadedBookPath,
            'pageNumber': _currentPageNumber,
          },
        );
      } else {
        final LessonModel firstLesson = _lessons.first;
        _activeLesson = firstLesson;
        _loadedBookPath = firstLesson.bookPath;
        _currentPageNumber = firstLesson.pageNumber;
        _pendingTargetPageAfterDocumentLoad = firstLesson.pageNumber;
        _pendingJumpReason = 'Defaulted to first lesson on clean install ($reason)';

        AppLogger.logNavigate(
          action: 'PdfReaderController.initialize.defaultFirstLesson',
          reason: 'No previous SharedPreferences state found; selected "${firstLesson.id}" ($reason)',
          metadata: <String, dynamic>{
            'lessonId': firstLesson.id,
            'bookPath': _loadedBookPath,
            'pageNumber': _currentPageNumber,
          },
        );

        await _userProgressService.saveProgress(
          lessonId: firstLesson.id,
          bookPath: _loadedBookPath,
          pageNumber: _currentPageNumber,
          reason: 'Persist initial default lesson state ($reason)',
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
      _pendingTargetPageAfterDocumentLoad = lesson.pageNumber;
      _pendingJumpReason = 'Deferred jump after swapping PDF document to ${lesson.bookPath} ($reason)';

      AppLogger.logLoad(
        action: 'PdfReaderController.selectLesson.swapDocument',
        reason: 'Swapping PDF asset from "$previousBookPath" to "${lesson.bookPath}" for lesson "${lesson.id}" ($reason)',
        metadata: <String, dynamic>{
          'previousBookPath': previousBookPath,
          'newBookPath': lesson.bookPath,
          'targetLessonId': lesson.id,
          'targetPage': lesson.pageNumber,
        },
      );
      notifyListeners();
    } else {
      AppLogger.logNavigate(
        action: 'PdfReaderController.selectLesson.sameDocument',
        reason: 'Switching to lesson "${lesson.id}" within already loaded book "${lesson.bookPath}" ($reason)',
        metadata: <String, dynamic>{
          'lessonId': lesson.id,
          'bookPath': lesson.bookPath,
          'targetPage': lesson.pageNumber,
        },
      );
      jumpToPage(
        lesson.pageNumber,
        reason: 'Jump to start of lesson "${lesson.id}" (${lesson.title}) ($reason)',
      );
      return;
    }

    await _userProgressService.saveProgress(
      lessonId: lesson.id,
      bookPath: lesson.bookPath,
      pageNumber: lesson.pageNumber,
      reason: 'Persisted state after switching to lesson "${lesson.id}" ($reason)',
    );
    notifyListeners();
  }

  /// Jumps directly to [page] inside the active PDF viewer and records an audit trail entry.
  Future<void> jumpToPage(
    int page, {
    required String reason,
  }) async {
    if (page < 1) {
      AppLogger.logError(
        action: 'PdfReaderController.jumpToPage.invalidPage',
        reason: 'Rejected jumpToPage($page) because page index must be >= 1 ($reason)',
        metadata: <String, dynamic>{
          'requestedPage': page,
          'activeBookPath': _loadedBookPath,
        },
      );
      return;
    }

    final int previousPage = _currentPageNumber;
    _currentPageNumber = page;

    try {
      pdfViewerController.jumpToPage(page);
    } catch (error, stackTrace) {
      // If the native/widget viewer controller is not yet attached in headless tests,
      // we still log the state update and record any attachment warning.
      AppLogger.logError(
        action: 'PdfReaderController.jumpToPage.viewerWarning',
        reason: 'PdfViewerController threw while executing jumpToPage($page) ($reason)',
        error: error,
        stackTrace: stackTrace,
      );
    }

    AppLogger.logNavigate(
      action: 'PdfReaderController.jumpToPage',
      reason: reason,
      metadata: <String, dynamic>{
        'bookPath': _loadedBookPath,
        'activeLessonId': _activeLesson?.id,
        'fromPage': previousPage,
        'toPage': page,
      },
    );

    if (_activeLesson != null) {
      await _userProgressService.saveProgress(
        lessonId: _activeLesson!.id,
        bookPath: _loadedBookPath,
        pageNumber: page,
        reason: 'Persist page update after jumpToPage($page) ($reason)',
      );
    }

    notifyListeners();
  }

  /// Callback invoked by `SfPdfViewer.asset` `onDocumentLoaded` when a PDF finishes loading.
  void onPdfDocumentLoaded(PdfDocumentLoadedDetails details) {
    final int totalPages = details.document.pages.count;

    AppLogger.logLoad(
      action: 'PdfReaderController.onPdfDocumentLoaded',
      reason: 'PDF asset "$_loadedBookPath" loaded into SfPdfViewer ($totalPages pages)',
      metadata: <String, dynamic>{
        'bookPath': _loadedBookPath,
        'totalPages': totalPages,
        'pendingTargetPage': _pendingTargetPageAfterDocumentLoad,
      },
    );

    if (_pendingTargetPageAfterDocumentLoad != null) {
      final int targetPage = _pendingTargetPageAfterDocumentLoad!.clamp(1, totalPages);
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

  /// Callback invoked by `SfPdfViewer.asset` `onDocumentLoadFailed`.
  void onPdfDocumentLoadFailed(PdfDocumentLoadFailedDetails details) {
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

  /// Callback invoked by `SfPdfViewer.asset` `onPageChanged`.
  Future<void> onPdfPageChanged(PdfPageChangedDetails details) async {
    if (_currentPageNumber == details.newPageNumber) {
      return;
    }

    final int oldPage = details.oldPageNumber;
    final int newPage = details.newPageNumber;
    _currentPageNumber = newPage;

    AppLogger.logNavigate(
      action: 'PdfReaderController.onPdfPageChanged',
      reason: 'User or viewer scrolled from page $oldPage to page $newPage in "$_loadedBookPath"',
      metadata: <String, dynamic>{
        'bookPath': _loadedBookPath,
        'activeLessonId': _activeLesson?.id,
        'oldPage': oldPage,
        'newPage': newPage,
      },
    );

    if (_activeLesson != null) {
      await _userProgressService.saveProgress(
        lessonId: _activeLesson!.id,
        bookPath: _loadedBookPath,
        pageNumber: newPage,
        reason: 'Auto-persist page scroll to page $newPage',
      );
    }

    notifyListeners();
  }
}
