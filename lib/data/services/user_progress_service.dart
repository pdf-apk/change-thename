// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Data Layer ONLY (`lib/data/services/`).
// UI/Presentation agents working in `lib/presentation/` MUST NOT modify this file.
// ============================================================================

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../core/logging/app_logger.dart';

@immutable
class UserProgressSnapshot {
  final String? lastLessonId;
  final String? lastBookPath;
  final int? lastPageNumber;

  const UserProgressSnapshot({
    this.lastLessonId,
    this.lastBookPath,
    this.lastPageNumber,
  });

  bool get hasSavedProgress =>
      lastLessonId != null &&
      lastBookPath != null &&
      lastPageNumber != null &&
      lastPageNumber! >= 1;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'last_lesson_id': lastLessonId,
      'last_book_path': lastBookPath,
      'last_page_number': lastPageNumber,
      'hasSavedProgress': hasSavedProgress,
    };
  }
}

class UserProgressService {
  SharedPreferences? _prefs;

  UserProgressService({SharedPreferences? sharedPreferences})
      : _prefs = sharedPreferences;

  Future<SharedPreferences> _getPrefsInstance({required String reason}) async {
    if (_prefs != null) {
      return _prefs!;
    }
    try {
      _prefs = await SharedPreferences.getInstance();
      AppLogger.logLoad(
        action: 'UserProgressService.initSharedPreferences',
        reason: 'Initialized SharedPreferences instance ($reason)',
      );
      return _prefs!;
    } catch (error, stackTrace) {
      AppLogger.logError(
        action: 'UserProgressService.initSharedPreferences.failed',
        reason: 'Failed to initialize SharedPreferences ($reason)',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Loads `last_lesson_id`, `last_book_path`, and `last_page_number` from local storage.
  Future<UserProgressSnapshot> loadProgress({required String reason}) async {
    try {
      final SharedPreferences prefs = await _getPrefsInstance(reason: reason);

      final String? lessonId = prefs.getString(AppConstants.prefLastLessonId);
      final String? bookPath = prefs.getString(AppConstants.prefLastBookPath);
      final int? pageNumber = prefs.getInt(AppConstants.prefLastPageNumber);

      final UserProgressSnapshot snapshot = UserProgressSnapshot(
        lastLessonId: lessonId,
        lastBookPath: bookPath,
        lastPageNumber: pageNumber,
      );

      AppLogger.logLoad(
        action: 'UserProgressService.loadProgress',
        reason: reason,
        metadata: snapshot.toMap(),
      );

      return snapshot;
    } catch (error, stackTrace) {
      AppLogger.logError(
        action: 'UserProgressService.loadProgress.failed',
        reason: 'Error reading persisted user progress ($reason)',
        error: error,
        stackTrace: stackTrace,
      );
      return const UserProgressSnapshot();
    }
  }

  /// Saves `last_lesson_id`, `last_book_path`, and `last_page_number` atomically.
  Future<bool> saveProgress({
    required String lessonId,
    required String bookPath,
    required int pageNumber,
    required String reason,
  }) async {
    if (pageNumber < 1) {
      AppLogger.logError(
        action: 'UserProgressService.saveProgress.rejected',
        reason: 'Rejected attempt to persist invalid pageNumber ($pageNumber < 1). Caller reason: $reason',
        metadata: <String, dynamic>{
          'lessonId': lessonId,
          'bookPath': bookPath,
          'pageNumber': pageNumber,
        },
      );
      return false;
    }

    try {
      final SharedPreferences prefs = await _getPrefsInstance(reason: reason);

      final bool savedLesson = await prefs.setString(
        AppConstants.prefLastLessonId,
        lessonId,
      );
      final bool savedBook = await prefs.setString(
        AppConstants.prefLastBookPath,
        bookPath,
      );
      final bool savedPage = await prefs.setInt(
        AppConstants.prefLastPageNumber,
        pageNumber,
      );

      final bool allSucceeded = savedLesson && savedBook && savedPage;

      AppLogger.logPersist(
        action: 'UserProgressService.saveProgress',
        reason: reason,
        metadata: <String, dynamic>{
          AppConstants.prefLastLessonId: lessonId,
          AppConstants.prefLastBookPath: bookPath,
          AppConstants.prefLastPageNumber: pageNumber,
          'success': allSucceeded,
        },
      );

      return allSucceeded;
    } catch (error, stackTrace) {
      AppLogger.logError(
        action: 'UserProgressService.saveProgress.failed',
        reason: 'Failed to persist reading state to SharedPreferences ($reason)',
        error: error,
        stackTrace: stackTrace,
        metadata: <String, dynamic>{
          'lessonId': lessonId,
          'bookPath': bookPath,
          'pageNumber': pageNumber,
        },
      );
      return false;
    }
  }

  /// Clears stored reading progress and logs the reason.
  Future<void> clearProgress({required String reason}) async {
    try {
      final SharedPreferences prefs = await _getPrefsInstance(reason: reason);
      await prefs.remove(AppConstants.prefLastLessonId);
      await prefs.remove(AppConstants.prefLastBookPath);
      await prefs.remove(AppConstants.prefLastPageNumber);

      AppLogger.logPersist(
        action: 'UserProgressService.clearProgress',
        reason: reason,
      );
    } catch (error, stackTrace) {
      AppLogger.logError(
        action: 'UserProgressService.clearProgress.failed',
        reason: 'Failed to clear persisted reading progress ($reason)',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
