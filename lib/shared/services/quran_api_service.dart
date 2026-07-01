import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';
import '../../features/quran/data/models/surah_model.dart';

class QuranApiService {
  static const _base = AppConstants.quranBaseUrl;
  final _cache = <String, dynamic>{};

  Future<http.Response> _retryRequest(String path, {int maxAttempts = 3}) async {
    final uri = Uri.parse('$_base$path');
    for (var attempt = 1; ; attempt++) {
      try {
        final res = await http.get(uri).timeout(const Duration(seconds: 12));
        if (res.statusCode == 200) return res;
        if (attempt >= maxAttempts || !_shouldRetry(res.statusCode)) {
          throw Exception('API error: ${res.statusCode}');
        }
      } catch (_) {
        if (attempt >= maxAttempts) rethrow;
      }
      await Future.delayed(Duration(milliseconds: 300 * attempt));
    }
  }

  bool _shouldRetry(int statusCode) {
    return statusCode == 429 || statusCode == 500 || statusCode == 502 || statusCode == 503 || statusCode == 504;
  }

  Future<T> _get<T>(String path, T Function(dynamic) parse) async {
    if (_cache.containsKey(path)) return _cache[path] as T;
    final res = await _retryRequest(path);
    final data = jsonDecode(res.body);
    final result = parse(data);
    _cache[path] = result;
    return result;
  }

  List<SurahModel> parseSurahList(dynamic data) {
    final list = data as List;
    return list.asMap().entries.map((entry) {
      final item = Map<String, dynamic>.from(entry.value as Map);
      if (item['surahNo'] == null && item['number'] == null) {
        item['surahNo'] = entry.key + 1;
      }
      return SurahModel.fromJson(item);
    }).toList();
  }

  /// GET /surah.json — list of all surahs
  Future<List<SurahModel>> getSurahList() => _get(
    '/surah.json',
    (data) => parseSurahList(data),
  );

  /// GET /{surahNo}.json — full surah with ayahs
  Future<Map<String, dynamic>> getSurah(int surahNo) => _get(
    '/$surahNo.json',
    (data) => data as Map<String, dynamic>,
  );

  /// GET /page/{pageNo}.json — Quran page (for 16-line layout)
  Future<Map<String, dynamic>> getPage(int pageNo) => _get(
    '/page/$pageNo.json',
    (data) => data as Map<String, dynamic>,
  );

  /// GET /juz/{juzNo}.json
  Future<Map<String, dynamic>> getJuz(int juzNo) => _get(
    '/juz/$juzNo.json',
    (data) => data as Map<String, dynamic>,
  );

  /// Parse ayahs from surah response into AyahModel list
  List<AyahModel> parseAyahs(Map<String, dynamic> surahData, int surahNo) {
    final arabicList  = (surahData['arabic1']  as List?)?.cast<String>() ?? [];
    final englishList = (surahData['english']   as List?)?.cast<String>() ?? [];
    final urduList    = (surahData['urdu']       as List?)?.cast<String>() ?? [];
    final translit    = (surahData['transliteration'] as List?)?.cast<String>() ?? [];
    final total = (surahData['totalAyah'] as int?) ?? [arabicList.length, englishList.length, urduList.length, translit.length].reduce((a, b) => a > b ? a : b);

    if (total <= 0) return const [];

    return List.generate(total, (i) => AyahModel(
      surahNumber: surahNo,
      ayahNumber: i + 1,
      arabic: arabicList.length > i ? arabicList[i] : '',
      englishTranslation: englishList.length > i ? englishList[i] : '',
      urduTranslation: urduList.length > i ? urduList[i] : '',
      englishTransliteration: translit.length > i ? translit[i] : '',
    ));
  }
}
