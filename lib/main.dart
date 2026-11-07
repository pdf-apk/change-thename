// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Application entrypoint wiring Data (`LessonRepository`, `UserProgressService`),
// Logic (`PdfReaderController`), and Presentation (`StubScreen`).
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/logging/app_logger.dart';
import 'data/repositories/lesson_repository.dart';
import 'data/services/user_progress_service.dart';
import 'logic/controllers/pdf_reader_controller.dart';
import 'presentation/stub_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppLogger.logLoad(
    action: 'main.bootstrap',
    reason: 'Application process started; initializing offline PDF reader dependencies',
  );

  final LessonRepository lessonRepository = LessonRepository();
  final UserProgressService userProgressService = UserProgressService();

  final PdfReaderController pdfReaderController = PdfReaderController(
    lessonRepository: lessonRepository,
    userProgressService: userProgressService,
  );

  await pdfReaderController.initialize(
    reason: 'Cold start bootstrap from main()',
  );

  runApp(
    MultiProvider(
      providers: [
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
    return MaterialApp(
      title: 'Offline PDF Reader',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F172A)),
        useMaterial3: true,
      ),
      home: const StubScreen(),
    );
  }
}
