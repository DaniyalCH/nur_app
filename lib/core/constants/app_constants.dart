class AppConstants {
  static const quranBaseUrl  = 'https://quranapi.pages.dev/api';
  static const hadithBaseUrl = 'https://hadithapi.pages.dev/api';

  static const List<Map<String, String>> languages = [
    {'code': 'en', 'label': 'English',  'native': 'English'},
    {'code': 'ur', 'label': 'Urdu',     'native': 'اردو'},
    {'code': 'ar', 'label': 'Arabic',   'native': 'عربي'},
  ];

  // Quran: 114 surahs
  static const int totalSurahs = 114;
  static const int linesPerPage = 15;

  // Hadith collections available from hadithapi.pages.dev
  static const List<Map<String, dynamic>> hadithCollections = [
    {'slug': 'bukhari',  'name': 'Sahih al-Bukhari',   'count': 7563, 'color': 0xFF5A9A6A},
    {'slug': 'muslim',   'name': 'Sahih Muslim',        'count': 7500, 'color': 0xFF7A90C4},
    {'slug': 'abudawud', 'name': 'Sunan Abu Dawud',     'count': 5274, 'color': 0xFFD4AF37},
    {'slug': 'tirmidhi', 'name': "Jami' al-Tirmidhi",  'count': 3956, 'color': 0xFFB08A50},
    {'slug': 'ibnmajah', 'name': 'Sunan Ibn Majah',    'count': 4341, 'color': 0xFF8A70C4},
    {'slug': 'nasai',    'name': "Sunan an-Nasa'i",     'count': 5758, 'color': 0xFF7AB8C0},
    {'slug': 'malik',    'name': "Muwatta Imam Malik",  'count': 1852, 'color': 0xFFC47A7A},
    {'slug': 'ahmed',    'name': 'Musnad Ahmad',        'count': 27647,'color': 0xFF8A9A5A},
  ];
}
