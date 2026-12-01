// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Presentation / UI Layer ONLY (`lib/presentation/widgets/`).
// Glassmorphic Search Bar wired strictly to `PdfReaderController` search APIs.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../logic/controllers/pdf_reader_controller.dart';
import 'glass_container.dart';

class ReaderSearchBar extends StatefulWidget {
  final GlassThemePalette palette;
  final VoidCallback onClose;

  const ReaderSearchBar({
    super.key,
    required this.palette,
    required this.onClose,
  });

  @override
  State<ReaderSearchBar> createState() => _ReaderSearchBarState();
}

class _ReaderSearchBarState extends State<ReaderSearchBar> {
  late final TextEditingController _textController;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    final PdfReaderController controller = context.read<PdfReaderController>();
    _textController = TextEditingController(text: controller.searchQuery);
    _focusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _executeSearch() {
    final String query = _textController.text.trim();
    context.read<PdfReaderController>().searchText(
          query,
          reason: 'User submitted search query "$query" from Glass Search Bar',
        );
  }

  void _handleClose() {
    context.read<PdfReaderController>().clearSearch(
          reason: 'User closed Glass Search Bar',
        );
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final PdfReaderController pdfController =
        context.watch<PdfReaderController>();
    final GlassThemePalette palette = widget.palette;
    final bool hasQuery = pdfController.searchQuery.isNotEmpty;

    return GlassContainer(
      palette: palette,
      enableBlur: false,
      borderRadius: BorderRadius.circular(16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.search_rounded,
                size: 20,
                color: palette.accent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _textController,
                  focusNode: _focusNode,
                  textInputAction: TextInputAction.search,
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText: 'جستجو در متن کتاب...',
                    hintStyle: TextStyle(
                      color: palette.textSecondary.withAlpha(170),
                      fontSize: 13.5,
                    ),
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 6),
                  ),
                  onSubmitted: (_) => _executeSearch(),
                ),
              ),
              const SizedBox(width: 6),
              FilledButton(
                onPressed: _executeSearch,
                style: FilledButton.styleFrom(
                  backgroundColor: palette.accent,
                  foregroundColor: palette.accentForeground,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  minimumSize: const Size(0, 34),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'جستجو',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 6),
              GlassIconButton(
                icon: Icons.close_rounded,
                tooltip: 'بستن جستجو',
                onPressed: _handleClose,
                palette: palette,
                size: 34,
              ),
            ],
          ),
          if (hasQuery) ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Divider(
                height: 1,
                color: palette.glassBorder.withAlpha(110),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    pdfController.isSearching
                        ? 'در حال جستجو...'
                        : (pdfController.hasSearchMatches
                            ? 'نتیجه ${pdfController.currentSearchMatchIndex} از ${pdfController.totalSearchMatchesCount} برای «${pdfController.searchQuery}»'
                            : 'موردی برای «${pdfController.searchQuery}» یافت نشد'),
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                GlassIconButton(
                  icon: Icons.keyboard_arrow_up_rounded,
                  tooltip: 'نتیجه قبلی',
                  palette: palette,
                  size: 32,
                  onPressed: pdfController.hasSearchMatches
                      ? () => context.read<PdfReaderController>().prevMatch(
                            reason: 'User tapped Previous Match in Glass Search Bar',
                          )
                      : null,
                ),
                const SizedBox(width: 6),
                GlassIconButton(
                  icon: Icons.keyboard_arrow_down_rounded,
                  tooltip: 'نتیجه بعدی',
                  palette: palette,
                  size: 32,
                  onPressed: pdfController.hasSearchMatches
                      ? () => context.read<PdfReaderController>().nextMatch(
                            reason: 'User tapped Next Match in Glass Search Bar',
                          )
                      : null,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
