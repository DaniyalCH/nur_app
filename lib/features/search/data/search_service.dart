import '../../hadith/data/models/hadith_model.dart';
import '../../quran/data/models/surah_model.dart';
import '../../../shared/services/quran_api_service.dart';
import '../../../shared/services/hadith_api_service.dart';
import '../../../core/constants/app_constants.dart';

class SearchService {
  final _quranApi = QuranApiService();
  final _hadithApi = HadithApiService();

  Future<Map<String, dynamic>> semanticSearch(String query, String lang) async {
    final quranAyahs = await _searchQuranLocally(query);
    final hadiths = await _searchHadithsLocally(query);

    final quranResults = quranAyahs.take(6).map((ayah) {
      final translation = (ayah['translation'] as String?) ?? '';
      final urduTranslation = (ayah['urduTranslation'] as String?) ?? '';
      return {
        'surah': 'Surah ${ayah['surahNumber'] ?? ''}',
        'surahName': ayah['surahName'] ?? '',
        'arabic': ayah['arabic'] ?? '',
        'translation': lang == 'ur' ? urduTranslation : translation,
        'transliteration': ayah['englishTransliteration'] ?? '',
        'relevance': 'Matched keyword "$query"',
        'ayahNumber': ayah['ayahNumber'],
        'surahNumber': ayah['surahNumber'],
      };
    }).toList();

    final hadithResults = hadiths.take(6).map((hadith) => {
      'collection': hadith.collection,
      'reference': hadith.reference,
      'narrator': hadith.narrator,
      'arabic': hadith.arabicText,
      'text': hadith.englishText.isNotEmpty ? hadith.englishText : hadith.urduText,
      'grade': hadith.grade,
      'relevance': 'Matched keyword "$query"',
    }).toList();

    return {
      'topic': query,
      'summary': quranResults.isEmpty && hadithResults.isEmpty
          ? 'No Quran or hadith matches were found for this keyword.'
          : 'Showing Quran verses and hadiths that match your keyword.',
      'quran': quranResults,
      'hadith': hadithResults,
      'related_topics': [],
    };
  }

  Future<List<Map<String, dynamic>>> _searchQuranLocally(String query) async {
    try {
      final surahs = await _quranApi.getSurahList();
      final surahNames = {for (final surah in surahs) surah.number: surah.englishName.isNotEmpty ? surah.englishName : 'Surah ${surah.number}'};
      final allAyahs = <AyahModel>[];
      for (final surah in surahs) {
        final data = await _quranApi.getSurah(surah.number);
        allAyahs.addAll(_quranApi.parseAyahs(data, surah.number));
      }
      return searchQuranAyahs(allAyahs, query).map((ayah) => {
        'surahNumber': ayah.surahNumber,
        'surahName': surahNames[ayah.surahNumber] ?? 'Surah ${ayah.surahNumber}',
        'ayahNumber': ayah.ayahNumber,
        'arabic': ayah.arabic,
        'translation': ayah.englishTranslation,
        'urduTranslation': ayah.urduTranslation,
        'englishTransliteration': ayah.englishTransliteration,
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<List<HadithModel>> _searchHadithsLocally(String query) async {
    final results = <HadithModel>[];
    for (final col in AppConstants.hadithCollections) {
      try {
        final hits = await _hadithApi.searchHadiths(col['slug']!, query);
        results.addAll(hits);
      } catch (_) {}
    }
    return searchHadiths(results, query);
  }

  bool matchesQuery(String content, String query) {
    final normalizedContent = content.toLowerCase();
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return false;

    if (normalizedContent.contains(normalizedQuery)) return true;

    final words = normalizedQuery.split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();

    if (words.isEmpty) return false;

    final prefixMatches = words.any((word) => word.length >= 3 && normalizedContent.contains(word.substring(0, word.length >= 4 ? 4 : word.length)));
    if (prefixMatches) return true;

    return words.any((word) => normalizedContent.contains(word));
  }

  List<AyahModel> searchQuranAyahs(List<AyahModel> ayahs, String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return const [];

    final scored = ayahs.where((ayah) {
      final haystack = '${ayah.arabic} ${ayah.englishTranslation} ${ayah.urduTranslation} ${ayah.englishTransliteration}'.toLowerCase();
      return matchesQuery(haystack, normalizedQuery);
    }).toList();

    scored.sort((a, b) {
      final aScore = _scoreAyah(a, normalizedQuery);
      final bScore = _scoreAyah(b, normalizedQuery);
      return bScore.compareTo(aScore);
    });

    return scored;
  }

  List<HadithModel> searchHadiths(List<HadithModel> hadiths, String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return const [];

    final scored = hadiths.where((hadith) {
      final haystack = '${hadith.arabicText} ${hadith.englishText} ${hadith.urduText} ${hadith.narrator} ${hadith.collection} ${hadith.reference}'.toLowerCase();
      return matchesQuery(haystack, normalizedQuery);
    }).toList();

    scored.sort((a, b) {
      final aScore = _scoreHadith(a, normalizedQuery);
      final bScore = _scoreHadith(b, normalizedQuery);
      return bScore.compareTo(aScore);
    });

    return scored;
  }

  int _scoreAyah(AyahModel ayah, String query) {
    final source = '${ayah.arabic} ${ayah.englishTranslation} ${ayah.urduTranslation} ${ayah.englishTransliteration}'.toLowerCase();
    final queryWords = query.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    var score = 0;
    for (final word in queryWords) {
      if (source.contains(word)) score += 3;
      if (source.contains(word.substring(0, word.length >= 4 ? 4 : word.length))) score += 1;
    }
    if (source.contains(query)) score += 5;
    return score;
  }

  int _scoreHadith(HadithModel hadith, String query) {
    final source = '${hadith.arabicText} ${hadith.englishText} ${hadith.urduText} ${hadith.narrator} ${hadith.collection} ${hadith.reference}'.toLowerCase();
    final queryWords = query.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    var score = 0;
    for (final word in queryWords) {
      if (source.contains(word)) score += 3;
      if (source.contains(word.substring(0, word.length >= 4 ? 4 : word.length))) score += 1;
    }
    if (source.contains(query)) score += 5;
    return score;
  }
}
