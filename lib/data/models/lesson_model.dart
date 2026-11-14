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
  final int? endPage;
  final String subject;

  const LessonModel({
    required this.id,
    required this.title,
    required this.bookPath,
    required this.pageNumber,
    this.endPage,
    required this.subject,
  });

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    final String? id = json['id'] as String?;
    final String? title = json['title'] as String?;
    final String? bookPath = json['book_path'] as String?;
    final dynamic rawPageNumber = json['page_number'];
    final dynamic rawEndPage = json['end_page'];
    final String? subject = json['subject'] as String?;

    if (id == null || id.trim().isEmpty) {
      throw const FormatException(
        'LessonModel.fromJson: Missing or empty "id" field.',
      );
    }
    if (title == null || title.trim().isEmpty) {
      throw FormatException(
        'LessonModel.fromJson: Missing or empty "title" for lesson "$id".',
      );
    }
    if (bookPath == null || bookPath.trim().isEmpty) {
      throw FormatException(
        'LessonModel.fromJson: Missing or empty "book_path" for lesson "$id".',
      );
    }

    final int? parsedPageNumber = rawPageNumber is int
        ? rawPageNumber
        : (rawPageNumber is num ? rawPageNumber.toInt() : null);

    if (parsedPageNumber == null || parsedPageNumber < 1) {
      throw FormatException(
        'LessonModel.fromJson: Invalid "page_number" ($rawPageNumber) for lesson "$id". Must be an integer >= 1.',
      );
    }

    int? parsedEndPage;
    if (rawEndPage != null) {
      final int? candidateEndPage = rawEndPage is int
          ? rawEndPage
          : (rawEndPage is num ? rawEndPage.toInt() : null);
      if (candidateEndPage == null || candidateEndPage < parsedPageNumber) {
        throw FormatException(
          'LessonModel.fromJson: Invalid "end_page" ($rawEndPage) for lesson "$id". Must be null or an integer >= page_number ($parsedPageNumber).',
        );
      }
      parsedEndPage = candidateEndPage;
    }

    if (subject == null || subject.trim().isEmpty) {
      throw FormatException(
        'LessonModel.fromJson: Missing or empty "subject" for lesson "$id".',
      );
    }

    return LessonModel(
      id: id.trim(),
      title: title.trim(),
      bookPath: bookPath.trim(),
      pageNumber: parsedPageNumber,
      endPage: parsedEndPage,
      subject: subject.trim(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'book_path': bookPath,
      'page_number': pageNumber,
      if (endPage != null) 'end_page': endPage,
      'subject': subject,
    };
  }

  LessonModel copyWith({
    String? id,
    String? title,
    String? bookPath,
    int? pageNumber,
    int? endPage,
    bool clearEndPage = false,
    String? subject,
  }) {
    return LessonModel(
      id: id ?? this.id,
      title: title ?? this.title,
      bookPath: bookPath ?? this.bookPath,
      pageNumber: pageNumber ?? this.pageNumber,
      endPage: clearEndPage ? null : (endPage ?? this.endPage),
      subject: subject ?? this.subject,
    );
  }

  bool containsPage(int page) {
    if (page < pageNumber) return false;
    if (endPage != null && page > endPage!) return false;
    return true;
  }

  String get pageRangeLabel =>
      endPage != null ? 'ص $pageNumber تا $endPage' : 'ص $pageNumber';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LessonModel &&
        other.id == id &&
        other.title == title &&
        other.bookPath == bookPath &&
        other.pageNumber == pageNumber &&
        other.endPage == endPage &&
        other.subject == subject;
  }

  @override
  int get hashCode =>
      Object.hash(id, title, bookPath, pageNumber, endPage, subject);

  @override
  String toString() {
    return 'LessonModel(id: $id, title: $title, bookPath: $bookPath, pageNumber: $pageNumber, endPage: $endPage, subject: $subject)';
  }
}
