// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Plug-and-Play Modular Application Entrypoint (`lib/main.dart`).
// Wires Data (`LessonRepository`, `UserProgressService`, `BookmarkService`),
// Logic (`ThemeController`, `PdfReaderController`), and Presentation
// (`StubScreen`) cleanly via `MultiProvider`.
// Lessons and PDF assets are bundled at build-time (read-only in the app).
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/logging/app_logger.dart';
import 'data/repositories/lesson_repository.dart';
import 'data/services/bookmark_service.dart';
import 'data/services/user_progress_service.dart';
import 'logic/controllers/pdf_reader_controller.dart';
import 'logic/controllers/theme_controller.dart';
import 'presentation/stub_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppLogger.logLoad(
    action: 'main.bootstrap',
    reason:
        'Application process started; initializing offline PDF reader architecture',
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

  // 3. Initialize Services in Sequence with Explicit Audit Reasons
  await themeController.initialize(
    reason: 'Cold start theme restoration from main()',
  );

  await bookmarkService.initialize(
    reason: 'Cold start bookmarks restoration from main()',
  );

  await pdfReaderController.initialize(
    reason: 'Cold start PDF reader initialization with bundled lessons catalog from main()',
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
      title: 'Offline PDF Reader',
      debugShowCheckedModeBanner: false,
      theme: themeController.materialThemeData,
      home: const StubScreen(),
    );
  }
}
