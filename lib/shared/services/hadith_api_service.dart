import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../../core/constants/app_constants.dart';
import '../../features/hadith/data/models/hadith_model.dart';

class HadithApiService {
  static const _base = AppConstants.hadithBaseUrl;
  final _cache = <String, dynamic>{};
  final _chapterNames = <String, List<String>>{};

  Future<T> _get<T>(String path, T Function(dynamic) parse) async {
    if (_cache.containsKey(path)) return _cache[path] as T;
    final res = await _retryRequest(path);
    final data = jsonDecode(res.body);
    final result = parse(data);
    _cache[path] = result;
    return result;
  }

  Future<http.Response> _retryRequest(String path, {int maxAttempts = 6}) async {
    final uri = Uri.parse('$_base$path');
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final res = await http.get(uri).timeout(const Duration(seconds: 12));
        if (res.statusCode == 200) return res;
        if (!_shouldRetry(res.statusCode) || attempt == maxAttempts) {
          throw Exception('API error: ${res.statusCode}');
        }
      } catch (_) {
        if (attempt == maxAttempts) rethrow;
      }
      final backoff = min(1600, 300 * (1 << (attempt - 1)));
      final delay = Duration(milliseconds: backoff + Random().nextInt(200));
      await Future.delayed(delay);
    }
    throw Exception('API error: retry limit reached');
  }

  bool _shouldRetry(int statusCode) {
    return statusCode == 429 || statusCode == 500 || statusCode == 502 || statusCode == 503 || statusCode == 504;
  }

  Future<List<Map<String, dynamic>>> _readOfflineHadiths(String collection) async {
    final file = await _offlineHadithFile(collection);
    if (!await file.exists()) return [];
    final raw = jsonDecode(await file.readAsString());
    return (raw as List).cast<Map<String, dynamic>>();
  }

  Future<File> _offlineHadithFile(String collection) async {
    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory('${appDir.path}/nur_offline');
    return File('${dir.path}/hadith_$collection.json');
  }

  Future<List<HadithChapter>> _loadOfflineChapters(String collection) async {
    final items = await _readOfflineHadiths(collection);
    final chapters = <HadithChapter>[];
    final seen = <String>{};
    for (final item in items) {
      final chapterName = (item['chapterName'] as String?)?.trim() ?? '';
      if (chapterName.isEmpty || seen.contains(chapterName)) continue;
      seen.add(chapterName);
      chapters.add(HadithChapter(
        chapterNumber: chapters.length + 1,
        chapterName: chapterName,
        arabicTitle: '',
        englishTitle: chapterName,
        urduTitle: '',
        totalHadith: 0,
      ));
    }
    _chapterNames[collection] = chapters.map((c) => c.chapterName).toList();
    return chapters;
  }

  Future<Map<String, dynamic>> _loadOfflineCollectionHadiths(String collection, {int page = 1, int limit = 30, int? chapter}) async {
    final items = await _readOfflineHadiths(collection);
    final filtered = items.where((item) {
      if (chapter == null) return true;
      final itemChapter = (item['chapter'] as String?)?.trim() ?? (item['chapterName'] as String?)?.trim() ?? '';
      return itemChapter == chapter.toString();
    }).toList();
    final start = (page - 1) * limit;
    if (start >= filtered.length) return <String, dynamic>{'results': []};
    final results = filtered.skip(start).take(limit).toList();
    return {
      'results': results,
      'totalHadiths': filtered.length,
      'total': filtered.length,
    };
  }

  Future<List<HadithChapter>> getChapters(String collection) async {
    try {
      final chapters = <HadithChapter>[];
      final seen = <String>{};
      const maxPages = 2;

      for (var page = 1; page <= maxPages; page++) {
        final data = await _get<Map<String, dynamic>>('/$collection?page=$page&limit=100', (data) => data as Map<String, dynamic>);
        final results = (data['results'] as List?)?.cast<Map<String, dynamic>>() ?? [];
        if (results.isEmpty) break;

        var anyNew = false;
        for (final item in results) {
          final chapterName = (item['chapterName'] as String?)?.trim() ?? '';
          if (chapterName.isEmpty || seen.contains(chapterName)) continue;
          seen.add(chapterName);
          anyNew = true;
          chapters.add(HadithChapter(
            chapterNumber: chapters.length + 1,
            chapterName: chapterName,
            arabicTitle: '',
            englishTitle: chapterName,
            urduTitle: '',
            totalHadith: 0,
          ));
        }

        if (!anyNew) break;
        if (results.length < 100) break;
      }

      _chapterNames[collection] = chapters.map((c) => c.chapterName).toList();
      return chapters;
    } catch (_) {
      return await _loadOfflineChapters(collection);
    }
  }

  /// GET collection hadiths filtered by chapter number
  Future<List<HadithModel>> getHadiths(String collection, int chapter, {int page = 1, int limit = 30}) async {
    final chapterNames = _chapterNames[collection] ?? (await getChapters(collection)).map((c) => c.chapterName).toList();
    if (chapter < 1 || chapter > chapterNames.length) return [];
    final chapterName = chapterNames[chapter - 1].trim();

    try {
      final data = await getCollectionHadiths(collection, page: page, limit: limit, chapter: chapter);
      final results = (data['results'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      if (results.isNotEmpty) {
        final filtered = _filterHadithsByChapter(results, chapter, chapterName, collection);
        final allMatch = filtered.length == results.length;
        if (allMatch) return filtered;
      }
    } catch (_) {
      // fall through to fallback below
    }

    return await _fetchHadithsByChapterName(collection, chapterName, page: page, limit: limit);
  }

  bool _hadithMatchesChapter(Map<String, dynamic> item, int chapter, String chapterName) {
    final itemChapter = (item['chapter'] as String?)?.trim() ??
        (item['chapterName'] as String?)?.trim() ??
        (item['chapterEnglish'] as String?)?.trim() ??
        '';
    if (itemChapter.isEmpty) return false;

    if (itemChapter == chapter.toString()) return true;
    if (itemChapter.toLowerCase() == chapterName.toLowerCase()) return true;
    if (chapterName.isNotEmpty && itemChapter.toLowerCase().contains(chapterName.toLowerCase())) return true;

    final numberMatch = RegExp(r'\d+').firstMatch(itemChapter);
    if (numberMatch != null && numberMatch.group(0) == chapter.toString()) return true;

    return false;
  }

  List<HadithModel> _filterHadithsByChapter(List<Map<String, dynamic>> items, int chapter, String chapterName, String collection) {
    return items
        .where((item) => _hadithMatchesChapter(item, chapter, chapterName))
        .map((item) => HadithModel.fromJson(item, collectionSlug: collection))
        .toList();
  }

  Future<List<HadithModel>> _fetchHadithsByChapterName(String collection, String chapterName, {int page = 1, int limit = 30}) async {
    final matches = <HadithModel>[];
    var currentPage = 1;
    const fetchLimit = 100;
    while (matches.length < page * limit) {
      final data = await getCollectionHadiths(collection, page: currentPage, limit: fetchLimit);
      final results = (data['results'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      if (results.isEmpty) break;
      for (final item in results) {
        final itemChapter = (item['chapterName'] as String?)?.trim() ?? '';
        if (itemChapter == chapterName) {
          matches.add(HadithModel.fromJson(item, collectionSlug: collection));
        }
      }
      if (results.length < fetchLimit) break;
      currentPage += 1;
      if (currentPage > 20) break; // avoid excessive scanning
    }

    final start = (page - 1) * limit;
    if (start >= matches.length) return [];
    return matches.skip(start).take(limit).toList();
  }

  /// GET /{collection}?page={page}&limit={limit}&chapter={chapter} — paginated hadiths from a collection
  Future<Map<String, dynamic>> getCollectionHadiths(String collection, {int page = 1, int limit = 30, int? chapter}) async {
    final query = ['page=$page', 'limit=$limit', if (chapter != null) ...['chapter=$chapter']];
    final path = '/$collection?${query.join('&')}';
    if (_cache.containsKey(path)) return _cache[path] as Map<String, dynamic>;
    try {
      final res = await _retryRequest(path);
      if (res.statusCode != 200) throw Exception('API error: ${res.statusCode}');
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      _cache[path] = data;
      return data;
    } catch (_) {
      final fallback = await _loadOfflineCollectionHadiths(collection, page: page, limit: limit, chapter: chapter);
      if (fallback.isNotEmpty) return fallback;
      rethrow;
    }
  }

  /// Search hadiths across a collection by keyword
  Future<List<HadithModel>> searchHadiths(String collection, String query, {int page = 1}) async {
    final path = '/search?q=${Uri.encodeQueryComponent(query)}&collection=$collection&page=$page&limit=20';
    try {
      final res = await _retryRequest(path);
      final data = jsonDecode(res.body);
      final results = (data['results'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      return results.map((e) => HadithModel.fromJson(e, collectionSlug: collection)).toList();
    } catch (_) {
      final items = await _readOfflineHadiths(collection);
      final matches = items.where((item) {
        final text = '${item['chapterName'] ?? ''} ${item['hadithNumber'] ?? ''} ${item['english'] ?? item['hadithEnglish'] ?? ''} ${item['urdu'] ?? ''} ${item['narrator'] ?? ''}'.toLowerCase();
        return text.contains(query.toLowerCase());
      }).skip((page - 1) * 20).take(20).toList();
      return matches.map((e) => HadithModel.fromJson(e, collectionSlug: collection)).toList();
    }
  }
}
