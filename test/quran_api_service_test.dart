import 'package:flutter_test/flutter_test.dart';
import 'package:nur_app/shared/services/quran_api_service.dart';

void main() {
  test('parseSurahList assigns surah numbers from the API array index', () {
    final service = QuranApiService();

    final data = [
      {'surahName': 'Al-Faatiha', 'surahNameArabic': 'الفاتحة', 'revelationPlace': 'Mecca', 'totalAyah': 7},
      {'surahName': 'Al-Baqarah', 'surahNameArabic': 'البقرة', 'revelationPlace': 'Medina', 'totalAyah': 286},
    ];

    final surahs = service.parseSurahList(data);

    expect(surahs.length, 2);
    expect(surahs[0].number, 1);
    expect(surahs[1].number, 2);
    expect(surahs[0].englishName, 'Al-Faatiha');
  });
}
