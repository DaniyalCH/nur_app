class SurahModel {
  final int number;
  final String arabicName;
  final String englishName;
  final String urduName;
  final String revelationType; // Makki / Madani
  final int totalAyah;
  final int juzNumber;

  const SurahModel({
    required this.number,
    required this.arabicName,
    required this.englishName,
    required this.urduName,
    required this.revelationType,
    required this.totalAyah,
    required this.juzNumber,
  });

  factory SurahModel.fromJson(Map<String, dynamic> json) => SurahModel(
    number: json['surahNo'] ?? json['number'] ?? 0,
    arabicName: json['surahNameArabic'] ?? json['arabicName'] ?? '',
    englishName: json['surahName'] ?? json['englishName'] ?? '',
    urduName: json['surahNameUrdu'] ?? json['urduName'] ?? '',
    revelationType: json['revelationPlace'] ?? json['revelationType'] ?? '',
    totalAyah: json['totalAyah'] ?? json['totalVerses'] ?? 0,
    juzNumber: json['juzNo'] ?? json['juzNumber'] ?? 1,
  );
}

class AyahModel {
  final int surahNumber;
  final int ayahNumber;
  final String arabic;
  final String englishTranslation;
  final String urduTranslation;
  final String englishTransliteration;
  final int? sajda;

  const AyahModel({
    required this.surahNumber,
    required this.ayahNumber,
    required this.arabic,
    required this.englishTranslation,
    required this.urduTranslation,
    required this.englishTransliteration,
    this.sajda,
  });

  factory AyahModel.fromJson(Map<String, dynamic> json, {int surahNo = 0}) => AyahModel(
    surahNumber: surahNo,
    ayahNumber: json['ayahNo'] ?? json['verseNo'] ?? 0,
    arabic: json['arabic1'] ?? json['arabic'] ?? '',
    englishTranslation: json['english'] ?? json['englishTranslation'] ?? '',
    urduTranslation: json['urdu'] ?? json['urduTranslation'] ?? '',
    englishTransliteration: json['transliteration'] ?? '',
    sajda: json['sajda'],
  );
}

class QuranPageModel {
  final int pageNumber;
  final List<AyahModel> ayahs;
  final int surahNumber;
  final int juzNumber;

  const QuranPageModel({
    required this.pageNumber,
    required this.ayahs,
    required this.surahNumber,
    required this.juzNumber,
  });
}
