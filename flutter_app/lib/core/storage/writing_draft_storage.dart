import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ContentDraft {
  const ContentDraft(this.title, this.body, {this.alternativeSubject});
  final String? alternativeSubject;
  final String title, body;
  static const _storage = FlutterSecureStorage();
  static String _key(String id) => 'content_writer_draft_v1_$id';
  // Phase 15.3–15.9 saved results have one secure slot per owner and tool.
  static const _tools = {
    'text_summarizer',
    'text_resizer',
    'email_writer',
    'letter_writer',
    'reply_generator',
    'professional_message',
    'caption_generator',
    'hashtag_generator',
    'ad_copy',
    'product_description',
    'blog_outline',
    'youtube_metadata',
    'translator',
    'story_script',
    'speech_presentation',
    'bio_generator',
  };
  static bool owns(String owner, String slot) =>
      slot == owner || _tools.any((id) => slot == '${id}_$owner');
  static Future<void> purge(String owner) async {
    if (owner.isEmpty) return;
    await Future.wait([
      delete(owner),
      for (final id in _tools) delete('${id}_$owner'),
    ]);
  }

  static Future<void> delete(String id) => _storage.delete(key: _key(id));
  static Future<ContentDraft?> read(String id) async {
    final raw = await _storage.read(key: _key(id));
    if (raw == null) return null;
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return ContentDraft(
      data['title'] as String,
      data['body'] as String,
      alternativeSubject: data['alternative_subject'] as String?,
    );
  }

  Future<void> save(String id) => _storage.write(
    key: _key(id),
    value: jsonEncode({
      'title': title,
      'body': body,
      if (alternativeSubject != null) 'alternative_subject': alternativeSubject,
    }),
  );
}
