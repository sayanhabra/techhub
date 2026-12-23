import 'package:flutter/foundation.dart';

/// Supported sort orders for Digital Notes.
enum NoteSortOrder { updatedDesc, createdDesc, titleAsc }

/// Supported quick filters for Digital Notes.
enum NoteFilterMode { all, pinned, favorites }

/// Default categories offered in the Digital Notes workspace.
abstract final class NoteCategories {
  static const String general = 'General';
  static const String personal = 'Personal';
  static const String work = 'Work';
  static const String ideas = 'Ideas';
  static const String study = 'Study';
  static const String finance = 'Finance';

  static const List<String> all = [
    general,
    personal,
    work,
    ideas,
    study,
    finance,
  ];
}

/// Locally persisted organizational metadata for a Digital Note.
@immutable
class NoteMetadata {
  const NoteMetadata({
    this.isFavorite = false,
    this.category = NoteCategories.general,
    this.tags = const [],
  });

  final bool isFavorite;
  final String category;
  final List<String> tags;

  NoteMetadata copyWith({
    bool? isFavorite,
    String? category,
    List<String>? tags,
  }) {
    return NoteMetadata(
      isFavorite: isFavorite ?? this.isFavorite,
      category: category ?? this.category,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toJson() => {
    'is_favorite': isFavorite,
    'category': category,
    'tags': tags,
  };

  factory NoteMetadata.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];
    final parsedTags = rawTags is List
        ? rawTags
              .whereType<String>()
              .map((t) => t.trim())
              .where((t) => t.isNotEmpty)
              .toList(growable: false)
        : const <String>[];
    final rawCategory = (json['category'] as String? ?? '').trim();
    return NoteMetadata(
      isFavorite: json['is_favorite'] as bool? ?? false,
      category: rawCategory.isEmpty ? NoteCategories.general : rawCategory,
      tags: parsedTags,
    );
  }

  static List<String> parseTagInput(String raw) {
    final seen = <String>{};
    final result = <String>[];
    for (final part in raw.split(',')) {
      final clean = part.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (clean.isEmpty) continue;
      final normalized = clean.toLowerCase();
      if (seen.add(normalized)) {
        result.add(clean.length > 24 ? clean.substring(0, 24) : clean);
      }
      if (result.length >= 8) break;
    }
    return List.unmodifiable(result);
  }
}
