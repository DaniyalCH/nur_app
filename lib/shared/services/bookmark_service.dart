import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class BookmarkItem {
  final String type; // 'quran' | 'hadith'
  final String id;
  final String title;
  final String subtitle;
  final String text;
  final String arabicText;
  final DateTime savedAt;

  BookmarkItem({
    required this.type,
    required this.id,
    required this.title,
    required this.subtitle,
    required this.text,
    required this.arabicText,
    required this.savedAt,
  });

  Map<String, dynamic> toJson() => {
    'type': type, 'id': id, 'title': title, 'subtitle': subtitle,
    'text': text, 'arabicText': arabicText, 'savedAt': savedAt.toIso8601String(),
  };

  factory BookmarkItem.fromJson(Map<String, dynamic> j) => BookmarkItem(
    type: j['type'], id: j['id'], title: j['title'], subtitle: j['subtitle'],
    text: j['text'], arabicText: j['arabicText'],
    savedAt: DateTime.parse(j['savedAt']),
  );
}

class BookmarkService {
  static const _key = 'nur_bookmarks';

  Future<List<BookmarkItem>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);
    if (data == null) return [];
    return (jsonDecode(data) as List).map((e) => BookmarkItem.fromJson(e)).toList();
  }

  Future<void> add(BookmarkItem item) async {
    final items = await getAll();
    items.removeWhere((i) => i.id == item.id);
    items.insert(0, item);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  Future<void> remove(String id) async {
    final items = await getAll();
    items.removeWhere((i) => i.id == id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  Future<bool> isBookmarked(String id) async {
    final items = await getAll();
    return items.any((i) => i.id == id);
  }
}
