// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Presentation / UI Layer (`lib/presentation/`).
// This is the single smoke-test / stub screen verifying that data loading,
// lesson switching, PDF document swapping, page jumping, and structured
// audit logging execute cleanly without modifying `lib/data/` or `lib/logic/`.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../core/logging/app_logger.dart';
import '../data/models/lesson_model.dart';
import '../logic/controllers/pdf_reader_controller.dart';

class StubScreen extends StatefulWidget {
  const StubScreen({super.key});

  @override
  State<StubScreen> createState() => _StubScreenState();
}

class _StubScreenState extends State<StubScreen> {
  final TextEditingController _pageInputController = TextEditingController(text: '5');

  @override
  void dispose() {
    _pageInputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PdfReaderController controller = context.watch<PdfReaderController>();
    final LessonModel? activeLesson = controller.activeLesson;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline PDF Reader — Architecture Smoke Test'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Reload Lessons Manifest',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<PdfReaderController>().initialize(
                    reason: 'Manual smoke-test reload button pressed in StubScreen AppBar',
                  );
            },
          ),
        ],
      ),
      body: controller.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // 1. Top Control Strip: Lesson Selector & Explicit Page Jump Controls
                Container(
                  padding: const EdgeInsets.all(12),
                  color: Colors.blueGrey.shade900,
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      // Lesson Selector Dropdown
                      DropdownButton<String>(
                        dropdownColor: Colors.blueGrey.shade800,
                        style: const TextStyle(color: Colors.white),
                        value: activeLesson?.id,
                        hint: const Text(
                          'Select Lesson',
                          style: TextStyle(color: Colors.white70),
                        ),
                        items: controller.lessons.map((LessonModel lesson) {
                          return DropdownMenuItem<String>(
                            value: lesson.id,
                            child: Text(
                              '${lesson.title} (${lesson.subject} — p.${lesson.pageNumber})',
                            ),
                          );
                        }).toList(),
                        onChanged: (String? selectedId) {
                          if (selectedId == null) return;
                          final LessonModel targetLesson = controller.lessons.firstWhere(
                            (LessonModel l) => l.id == selectedId,
                          );
                          context.read<PdfReaderController>().selectLesson(
                                targetLesson,
                                reason:
                                    'Smoke-test user selected lesson "${targetLesson.id}" from StubScreen dropdown',
                              );
                        },
                      ),

                      // Page Number Input
                      SizedBox(
                        width: 90,
                        child: TextField(
                          controller: _pageInputController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            labelText: 'Page #',
                            labelStyle: TextStyle(color: Colors.white70),
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),

                      // Jump To Page Button
                      ElevatedButton.icon(
                        icon: const Icon(Icons.find_in_page_outlined),
                        label: const Text('Jump to Page'),
                        onPressed: () {
                          final int? parsedPage =
                              int.tryParse(_pageInputController.text.trim());
                          if (parsedPage == null) {
                            AppLogger.logError(
                              action: 'StubScreen.jumpToPage.parseError',
                              reason:
                                  'Smoke-test page input "${_pageInputController.text}" is not a valid integer',
                            );
                            setState(() {});
                            return;
                          }
                          context.read<PdfReaderController>().jumpToPage(
                                parsedPage,
                                reason:
                                    'Smoke-test manual jump button pressed in StubScreen for page $parsedPage',
                              );
                        },
                      ),

                      // Quick +1 / -1 Page Smoke Test Buttons
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          final int prevPage =
                              (controller.currentPageNumber - 1).clamp(1, 9999);
                          context.read<PdfReaderController>().jumpToPage(
                                prevPage,
                                reason: 'Smoke-test previous page button clicked in StubScreen',
                              );
                        },
                        child: const Text('Prev Page'),
                      ),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          final int nextPage = controller.currentPageNumber + 1;
                          context.read<PdfReaderController>().jumpToPage(
                                nextPage,
                                reason: 'Smoke-test next page button clicked in StubScreen',
                              );
                        },
                        child: const Text('Next Page'),
                      ),
                    ],
                  ),
                ),

                // 2. Active State Banner
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  color: Colors.blueGrey.shade800,
                  child: Text(
                    'Active Lesson: ${activeLesson?.title ?? "None"}  |  '
                    'Book Asset: ${controller.loadedBookPath}  |  '
                    'Target/Current Page: ${controller.currentPageNumber}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                if (controller.errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.red.shade900,
                    child: Text(
                      'Error: ${controller.errorMessage}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),

                // 3. Split View: PDF Viewer (Top) + Structured Audit Log Trail (Bottom)
                Expanded(
                  flex: 3,
                  child: KeyedSubtree(
                    key: ValueKey<String>(controller.loadedBookPath),
                    child: SfPdfViewer.asset(
                      controller.loadedBookPath,
                      controller: controller.pdfViewerController,
                      onDocumentLoaded: controller.onPdfDocumentLoaded,
                      onDocumentLoadFailed: controller.onPdfDocumentLoadFailed,
                      onPageChanged: controller.onPdfPageChanged,
                    ),
                  ),
                ),

                const Divider(height: 1, thickness: 1),

                // 4. Live Structured Audit Log Console (Read-Only)
                Expanded(
                  flex: 2,
                  child: Container(
                    color: const Color(0xFF0F172A),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'STRUCTURED AUDIT TRAIL (${controller.auditLogs.length} events)',
                          style: const TextStyle(
                            color: Colors.tealAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: ListView.builder(
                            itemCount: controller.auditLogs.length,
                            itemBuilder: (BuildContext context, int index) {
                              final LogEntry entry = controller.auditLogs[
                                  controller.auditLogs.length - 1 - index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: SelectableText(
                                  entry.toFormattedConsoleBlock(),
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                    color: Color(0xFFE2E8F0),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
