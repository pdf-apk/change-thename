// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Plug-and-Play Modular Application Entrypoint (`lib/main.dart`).
// Wires Data (`LessonRepository`, `UserProgressService`, `BookmarkService`),
// Logic (`ThemeController`, `PdfReaderController`), and Presentation
// (`HomeScreen` -> lazy `StubScreen` PDF Reader) cleanly via `MultiProvider`.
// No PDF is preloaded on startup — app launches instantaneously into HomeScreen.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_constants.dart';
import 'core/logging/app_logger.dart';
import 'data/repositories/lesson_repository.dart';
import 'data/services/bookmark_service.dart';
import 'data/services/user_progress_service.dart';
import 'logic/controllers/pdf_reader_controller.dart';
import 'logic/controllers/theme_controller.dart';
import 'presentation/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppLogger.logLoad(
    action: 'main.bootstrap',
    reason:
        'Application process started; initializing lightweight metadata without preloading PDFs',
  );

  // 1. Core Data Repositories & Services
  final LessonRepository lessonRepository = LessonRepository();
  final UserProgressService userProgressService = UserProgressService();
  final BookmarkService bookmarkService = BookmarkService();

  // 2. Logic Controllers
  final ThemeController themeController = ThemeController();
  final PdfReaderController pdfReaderController = PdfReaderController(
    lessonRepository: lessonRepository,
    userProgressService: userProgressService,
  );

  // 3. Initialize Metadata Services in Sequence (instant, zero PDF decoding)
  await themeController.initialize(
    reason: 'Cold start theme restoration from main()',
  );

  await bookmarkService.initialize(
    reason: 'Cold start bookmarks restoration from main()',
  );

  await pdfReaderController.initialize(
    reason: 'Cold start lessons.json catalog load (lazy PDF mode) from main()',
  );

  // 4. Plug-and-Play MultiProvider Registration
  runApp(
    MultiProvider(
      providers: [
        Provider<LessonRepository>.value(value: lessonRepository),
        Provider<UserProgressService>.value(value: userProgressService),
        ChangeNotifierProvider<BookmarkService>.value(
          value: bookmarkService,
        ),
        ChangeNotifierProvider<ThemeController>.value(
          value: themeController,
        ),
        ChangeNotifierProvider<PdfReaderController>.value(
          value: pdfReaderController,
        ),
      ],
      child: const OfflinePdfReaderApp(),
    ),
  );
}

class OfflinePdfReaderApp extends StatelessWidget {
  const OfflinePdfReaderApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = context.watch<ThemeController>();

    return MaterialApp(
      title: AppConstants.appDisplayName,
      debugShowCheckedModeBanner: false,
      theme: themeController.materialThemeData,
      home: const HomeScreen(),
    );
  }
}
