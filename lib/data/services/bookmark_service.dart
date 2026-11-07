// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Data Layer ONLY (`lib/data/services/`).
// UI/Presentation agents working in `lib/presentation/` MUST NOT modify this file.
// ============================================================================

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../core/logging/app_logger.dart';
import '../models/bookmark_model.dart';

class BookmarkService extends ChangeNotifier {
  SharedPreferences? _prefs;
  final List<BookmarkModel> _bookmarks = <BookmarkModel>[];

  BookmarkService({SharedPreferences? sharedPreferences})
      : _prefs = sharedPreferences;

  List<BookmarkModel> get bookmarks => List<BookmarkModel>.unmodifiable(_bookmarks);

  List<BookmarkModel> bookmarksForBook(String bookPath) {
    return _bookmarks
        .where((BookmarkModel b) => b.bookPath == bookPath)
        .toList(growable: false);
  }

  bool isPageBookmarked(String bookPath, int pageNumber) {
    return _bookmarks.any(
      (BookmarkModel b) => b.bookPath == bookPath && b.pageNumber == pageNumber,
    );
  }

  BookmarkModel? findBookmark(String bookPath, int pageNumber) {
    for (final BookmarkModel bookmark in _bookmarks) {
      if (bookmark.bookPath == bookPath && bookmark.pageNumber == pageNumber) {
        return bookmark;
      }
    }
    return null;
  }

  Future<SharedPreferences> _getPrefs({required String reason}) async {
    if (_prefs != null) return _prefs!;
    _prefs = await SharedPreferences.getInstance();
    AppLogger.logLoad(
      action: 'BookmarkService.initSharedPreferences',
      reason: 'Initialized SharedPreferences for BookmarkService ($reason)',
    );
    return _prefs!;
  }

  /// Loads saved bookmarks from SharedPreferences.
  Future<void> initialize({required String reason}) async {
    AppLogger.logLoad(
      action: 'BookmarkService.initialize.start',
      reason: reason,
    );

    try {
      final SharedPreferences prefs = await _getPrefs(reason: reason);
      final String? rawJson = prefs.getString(AppConstants.prefBookmarksJson);

      _bookmarks.clear();
      if (rawJson != null && rawJson.trim().isNotEmpty) {
        final dynamic decoded = jsonDecode(rawJson);
        if (decoded is List<dynamic>) {
          for (final dynamic item in decoded) {
            if (item is Map<String, dynamic>) {
              _bookmarks.add(BookmarkModel.fromJson(item));
            }
          }
        }
      }

      AppLogger.logLoad(
        action: 'BookmarkService.initialize.complete',
        reason: 'Loaded ${_bookmarks.length} bookmarks from SharedPreferences ($reason)',
        metadata: <String, dynamic>{
          'bookmarkCount': _bookmarks.length,
        },
      );
      notifyListeners();
    } catch (error, stackTrace) {
      AppLogger.logError(
        action: 'BookmarkService.initialize.failed',
        reason: 'Failed to load bookmarks from SharedPreferences ($reason)',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Adds a new bookmark (or updates existing on same book+page) and persists to SharedPreferences.
  Future<BookmarkModel> addBookmark({
    required String bookPath,
    required int pageNumber,
    required String title,
    String? lessonId,
    required String reason,
  }) async {
    final BookmarkModel existing = findBookmark(bookPath, pageNumber) ??
        BookmarkModel(
          id: 'bm_${DateTime.now().millisecondsSinceEpoch}',
          bookPath: bookPath,
          pageNumber: pageNumber,
          title: title.trim().isEmpty ? 'صفحه $pageNumber' : title.trim(),
          lessonId: lessonId,
          createdAt: DateTime.now().toUtc(),
        );

    final BookmarkModel updated = existing.copyWith(
      title: title.trim().isEmpty ? existing.title : title.trim(),
      lessonId: lessonId ?? existing.lessonId,
    );

    _bookmarks.removeWhere(
      (BookmarkModel b) => b.bookPath == bookPath && b.pageNumber == pageNumber,
    );
    _bookmarks.insert(0, updated);

    await _persistBookmarks(
      action: 'BookmarkService.addBookmark',
      reason: reason,
      metadata: updated.toJson(),
    );

    notifyListeners();
    return updated;
  }

  /// Removes a bookmark by its ID and persists the updated collection.
  Future<void> removeBookmark(
    String bookmarkId, {
    required String reason,
  }) async {
    final int removedCount = _bookmarks.length;
    _bookmarks.removeWhere((BookmarkModel b) => b.id == bookmarkId);

    if (_bookmarks.length == removedCount) {
      AppLogger.logError(
        action: 'BookmarkService.removeBookmark.notFound',
        reason: 'Bookmark ID "$bookmarkId" was not found for removal ($reason)',
      );
      return;
    }

    await _persistBookmarks(
      action: 'BookmarkService.removeBookmark',
      reason: reason,
      metadata: <String, dynamic>{
        'removedBookmarkId': bookmarkId,
        'remainingCount': _bookmarks.length,
      },
    );

    notifyListeners();
  }

  /// Toggles bookmark state for the specified book and page.
  Future<bool> toggleBookmarkForPage({
    required String bookPath,
    required int pageNumber,
    required String defaultTitle,
    String? lessonId,
    required String reason,
  }) async {
    final BookmarkModel? existing = findBookmark(bookPath, pageNumber);
    if (existing != null) {
      await removeBookmark(
        existing.id,
        reason: 'Toggled off existing bookmark on $bookPath page $pageNumber ($reason)',
      );
      return false;
    } else {
      await addBookmark(
        bookPath: bookPath,
        pageNumber: pageNumber,
        title: defaultTitle,
        lessonId: lessonId,
        reason: 'Toggled on new bookmark on $bookPath page $pageNumber ($reason)',
      );
      return true;
    }
  }

  Future<void> _persistBookmarks({
    required String action,
    required String reason,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final SharedPreferences prefs = await _getPrefs(reason: reason);
      final String encoded = jsonEncode(
        _bookmarks.map((BookmarkModel b) => b.toJson()).toList(),
      );
      await prefs.setString(AppConstants.prefBookmarksJson, encoded);

      AppLogger.logPersist(
        action: action,
        reason: reason,
        metadata: metadata,
      );
    } catch (error, stackTrace) {
      AppLogger.logError(
        action: '$action.persistFailed',
        reason: 'Failed to persist bookmarks to SharedPreferences ($reason)',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
