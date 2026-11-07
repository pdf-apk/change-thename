// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Data Layer ONLY (`lib/data/models/`).
// UI/Presentation agents working in `lib/presentation/` MUST NOT modify this file.
// UI agents may only import and read properties from `LessonModel`.
// ============================================================================

import 'package:flutter/foundation.dart';

@immutable
class LessonModel {
  final String id;
  final String title;
  final String bookPath;
  final int pageNumber;
  final String subject;

  const LessonModel({
    required this.id,
    required this.title,
    required this.bookPath,
    required this.pageNumber,
    required this.subject,
  });

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    final String? id = json['id'] as String?;
    final String? title = json['title'] as String?;
    final String? bookPath = json['book_path'] as String?;
    final dynamic rawPageNumber = json['page_number'];
    final String? subject = json['subject'] as String?;

    if (id == null || id.trim().isEmpty) {
      throw const FormatException('LessonModel.fromJson: Missing or empty "id" field.');
    }
    if (title == null || title.trim().isEmpty) {
      throw FormatException('LessonModel.fromJson: Missing or empty "title" for lesson "$id".');
    }
    if (bookPath == null || bookPath.trim().isEmpty) {
      throw FormatException('LessonModel.fromJson: Missing or empty "book_path" for lesson "$id".');
    }
    if (rawPageNumber is! int || rawPageNumber < 1) {
      throw FormatException(
        'LessonModel.fromJson: Invalid "page_number" ($rawPageNumber) for lesson "$id". Must be an integer >= 1.',
      );
    }
    if (subject == null || subject.trim().isEmpty) {
      throw FormatException('LessonModel.fromJson: Missing or empty "subject" for lesson "$id".');
    }

    return LessonModel(
      id: id.trim(),
      title: title.trim(),
      bookPath: bookPath.trim(),
      pageNumber: rawPageNumber,
      subject: subject.trim(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'book_path': bookPath,
      'page_number': pageNumber,
      'subject': subject,
    };
  }

  LessonModel copyWith({
    String? id,
    String? title,
    String? bookPath,
    int? pageNumber,
    String? subject,
  }) {
    return LessonModel(
      id: id ?? this.id,
      title: title ?? this.title,
      bookPath: bookPath ?? this.bookPath,
      pageNumber: pageNumber ?? this.pageNumber,
      subject: subject ?? this.subject,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LessonModel &&
        other.id == id &&
        other.title == title &&
        other.bookPath == bookPath &&
        other.pageNumber == pageNumber &&
        other.subject == subject;
  }

  @override
  int get hashCode => Object.hash(id, title, bookPath, pageNumber, subject);

  @override
  String toString() {
    return 'LessonModel(id: $id, title: $title, bookPath: $bookPath, pageNumber: $pageNumber, subject: $subject)';
  }
}
