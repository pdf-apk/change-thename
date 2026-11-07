// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Data & Core Layer ONLY (`lib/core/`).
// UI/Presentation agents working in `lib/presentation/` MUST NOT modify this file.
// ============================================================================

class AppConstants {
  AppConstants._();

  // Asset Paths
  static const String lessonsJsonPath = 'assets/data/lessons.json';
  static const String defaultBook1Path = 'assets/pdfs/book1.pdf';
  static const String defaultBook2Path = 'assets/pdfs/book2.pdf';

  // SharedPreferences Storage Keys
  static const String prefLastLessonId = 'last_lesson_id';
  static const String prefLastBookPath = 'last_book_path';
  static const String prefLastPageNumber = 'last_page_number';

  // Default Fallbacks
  static const int defaultInitialPage = 1;
}
