// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Data & Core Layer ONLY (`lib/core/constants/`).
// UI/Presentation agents working in `lib/presentation/` MUST NOT modify this file.
// ============================================================================

class AppConstants {
  AppConstants._();

  // Asset Paths (Bundled offline PDFs & lessons manifest)
  static const String lessonsJsonPath = 'assets/data/lessons.json';
  static const String defaultBook1Path = 'assets/pdfs/book1.pdf';
  static const String defaultBook2Path = 'assets/pdfs/book2.pdf';

  // SharedPreferences Storage Keys
  static const String prefLastLessonId = 'last_lesson_id';
  static const String prefLastBookPath = 'last_book_path';
  static const String prefLastPageNumber = 'last_page_number';
  static const String prefBookmarksJson = 'user_bookmarks_json';
  static const String prefReadingThemeMode = 'reading_theme_mode';

  // Default Fallbacks & Zoom Bounds
  static const int defaultInitialPage = 1;
  static const double defaultZoomLevel = 1.0;
  static const double minZoomLevel = 1.0;
  static const double maxZoomLevel = 3.0;
  static const double zoomStep = 0.25;
}
