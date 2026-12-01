// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Data Layer ONLY (`lib/data/services/`).
// On-demand GitHub Releases update checker (never runs automatically offline;
// only invoked when user explicitly taps "بررسی بروزرسانی").
// ============================================================================

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_constants.dart';
import '../../core/logging/app_logger.dart';

@immutable
class AppUpdateCheckResult {
  final bool hasUpdate;
  final String currentVersion;
  final String latestVersion;
  final String releaseNotes;
  final String downloadUrl;
  final String? errorMessage;

  const AppUpdateCheckResult({
    required this.hasUpdate,
    required this.currentVersion,
    required this.latestVersion,
    required this.releaseNotes,
    required this.downloadUrl,
    this.errorMessage,
  });

  bool get isError => errorMessage != null;
}

class AppUpdateService {
  static final RegExp _semverPattern = RegExp(r'(\d+)\.(\d+)\.(\d+)');

  /// Checks GitHub Releases API for a newer APK version.
  Future<AppUpdateCheckResult> checkForUpdates({
    required String reason,
  }) async {
    AppLogger.logLoad(
      action: 'AppUpdateService.checkForUpdates.start',
      reason: reason,
    );

    HttpClient? client;
    try {
      client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 8);

      final Uri uri = Uri.parse(AppConstants.githubLatestReleaseApiUrl);
      final HttpClientRequest request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
      request.headers.set(HttpHeaders.userAgentHeader, 'TafsirAyatDahom-App');

      final HttpClientResponse response = await request.close().timeout(
        const Duration(seconds: 10),
      );

      final String body = await response.transform(utf8.decoder).join();
      if (response.statusCode != 200) {
        return AppUpdateCheckResult(
          hasUpdate: false,
          currentVersion: AppConstants.appVersion,
          latestVersion: AppConstants.appVersion,
          releaseNotes: '',
          downloadUrl: AppConstants.githubLatestReleasePageUrl,
          errorMessage: 'خطا در ارتباط با سرور گیت‌هاب (کد ${response.statusCode}).',
        );
      }

      final dynamic decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        return const AppUpdateCheckResult(
          hasUpdate: false,
          currentVersion: AppConstants.appVersion,
          latestVersion: AppConstants.appVersion,
          releaseNotes: '',
          downloadUrl: AppConstants.githubLatestReleasePageUrl,
          errorMessage: 'پاسخ نامعتبر از سرور دریافت شد.',
        );
      }

      final String releaseName = (decoded['name'] as String?) ?? '';
      final String releaseTag = (decoded['tag_name'] as String?) ?? '';
      final String releaseBody = (decoded['body'] as String?) ?? '';
      final String htmlUrl = (decoded['html_url'] as String?) ??
          AppConstants.githubLatestReleasePageUrl;

      String downloadUrl = htmlUrl;
      final dynamic rawAssets = decoded['assets'];
      if (rawAssets is List) {
        for (final dynamic asset in rawAssets) {
          if (asset is Map<String, dynamic>) {
            final String name = (asset['name'] as String?) ?? '';
            final String assetUrl =
                (asset['browser_download_url'] as String?) ?? '';
            if (name.toLowerCase().endsWith('.apk') && assetUrl.isNotEmpty) {
              downloadUrl = assetUrl;
              break;
            }
          }
        }
      }

      final String latestVersion = _extractVersion(
            '$releaseName $releaseTag $releaseBody',
          ) ??
          AppConstants.appVersion;

      final bool hasUpdate =
          _compareSemver(latestVersion, AppConstants.appVersion) > 0;

      AppLogger.logLoad(
        action: 'AppUpdateService.checkForUpdates.done',
        reason: 'Checked GitHub Releases ($reason)',
        metadata: <String, dynamic>{
          'currentVersion': AppConstants.appVersion,
          'latestVersion': latestVersion,
          'hasUpdate': hasUpdate,
        },
      );

      return AppUpdateCheckResult(
        hasUpdate: hasUpdate,
        currentVersion: AppConstants.appVersion,
        latestVersion: latestVersion,
        releaseNotes: releaseBody.trim(),
        downloadUrl: downloadUrl,
      );
    } catch (error, stackTrace) {
      AppLogger.logError(
        action: 'AppUpdateService.checkForUpdates.error',
        reason: 'Update check failed ($reason)',
        error: error,
        stackTrace: stackTrace,
      );
      return const AppUpdateCheckResult(
        hasUpdate: false,
        currentVersion: AppConstants.appVersion,
        latestVersion: AppConstants.appVersion,
        releaseNotes: '',
        downloadUrl: AppConstants.githubLatestReleasePageUrl,
        errorMessage:
            'اتصال به اینترنت برقرار نشد. لطفاً اینترنت گوشی را بررسی کنید و دوباره تلاش کنید.',
      );
    } finally {
      client?.close(force: true);
    }
  }

  Future<bool> openDownloadUrl(String url) async {
    try {
      final Uri uri = Uri.parse(url);
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static String? _extractVersion(String source) {
    final RegExpMatch? match = _semverPattern.firstMatch(source);
    return match?.group(0);
  }

  static int _compareSemver(String a, String b) {
    final List<int> partsA = a
        .split('.')
        .map((String s) => int.tryParse(s) ?? 0)
        .toList(growable: false);
    final List<int> partsB = b
        .split('.')
        .map((String s) => int.tryParse(s) ?? 0)
        .toList(growable: false);

    final int maxLen =
        partsA.length > partsB.length ? partsA.length : partsB.length;
    for (int i = 0; i < maxLen; i++) {
      final int va = i < partsA.length ? partsA[i] : 0;
      final int vb = i < partsB.length ? partsB[i] : 0;
      if (va != vb) return va.compareTo(vb);
    }
    return 0;
  }
}
