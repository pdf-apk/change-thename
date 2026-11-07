// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Plug-and-Play Modular Application Entrypoint (`lib/main.dart`).
// Wires Data (`LessonRepository`, `UserProgressService`, `LessonBuilderService`,
// `BookmarkService`), Logic (`ThemeController`, `PdfReaderController`), and
// Presentation (`StubScreen`) cleanly via `MultiProvider` so future modules
// (quizzes, highlights, voice notes) can be plugged in without refactoring core classes.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/logging/app_logger.dart';
import 'data/models/lesson_model.dart';
import 'data/repositories/lesson_repository.dart';
import 'data/services/bookmark_service.dart';
import 'data/services/lesson_builder_service.dart';
import 'data/services/user_progress_service.dart';
import 'logic/controllers/pdf_reader_controller.dart';
import 'logic/controllers/theme_controller.dart';
import 'presentation/stub_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppLogger.logLoad(
    action: 'main.bootstrap',
    reason:
        'Application process started; initializing Phase 2 modular PDF reader services',
  );

  // 1. Core Data Repositories & Services
  final LessonRepository lessonRepository = LessonRepository();
  final UserProgressService userProgressService = UserProgressService();
  final LessonBuilderService lessonBuilderService = LessonBuilderService(
    lessonRepository: lessonRepository,
  );
  final BookmarkService bookmarkService = BookmarkService();

  // 2. Logic Controllers
  final ThemeController themeController = ThemeController();
  final PdfReaderController pdfReaderController = PdfReaderController(
    lessonRepository: lessonRepository,
    userProgressService: userProgressService,
  );

  // 3. Initialize Services in Sequence with Explicit Audit Reasons
  await themeController.initialize(
    reason: 'Cold start theme restoration from main()',
  );

  final List<LessonModel> calibratedCatalog =
      await lessonBuilderService.initialize(
    reason: 'Cold start lesson catalog & local calibration load from main()',
  );

  await bookmarkService.initialize(
    reason: 'Cold start bookmarks restoration from main()',
  );

  await pdfReaderController.initialize(
    initialCatalog: calibratedCatalog,
    reason: 'Cold start PDF reader initialization with calibrated catalog from main()',
  );

  // 4. Plug-and-Play MultiProvider Registration
  runApp(
    MultiProvider(
      providers: [
        Provider<LessonRepository>.value(value: lessonRepository),
        Provider<UserProgressService>.value(value: userProgressService),
        ChangeNotifierProvider<LessonBuilderService>.value(
          value: lessonBuilderService,
        ),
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
      title: 'Offline PDF Reader — Phase 2',
      debugShowCheckedModeBanner: false,
      theme: themeController.materialThemeData,
      home: const StubScreen(),
    );
  }
}
