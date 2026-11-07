// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Data & Core Layer ONLY (`lib/core/logging/`).
// UI/Presentation agents working in `lib/presentation/` MUST NOT modify this file.
// Every state change, navigation event, persistence operation, or error MUST
// record an explicit `reason` string for multi-agent audit traceability.
// ============================================================================

import 'dart:convert';
import 'package:flutter/foundation.dart';

enum LogEventType {
  NAVIGATE,
  LOAD,
  PERSIST,
  ERROR,
}

@immutable
class LogEntry {
  final DateTime timestamp;
  final LogEventType eventType;
  final String action;
  final String reason;
  final Map<String, dynamic>? metadata;

  const LogEntry({
    required this.timestamp,
    required this.eventType,
    required this.action,
    required this.reason,
    this.metadata,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'timestamp': timestamp.toUtc().toIso8601String(),
      'eventType': eventType.name,
      'action': action,
      'reason': reason,
      if (metadata != null && metadata!.isNotEmpty) 'metadata': metadata,
    };
  }

  String toFormattedConsoleBlock() {
    final String isoTime = timestamp.toUtc().toIso8601String();
    final String typeTag = eventType.name.padRight(8);
    final StringBuffer buffer = StringBuffer();

    buffer.writeln('┌──────────────────────────────────────────────────────────────────────────');
    buffer.writeln('│ [$isoTime] [$typeTag] ACTION: $action');
    buffer.writeln('│ REASON   : "$reason"');
    if (metadata != null && metadata!.isNotEmpty) {
      final String encodedMeta = jsonEncode(metadata);
      buffer.writeln('│ METADATA : $encodedMeta');
    }
    buffer.write('└──────────────────────────────────────────────────────────────────────────');
    return buffer.toString();
  }
}

class AppLogger {
  AppLogger._();

  static final List<LogEntry> _auditHistory = <LogEntry>[];

  /// Reactive notifier so in-app live log panels update immediately when any service logs.
  static final ValueNotifier<int> logCountNotifier = ValueNotifier<int>(0);

  /// Read-only view of all structured logs recorded during the current session.
  static List<LogEntry> get auditHistory => List<LogEntry>.unmodifiable(_auditHistory);

  /// Primary structured logging entrypoint.
  static LogEntry log({
    required LogEventType eventType,
    required String action,
    required String reason,
    Map<String, dynamic>? metadata,
  }) {
    final String normalizedReason = reason.trim().isEmpty
        ? 'UNSPECIFIED_REASON (WARNING: Callers must provide an explicit reason string)'
        : reason.trim();

    final LogEntry entry = LogEntry(
      timestamp: DateTime.now(),
      eventType: eventType,
      action: action.trim(),
      reason: normalizedReason,
      metadata: metadata,
    );

    _auditHistory.add(entry);
    logCountNotifier.value = _auditHistory.length;
    debugPrint(entry.toFormattedConsoleBlock());
    return entry;
  }

  static LogEntry logNavigate({
    required String action,
    required String reason,
    Map<String, dynamic>? metadata,
  }) {
    return log(
      eventType: LogEventType.NAVIGATE,
      action: action,
      reason: reason,
      metadata: metadata,
    );
  }

  static LogEntry logLoad({
    required String action,
    required String reason,
    Map<String, dynamic>? metadata,
  }) {
    return log(
      eventType: LogEventType.LOAD,
      action: action,
      reason: reason,
      metadata: metadata,
    );
  }

  static LogEntry logPersist({
    required String action,
    required String reason,
    Map<String, dynamic>? metadata,
  }) {
    return log(
      eventType: LogEventType.PERSIST,
      action: action,
      reason: reason,
      metadata: metadata,
    );
  }

  static LogEntry logError({
    required String action,
    required String reason,
    Object? error,
    StackTrace? stackTrace,
    Map<String, dynamic>? metadata,
  }) {
    final Map<String, dynamic> combinedMetadata = <String, dynamic>{
      if (metadata != null) ...metadata,
      if (error != null) 'error': error.toString(),
      if (stackTrace != null)
        'stackTracePreview': stackTrace.toString().split('\n').take(4).join(' | '),
    };

    return log(
      eventType: LogEventType.ERROR,
      action: action,
      reason: reason,
      metadata: combinedMetadata.isEmpty ? null : combinedMetadata,
    );
  }

  /// Clears in-memory history only when explicitly requested during test resets.
  static void clearHistoryForTesting({required String reason}) {
    _auditHistory.clear();
    logCountNotifier.value = 0;
    logLoad(
      action: 'AppLogger.clearHistoryForTesting',
      reason: reason,
    );
  }
}
