// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Data Layer ONLY (`lib/data/services/`).
// UI/Presentation agents working in `lib/presentation/` MUST NOT modify this file.
// ============================================================================

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../core/logging/app_logger.dart';
import '../models/lesson_model.dart';
import '../repositories/lesson_repository.dart';

class LessonBuilderService extends ChangeNotifier {
  final LessonRepository _lessonRepository;
  SharedPreferences? _prefs;

  List<LessonModel> _assetDefaultLessons = <LessonModel>[];
  List<LessonModel> _lessons = <LessonModel>[];
  bool _hasLocalOverrides = false;

  LessonBuilderService({
    required LessonRepository lessonRepository,
    SharedPreferences? sharedPreferences,
  })  : _lessonRepository = lessonRepository,
        _prefs = sharedPreferences;

  List<LessonModel> get lessons => List<LessonModel>.unmodifiable(_lessons);
  bool get hasLocalOverrides => _hasLocalOverrides;

  Future<SharedPreferences> _getPrefs({required String reason}) async {
    if (_prefs != null) return _prefs!;
    _prefs = await SharedPreferences.getInstance();
    AppLogger.logLoad(
      action: 'LessonBuilderService.initSharedPreferences',
      reason: 'Initialized SharedPreferences for LessonBuilderService ($reason)',
    );
    return _prefs!;
  }

