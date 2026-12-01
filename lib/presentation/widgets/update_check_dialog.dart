// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Presentation / UI Layer ONLY (`lib/presentation/widgets/`).
// On-demand Update Check Dialog connected to GitHub Releases via AppUpdateService.
// ============================================================================

import 'package:flutter/material.dart';
import '../../data/services/app_update_service.dart';
import 'glass_container.dart';

Future<void> showAppUpdateDialog(
  BuildContext context,
  GlassThemePalette palette,
) async {
  final AppUpdateService updateService = AppUpdateService();

  await showDialog<void>(
    context: context,
    barrierColor: Colors.black.withAlpha(120),
    builder: (BuildContext dialogContext) {
      return _UpdateCheckDialog(
        palette: palette,
        updateService: updateService,
      );
    },
  );
}

class _UpdateCheckDialog extends StatefulWidget {
  final GlassThemePalette palette;
  final AppUpdateService updateService;

  const _UpdateCheckDialog({
    required this.palette,
    required this.updateService,
  });

  @override
  State<_UpdateCheckDialog> createState() => _UpdateCheckDialogState();
}

class _UpdateCheckDialogState extends State<_UpdateCheckDialog> {
  AppUpdateCheckResult? _result;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _runCheck();
  }

  Future<void> _runCheck() async {
    setState(() {
      _isChecking = true;
      _result = null;
    });
    final AppUpdateCheckResult result =
        await widget.updateService.checkForUpdates(
      reason: 'User tapped Check for Updates button',
    );
    if (!mounted) return;
    setState(() {
      _result = result;
      _isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final GlassThemePalette palette = widget.palette;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: GlassContainer(
          palette: palette,
          enableBlur: true,
          blurSigma: 10,
          borderRadius: BorderRadius.circular(24),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: palette.accent.withAlpha(32),
                    ),
                    child: Icon(
                      Icons.system_update_rounded,
                      color: palette.accent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'بررسی بروزرسانی برنامه',
                      style: TextStyle(
                        color: palette.textPrimary,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_isChecking)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Column(
                    children: <Widget>[
                      CircularProgressIndicator(color: palette.accent),
                      const SizedBox(height: 12),
                      Text(
                        'در حال بررسی آخرین نسخه از گیت‌هاب...',
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                )
              else if (_result!.isError)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: Colors.redAccent.withAlpha(22),
                    border: Border.all(
                      color: Colors.redAccent.withAlpha(90),
                    ),
                  ),
                  child: Text(
                    _result!.errorMessage!,
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),
                )
              else if (_result!.hasUpdate)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: palette.accent.withAlpha(24),
                        border: Border.all(
                          color: palette.accent.withAlpha(95),
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.new_releases_rounded,
                            color: palette.accentSecondary,
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'نسخه جدید v${_result!.latestVersion} آماده دانلود است! (نسخه فعلی: v${_result!.currentVersion})',
                              style: TextStyle(
                                color: palette.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'با زدن دکمه دانلود، فایل نصبی جدید دریافت می‌شود و می‌توانید آن را روی برنامه نصب کنید.',
                      style: TextStyle(
                        color: palette.textSecondary,
                        fontSize: 12.5,
                        height: 1.6,
                      ),
                    ),
                  ],
                )
              else
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: palette.accent.withAlpha(20),
                    border: Border.all(
                      color: palette.accent.withAlpha(80),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.verified_rounded,
                        color: palette.accent,
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'برنامه شما به‌روز است! (نسخه v${_result!.currentVersion})',
                          style: TextStyle(
                            color: palette.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: palette.textSecondary,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                      child: const Text('بستن'),
                    ),
                  ),
                  if (!_isChecking && _result != null && _result!.isError) ...<Widget>[
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: _runCheck,
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.accent,
                          foregroundColor: palette.accentForeground,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: const Text('تلاش مجدد'),
                      ),
                    ),
                  ] else if (!_isChecking &&
                      _result != null &&
                      _result!.hasUpdate) ...<Widget>[
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () async {
                          await widget.updateService
                              .openDownloadUrl(_result!.downloadUrl);
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.accent,
                          foregroundColor: palette.accentForeground,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        icon: const Icon(Icons.download_rounded, size: 18),
                        label: const Text(
                          'دانلود نسخه جدید',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
