import 'package:flutter_test/flutter_test.dart';
import 'package:nur_app/features/hadith/data/models/hadith_model.dart';
import 'package:nur_app/features/quran/data/models/surah_model.dart';
import 'package:nur_app/features/search/data/search_service.dart';

void main() {
  late SearchService service;

  setUp(() {
    service = SearchService();
  });

  test('matchesQuery returns true for exact keyword matches', () {
    expect(service.matchesQuery('And be patient in hardship', 'patience'), isTrue);
  });

  test('matchesQuery returns true for similar words with shared prefix', () {
    expect(service.matchesQuery('The mercy of Allah is immense', 'merciful'), isTrue);
  });

  test('searchQuranAyahs returns matching Quran ayahs for a keyword', () {
    final ayahs = [
      const AyahModel(
        surahNumber: 2,
        ayahNumber: 153,
        arabic: 'يَا أَيُّهَا الَّذِينَ آمَنُوا',
        englishTranslation: 'O you who have believed, seek help through patience and prayer.',
        urduTranslation: 'ایمان والو! صبر اور نماز سے مدد لو',
        englishTransliteration: '',
      ),
      const AyahModel(
        surahNumber: 2,
        ayahNumber: 286,
        arabic: 'وَرَحْمَتِي وَسِعَتْ كُلَّ شَيْءٍ',
        englishTranslation: 'And my mercy encompasses all things.',
        urduTranslation: 'میری رحمت ہر چیز پر وسیع ہے',
        englishTransliteration: '',
      ),
    ];

    final results = service.searchQuranAyahs(ayahs, 'patience');

    expect(results, hasLength(1));
    expect(results.single.ayahNumber, 153);
  });

  test('searchHadiths finds matching hadiths by keyword', () {
    final hadiths = [
      const HadithModel(
        id: '1',
        collection: 'bukhari',
        bookNumber: 1,
        bookName: 'Book',
        hadithNumber: 1,
        arabicText: 'الصبر',
        englishText: 'Patience is a virtue.',
        urduText: 'صبر خوبی ہے',
        narrator: 'Narrator',
        grade: 'Sahih',
        reference: '1',
      ),
      const HadithModel(
        id: '2',
        collection: 'muslim',
        bookNumber: 2,
        bookName: 'Book',
        hadithNumber: 2,
        arabicText: 'الرحمة',
        englishText: 'Mercy is part of faith.',
        urduText: 'رحمت ایمان کا حصہ ہے',
        narrator: 'Narrator',
        grade: 'Sahih',
        reference: '2',
      ),
    ];

    final results = service.searchHadiths(hadiths, 'patience');

    expect(results, hasLength(1));
    expect(results.single.hadithNumber, 1);
  });
}
