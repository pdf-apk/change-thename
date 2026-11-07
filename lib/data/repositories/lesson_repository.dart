// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Data Layer ONLY (`lib/data/repositories/`).
// UI/Presentation agents working in `lib/presentation/` MUST NOT modify this file.
// ============================================================================

import 'dart:convert';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import '../../core/constants/app_constants.dart';
import '../../core/logging/app_logger.dart';
import '../models/lesson_model.dart';

class LessonRepository {
  final AssetBundle _assetBundle;
  final String _assetPath;

  LessonRepository({
    AssetBundle? assetBundle,
    String assetPath = AppConstants.lessonsJsonPath,
  })  : _assetBundle = assetBundle ?? rootBundle,
        _assetPath = assetPath;

  /// Loads and deserializes the lessons manifest from `assets/data/lessons.json`.
  Future<List<LessonModel>> loadLessons({required String reason}) async {
    AppLogger.logLoad(
      action: 'LessonRepository.loadLessons.start',
      reason: reason,
      metadata: <String, dynamic>{
        'assetPath': _assetPath,
      },
    );

    try {
      final String rawJsonString = await _assetBundle.loadString(_assetPath);

      AppLogger.logLoad(
        action: 'LessonRepository.loadLessons.assetReadSuccess',
        reason: 'Successfully read raw UTF-8 string from asset bundle ($_assetPath)',
        metadata: <String, dynamic>{
          'byteLength': rawJsonString.length,
        },
      );

      final dynamic decodedJson = jsonDecode(rawJsonString);
      if (decodedJson is! List<dynamic>) {
        throw const FormatException(
          'Expected top-level JSON array in lessons manifest, but received non-List type.',
        );
      }

      final List<LessonModel> lessons = <LessonModel>[];
      for (int index = 0; index < decodedJson.length; index++) {
        final dynamic item = decodedJson[index];
        if (item is! Map<String, dynamic>) {
          throw FormatException(
            'Lesson entry at index $index is not a valid JSON object.',
          );
        }
        lessons.add(LessonModel.fromJson(item));
      }

      final Set<String> distinctBooks = lessons.map((LessonModel l) => l.bookPath).toSet();

      AppLogger.logLoad(
        action: 'LessonRepository.loadLessons.complete',
        reason: 'Deserialized ${lessons.length} lessons across ${distinctBooks.length} PDF books ($reason)',
        metadata: <String, dynamic>{
          'lessonCount': lessons.length,
          'distinctBooks': distinctBooks.toList(),
          'lessonIds': lessons.map((LessonModel l) => l.id).toList(),
        },
      );

      return List<LessonModel>.unmodifiable(lessons);
    } catch (error, stackTrace) {
      AppLogger.logError(
        action: 'LessonRepository.loadLessons.failed',
        reason: 'Failed while loading or parsing $_assetPath (caller reason: $reason)',
        error: error,
        stackTrace: stackTrace,
        metadata: <String, dynamic>{
          'assetPath': _assetPath,
        },
      );
      rethrow;
    }
  }
}
