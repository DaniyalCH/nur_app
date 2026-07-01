import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class QuranReadingProgress {
  final int pageIndex;
  final int surahNumber;
  final int ayahNumber;

  const QuranReadingProgress({
    this.pageIndex = 0,
    this.surahNumber = 1,
    this.ayahNumber = 1,
  });

  Map<String, dynamic> toJson() => {
        'pageIndex': pageIndex,
        'surahNumber': surahNumber,
        'ayahNumber': ayahNumber,
      };

  factory QuranReadingProgress.fromJson(Map<String, dynamic> json) => QuranReadingProgress(
        pageIndex: json['pageIndex'] ?? 0,
        surahNumber: json['surahNumber'] ?? 1,
        ayahNumber: json['ayahNumber'] ?? 1,
      );
}

class QuranProgressService {
  static const _key = 'nur_quran_progress';

  Future<QuranReadingProgress> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return const QuranReadingProgress();
    try {
      return QuranReadingProgress.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      return const QuranReadingProgress();
    }
  }

  Future<void> save(QuranReadingProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(progress.toJson()));
  }
}
