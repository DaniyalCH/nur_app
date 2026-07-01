import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../hadith/data/models/hadith_model.dart';
import '../../../shared/services/quran_api_service.dart';
import '../../../shared/services/hadith_api_service.dart';
import '../../../core/constants/app_constants.dart';

class SearchService {
  final _quranApi = QuranApiService();
  final _hadithApi = HadithApiService();

  /// AI-powered semantic search using Claude
  Future<Map<String, dynamic>> semanticSearch(String query, String lang) async {
    final langNote = lang == 'ur'
        ? 'Respond with Urdu translations.'
        : lang == 'ar'
            ? 'Respond with Arabic text prominently.'
            : 'Respond in English.';
    final apiKey = const String.fromEnvironment('ANTHROPIC_API_KEY');
    final headers = {
      'Content-Type': 'application/json',
      if (apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey',
    };

    try {
      final res = await http
          .post(
            Uri.parse('https://api.anthropic.com/v1/messages'),
            headers: headers,
            body: jsonEncode({
              'model': 'claude-sonnet-4-20250514',
              'max_tokens': 1200,
              'system': '''You are an Islamic scholar. Given a topic or question, return ONLY a JSON object (no markdown) with:
{
  "topic": "short topic",
  "summary": "2-3 sentence overview in the requested language",
  "quran": [{"surah":"name (ch:v)","arabic":"arabic text","translation":"in requested language","transliteration":"if en","relevance":"why relevant"}],
  "hadith": [{"collection":"collection","reference":"ref","narrator":"narrator","arabic":"arabic","text":"translation in language","grade":"grade","relevance":"why"}],
  "related_topics": ["t1","t2","t3"]
}
Include 2-3 Quranic ayahs and 3-4 hadiths. Be accurate. \$langNote''',
              'messages': [{'role': 'user', 'content': query}],
            }),
          )
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) throw Exception('AI search failed');
      final data = jsonDecode(res.body);
      final text = (data['content'] as List).map((b) => b['text'] ?? '').join('');
      return jsonDecode(text.replaceAll(RegExp(r'```json|```'), '').trim()) as Map<String, dynamic>;
    } catch (_) {
      final hits = await keywordSearchHadith(query);
      return {
        'topic': query,
        'summary': 'Unable to complete semantic search. Showing keyword matches from hadith collections instead.',
        'quran': [],
        'hadith': hits.map((h) => {
          'collection': h.collection,
          'reference': h.reference,
          'narrator': h.narrator,
          'arabic': h.arabicText,
          'text': h.englishText.isNotEmpty ? h.englishText : h.urduText,
          'grade': h.grade,
          'relevance': 'Keyword match',
        }).toList(),
        'related_topics': [],
      };
    }
  }

  /// Direct API keyword search across hadith collections
  Future<List<HadithModel>> keywordSearchHadith(String query) async {
    final results = <HadithModel>[];
    for (final col in AppConstants.hadithCollections) {
      try {
        final hits = await _hadithApi.searchHadiths(col['slug']!, query);
        results.addAll(hits.take(3));
      } catch (_) {}
    }
    return results;
  }
}