  /// Loads default lessons from `assets/data/lessons.json` and overlays any local calibration overrides.
  Future<List<LessonModel>> initialize({required String reason}) async {
    AppLogger.logLoad(
      action: 'LessonBuilderService.initialize.start',
      reason: reason,
    );

    try {
      _assetDefaultLessons = await _lessonRepository.loadLessons(
        reason: 'Load baseline lessons manifest for LessonBuilderService ($reason)',
      );

      final SharedPreferences prefs = await _getPrefs(reason: reason);
      final String? overrideJson =
          prefs.getString(AppConstants.prefLessonOverridesJson);

      if (overrideJson != null && overrideJson.trim().isNotEmpty) {
        final dynamic decoded = jsonDecode(overrideJson);
        if (decoded is List<dynamic>) {
          final List<LessonModel> loadedOverrides = <LessonModel>[];
          for (final dynamic item in decoded) {
            if (item is Map<String, dynamic>) {
              loadedOverrides.add(LessonModel.fromJson(item));
            }
          }
          if (loadedOverrides.isNotEmpty) {
            _lessons = loadedOverrides;
            _hasLocalOverrides = true;
            AppLogger.logLoad(
              action: 'LessonBuilderService.initialize.overridesApplied',
              reason:
                  'Applied ${_lessons.length} locally calibrated lessons from SharedPreferences ($reason)',
              metadata: <String, dynamic>{
                'lessonCount': _lessons.length,
                'hasLocalOverrides': true,
              },
            );
            notifyListeners();
            return lessons;
          }
        }
      }

      _lessons = List<LessonModel>.from(_assetDefaultLessons);
      _hasLocalOverrides = false;
      notifyListeners();
      return lessons;
    } catch (error, stackTrace) {
      AppLogger.logError(
        action: 'LessonBuilderService.initialize.failed',
        reason: 'Failed to initialize LessonBuilderService ($reason)',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Adds a new lesson or updates an existing lesson with matching `id`, then saves to SharedPreferences.
  Future<LessonModel> saveOrUpdateLesson({
    required String id,
    required String title,
    required String bookPath,
    required int pageNumber,
    int? endPage,
    required String subject,
    required String reason,
  }) async {
    if (pageNumber < 1) {
      throw ArgumentError.value(
        pageNumber,
        'pageNumber',
        'Start page number must be >= 1.',
      );
    }
    if (endPage != null && endPage < pageNumber) {
      throw ArgumentError.value(
        endPage,
        'endPage',
        'End page ($endPage) cannot be less than start page ($pageNumber).',
      );
    }

    final LessonModel updatedLesson = LessonModel(
      id: id.trim(),
      title: title.trim(),
      bookPath: bookPath.trim(),
      pageNumber: pageNumber,
      endPage: endPage,
      subject: subject.trim(),
    );

    final int existingIndex =
        _lessons.indexWhere((LessonModel item) => item.id == updatedLesson.id);
    final bool isUpdate = existingIndex >= 0;

    if (isUpdate) {
      _lessons[existingIndex] = updatedLesson;
    } else {
      _lessons.add(updatedLesson);
    }

    _hasLocalOverrides = true;
    await _persistOverrides(
      action: isUpdate
          ? 'LessonBuilderService.updateLesson'
          : 'LessonBuilderService.addLesson',
      reason: reason,
      metadata: updatedLesson.toJson(),
    );

    notifyListeners();
    return updatedLesson;
  }

  /// Quick helper to set a lesson's start page or end page to the currently viewed PDF page.
  Future<LessonModel?> calibrateLessonPageBoundary({
    required String lessonId,
    int? newStartPage,
    int? newEndPage,
    required String reason,
  }) async {
    final int index =
        _lessons.indexWhere((LessonModel item) => item.id == lessonId);
    if (index < 0) {
      AppLogger.logError(
        action: 'LessonBuilderService.calibrateLessonPageBoundary.notFound',
        reason: 'Lesson ID "$lessonId" not found during page calibration ($reason)',
      );
      return null;
    }

    final LessonModel current = _lessons[index];
    final int resolvedStart = newStartPage ?? current.pageNumber;
    int? resolvedEnd = newEndPage ?? current.endPage;

    if (resolvedEnd != null && resolvedEnd < resolvedStart) {
      resolvedEnd = resolvedStart;
    }

    return saveOrUpdateLesson(
      id: current.id,
      title: current.title,
      bookPath: current.bookPath,
      pageNumber: resolvedStart,
      endPage: resolvedEnd,
      subject: current.subject,
      reason: reason,
    );
  }

  /// Resets local overrides back to the bundled `assets/data/lessons.json` defaults.
  Future<List<LessonModel>> resetOverridesToDefaults({
    required String reason,
  }) async {
    try {
      final SharedPreferences prefs = await _getPrefs(reason: reason);
      await prefs.remove(AppConstants.prefLessonOverridesJson);
      _lessons = List<LessonModel>.from(_assetDefaultLessons);
      _hasLocalOverrides = false;

      AppLogger.logPersist(
        action: 'LessonBuilderService.resetOverridesToDefaults',
        reason: reason,
        metadata: <String, dynamic>{
          'restoredLessonCount': _lessons.length,
        },
      );

      notifyListeners();
      return lessons;
    } catch (error, stackTrace) {
      AppLogger.logError(
        action: 'LessonBuilderService.resetOverridesToDefaults.failed',
        reason: 'Failed to clear lesson overrides ($reason)',
        error: error,
        stackTrace: stackTrace,
      );
      return lessons;
    }
  }

  /// Generates the clean, formatted JSON string for `assets/data/lessons.json`,
  /// logs it via `AppLogger`, and copies it to the system clipboard.
  Future<String> exportJsonString({
    bool copyToClipboard = true,
    required String reason,
  }) async {
    final List<Map<String, dynamic>> rawList =
        _lessons.map((LessonModel l) => l.toJson()).toList();
    const JsonEncoder encoder = JsonEncoder.withIndent('  ');
    final String formattedJson = encoder.convert(rawList);

    if (copyToClipboard) {
      try {
        await Clipboard.setData(ClipboardData(text: formattedJson));
      } catch (error, stackTrace) {
        AppLogger.logError(
          action: 'LessonBuilderService.exportJsonString.clipboardWarning',
          reason: 'Could not copy exported JSON to system clipboard ($reason)',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }

    AppLogger.logPersist(
      action: 'LessonBuilderService.exportJsonString',
      reason: reason,
      metadata: <String, dynamic>{
        'lessonCount': _lessons.length,
        'copiedToClipboard': copyToClipboard,
        'jsonPreviewLength': formattedJson.length,
      },
    );

    debugPrint('================ EXPORTED lessons.json ================\n$formattedJson\n=======================================================');
    return formattedJson;
  }

  Future<void> _persistOverrides({
    required String action,
    required String reason,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final SharedPreferences prefs = await _getPrefs(reason: reason);
      final String encoded = jsonEncode(
        _lessons.map((LessonModel l) => l.toJson()).toList(),
      );
      await prefs.setString(AppConstants.prefLessonOverridesJson, encoded);

      AppLogger.logPersist(
        action: action,
        reason: reason,
        metadata: metadata,
      );
    } catch (error, stackTrace) {
      AppLogger.logError(
        action: '$action.persistFailed',
        reason: 'Failed to save lesson overrides to SharedPreferences ($reason)',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
