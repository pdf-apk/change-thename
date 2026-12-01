// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Logic Layer ONLY (`lib/logic/controllers/`).
// UI/Presentation agents working in `lib/presentation/` MUST NOT modify this file.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../core/logging/app_logger.dart';

enum ReadingThemeMode {
  light,
  dark,
  sepia,
}

class ThemeController extends ChangeNotifier {
  SharedPreferences? _prefs;
  ReadingThemeMode _themeMode = ReadingThemeMode.light;

  ThemeController({SharedPreferences? sharedPreferences})
      : _prefs = sharedPreferences;

  ReadingThemeMode get themeMode => _themeMode;

  String get themeLabel {
    switch (_themeMode) {
      case ReadingThemeMode.light:
        return 'روشن (Light)';
      case ReadingThemeMode.dark:
        return 'تاریک (Dark)';
      case ReadingThemeMode.sepia:
        return 'سپیا / مطالعه (Sepia)';
    }
  }

  Color get scaffoldBackgroundColor {
    switch (_themeMode) {
      case ReadingThemeMode.light:
        return const Color(0xFFF8FAFC);
      case ReadingThemeMode.dark:
        return const Color(0xFF0F172A);
      case ReadingThemeMode.sepia:
        return const Color(0xFFF4ECD8);
    }
  }

  Color get surfaceColor {
    switch (_themeMode) {
      case ReadingThemeMode.light:
        return Colors.white;
      case ReadingThemeMode.dark:
        return const Color(0xFF1E293B);
      case ReadingThemeMode.sepia:
        return const Color(0xFFEADBC1);
    }
  }

  Color get primaryTextColor {
    switch (_themeMode) {
      case ReadingThemeMode.light:
        return const Color(0xFF0F172A);
      case ReadingThemeMode.dark:
        return const Color(0xFFF1F5F9);
      case ReadingThemeMode.sepia:
        return const Color(0xFF3B2F2F);
    }
  }

  /// Ready-to-use ColorFilter for wrapping `SfPdfViewer.asset` in UI screens.
  ColorFilter get pdfReadingColorFilter {
    switch (_themeMode) {
      case ReadingThemeMode.light:
        return const ColorFilter.mode(Colors.transparent, BlendMode.dst);
      case ReadingThemeMode.sepia:
        return const ColorFilter.mode(
          Color(0x28D4A359),
          BlendMode.multiply,
        );
      case ReadingThemeMode.dark:
        return const ColorFilter.matrix(<double>[
          -1,  0,  0, 0, 255,
           0, -1,  0, 0, 255,
           0,  0, -1, 0, 255,
           0,  0,  0, 1,   0,
        ]);
    }
  }

  ThemeData get materialThemeData {
    switch (_themeMode) {
      case ReadingThemeMode.light:
        return ThemeData(
          useMaterial3: true,
          fontFamily: 'Vazirmatn',
          brightness: Brightness.light,
          scaffoldBackgroundColor: scaffoldBackgroundColor,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0F766E),
            brightness: Brightness.light,
          ),
        );
      case ReadingThemeMode.dark:
        return ThemeData(
          useMaterial3: true,
          fontFamily: 'Vazirmatn',
          brightness: Brightness.dark,
          scaffoldBackgroundColor: scaffoldBackgroundColor,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2DD4BF),
            brightness: Brightness.dark,
          ),
        );
      case ReadingThemeMode.sepia:
        return ThemeData(
          useMaterial3: true,
          fontFamily: 'Vazirmatn',
          brightness: Brightness.light,
          scaffoldBackgroundColor: scaffoldBackgroundColor,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF8B5E3C),
            brightness: Brightness.light,
            surface: surfaceColor,
          ),
        );
    }
  }

  Future<SharedPreferences> _getPrefs({required String reason}) async {
    if (_prefs != null) return _prefs!;
    _prefs = await SharedPreferences.getInstance();
    AppLogger.logLoad(
      action: 'ThemeController.initSharedPreferences',
      reason: 'Initialized SharedPreferences for ThemeController ($reason)',
    );
    return _prefs!;
  }

  Future<void> initialize({required String reason}) async {
    try {
      final SharedPreferences prefs = await _getPrefs(reason: reason);
      final String? storedMode =
          prefs.getString(AppConstants.prefReadingThemeMode);

      if (storedMode != null) {
        _themeMode = ReadingThemeMode.values.firstWhere(
          (ReadingThemeMode m) => m.name == storedMode,
          orElse: () => ReadingThemeMode.light,
        );
      }

      AppLogger.logLoad(
        action: 'ThemeController.initialize',
        reason: 'Restored reading theme mode "${_themeMode.name}" ($reason)',
        metadata: <String, dynamic>{
          'themeMode': _themeMode.name,
        },
      );
      notifyListeners();
    } catch (error, stackTrace) {
      AppLogger.logError(
        action: 'ThemeController.initialize.failed',
        reason: 'Failed to load persisted reading theme ($reason)',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> setThemeMode(
    ReadingThemeMode mode, {
    required String reason,
  }) async {
    if (_themeMode == mode) return;
    final ReadingThemeMode previous = _themeMode;
    _themeMode = mode;
    notifyListeners();

    try {
      final SharedPreferences prefs = await _getPrefs(reason: reason);
      await prefs.setString(AppConstants.prefReadingThemeMode, mode.name);

      AppLogger.logPersist(
        action: 'ThemeController.setThemeMode',
        reason: reason,
        metadata: <String, dynamic>{
          'previousTheme': previous.name,
          'newTheme': mode.name,
        },
      );
    } catch (error, stackTrace) {
      AppLogger.logError(
        action: 'ThemeController.setThemeMode.failed',
        reason: 'Failed to persist theme mode "${mode.name}" ($reason)',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> cycleThemeMode({required String reason}) async {
    final int nextIndex =
        (_themeMode.index + 1) % ReadingThemeMode.values.length;
    final ReadingThemeMode nextMode = ReadingThemeMode.values[nextIndex];
    await setThemeMode(nextMode, reason: reason);
  }
}
