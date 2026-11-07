// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Data Layer ONLY (`lib/data/models/`).
// UI/Presentation agents working in `lib/presentation/` MUST NOT modify this file.
// ============================================================================

import 'package:flutter/foundation.dart';

@immutable
class BookmarkModel {
  final String id;
  final String bookPath;
  final int pageNumber;
  final String title;
  final String? lessonId;
  final DateTime createdAt;

  const BookmarkModel({
    required this.id,
    required this.bookPath,
    required this.pageNumber,
    required this.title,
    this.lessonId,
    required this.createdAt,
  });

  factory BookmarkModel.fromJson(Map<String, dynamic> json) {
    final String? id = json['id'] as String?;
    final String? bookPath = json['book_path'] as String?;
    final dynamic rawPageNumber = json['page_number'];
    final String? title = json['title'] as String?;
    final String? lessonId = json['lesson_id'] as String?;
    final String? rawCreatedAt = json['created_at'] as String?;

    if (id == null || id.trim().isEmpty) {
      throw const FormatException('BookmarkModel.fromJson: Missing or empty "id".');
    }
    if (bookPath == null || bookPath.trim().isEmpty) {
      throw FormatException('BookmarkModel.fromJson: Missing or empty "book_path" for bookmark "$id".');
    }
    if (rawPageNumber is! int || rawPageNumber < 1) {
      throw FormatException('BookmarkModel.fromJson: Invalid "page_number" ($rawPageNumber) for bookmark "$id".');
    }
    if (title == null || title.trim().isEmpty) {
      throw FormatException('BookmarkModel.fromJson: Missing or empty "title" for bookmark "$id".');
    }

    final DateTime parsedCreatedAt = rawCreatedAt != null
        ? (DateTime.tryParse(rawCreatedAt) ?? DateTime.now().toUtc())
        : DateTime.now().toUtc();

    return BookmarkModel(
      id: id.trim(),
      bookPath: bookPath.trim(),
      pageNumber: rawPageNumber,
      title: title.trim(),
      lessonId: lessonId?.trim(),
      createdAt: parsedCreatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'book_path': bookPath,
      'page_number': pageNumber,
      'title': title,
      if (lessonId != null) 'lesson_id': lessonId,
      'created_at': createdAt.toUtc().toIso8601String(),
    };
  }

  BookmarkModel copyWith({
    String? id,
    String? bookPath,
    int? pageNumber,
    String? title,
    String? lessonId,
    DateTime? createdAt,
  }) {
    return BookmarkModel(
      id: id ?? this.id,
      bookPath: bookPath ?? this.bookPath,
      pageNumber: pageNumber ?? this.pageNumber,
      title: title ?? this.title,
      lessonId: lessonId ?? this.lessonId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BookmarkModel &&
        other.id == id &&
        other.bookPath == bookPath &&
        other.pageNumber == pageNumber &&
        other.title == title &&
        other.lessonId == lessonId &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode =>
      Object.hash(id, bookPath, pageNumber, title, lessonId, createdAt);
}
