import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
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

/// Use the same platform vault as Writing Lab, with independent account keys.
/// Serialize read-modify-write operations, including account cleanup.
abstract final class ProductivitySlots {
  static Future<void> _pending = Future.value();
  static Future<T> exclusive<T>(Future<T> Function() task) {
    final result = _pending.then((_) => task());
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  static String legacy(String owner) => 'productivity.history.v1.$owner';
  static String _key(String owner, bool drafts) =>
      'productivity.${drafts ? 'drafts' : 'history'}.v2.$owner';
  static Future<String?> read(String owner, {bool drafts = false}) =>
      ContentDraft._storage.read(key: _key(owner, drafts));
  static Future<void> write(
    String owner,
    String? value, {
    bool drafts = false,
  }) async {
    final key = _key(owner, drafts);
    if (value == null) {
      await ContentDraft._storage.delete(key: key);
    } else {
      await ContentDraft._storage.write(key: key, value: value);
    }
    if (await read(owner, drafts: drafts) != value) {
      throw StateError('Secure storage write failed');
    }
  }

  static Future<void> purge(String owner) => exclusive(() async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait<void>([
      write(owner, null),
      write(owner, null, drafts: true),
      prefs.remove(legacy(owner)).then<void>((_) {}),
      prefs.remove('productivity.favorites.v1.$owner').then<void>((_) {}),
    ]);
  });
}
