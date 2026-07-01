class HadithCollection {
  final String slug;
  final String name;
  final int totalHadith;
  final int totalChapters;

  const HadithCollection({
    required this.slug,
    required this.name,
    required this.totalHadith,
    required this.totalChapters,
  });

  factory HadithCollection.fromJson(Map<String, dynamic> json) => HadithCollection(
    slug: json['collectionName'] ?? json['slug'] ?? '',
    name: json['collection']?[0]?['title'] ?? json['name'] ?? '',
    totalHadith: json['totalHadith'] ?? 0,
    totalChapters: json['totalChapters'] ?? 0,
  );
}

class HadithChapter {
  final int chapterNumber;
  final String chapterName;
  final String arabicTitle;
  final String englishTitle;
  final String urduTitle;
  final int totalHadith;

  const HadithChapter({
    required this.chapterNumber,
    required this.chapterName,
    required this.arabicTitle,
    required this.englishTitle,
    required this.urduTitle,
    required this.totalHadith,
  });

  factory HadithChapter.fromJson(Map<String, dynamic> json) => HadithChapter(
    chapterNumber: json['chapterId'] ?? json['chapter_number'] ?? 0,
    chapterName: json['chapterName'] ?? json['chapterEnglish'] ?? json['chapter'] ?? '',
    arabicTitle: json['chapterArabic'] ?? '',
    englishTitle: json['chapterEnglish'] ?? json['chapterName'] ?? json['english'] ?? '',
    urduTitle: json['chapterUrdu'] ?? json['urdu'] ?? '',
    totalHadith: json['hadithCount'] ?? 0,
  );
}

class HadithModel {
  final String id;
  final String collection;
  final int bookNumber;
  final String bookName;
  final int hadithNumber;
  final String arabicText;
  final String englishText;
  final String urduText;
  final String narrator;
  final String grade;
  final String? chapter;
  final String reference;

  const HadithModel({
    required this.id,
    required this.collection,
    required this.bookNumber,
    required this.bookName,
    required this.hadithNumber,
    required this.arabicText,
    required this.englishText,
    required this.urduText,
    required this.narrator,
    required this.grade,
    this.chapter,
    required this.reference,
  });

  factory HadithModel.fromJson(Map<String, dynamic> json, {String collectionSlug = ''}) {
    final hadithData = json['hadith'] is List
      ? (json['hadith'] as List).isNotEmpty ? json['hadith'][0] as Map<String, dynamic> : <String, dynamic>{}
      : (json['hadith'] as Map<String, dynamic>?) ?? json;

    final hadithNumber = json['hadithNumber'] ?? hadithData['hadithNumber'] ?? json['id'] ?? 0;
    final collectionPrefix = collectionSlug.isNotEmpty ? collectionSlug : 'hadith';

    return HadithModel(
      id: '${collectionPrefix}_$hadithNumber',
      collection: collectionPrefix,
      bookNumber: json['bookNumber'] ?? json['bookNo'] ?? 0,
      bookName: json['bookName'] ?? json['book'] ?? '',
      hadithNumber: hadithNumber,
      arabicText: hadithData['arabic'] ?? json['arabic'] ?? '',
      englishText: hadithData['englishNarration'] ?? json['english'] ?? json['hadith_english'] ?? json['hadithEnglish'] ?? '',
      urduText: hadithData['urduNarration'] ?? json['urdu'] ?? '',
      narrator: json['narrator'] ?? '',
      grade: json['gradeEnglish'] ?? json['grade'] ?? '',
      chapter: json['chapterName'] ?? json['chapterEnglish'] ?? json['chapter'] ?? '',
      reference: json['refno'] ?? '$collectionPrefix $hadithNumber',
    );
  }
}

class SearchResult {
  final String type; // 'quran' or 'hadith'
  final String title;
  final String subtitle;
  final String body;
  final String reference;
  final String? arabicText;
  final String? relevance;
  final Map<String, dynamic> raw;

  const SearchResult({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.reference,
    this.arabicText,
    this.relevance,
    required this.raw,
  });
}
