# 🕌 NŪR — Islamic Knowledge App

A full-featured Flutter app for searching, reading, and exploring the Holy Quran and all major Hadith collections.

---

## Features

### 📖 Quran Reader
- Browse all 114 Surahs with Arabic names, revelation type, and verse count
- **Mushaf Mode**: Traditional 15-line per page paged format with golden border styling
- **Card Mode**: Per-ayah reading with translations and transliterations
- Navigate by Surah, Juz (1–30), or Page (1–604)
- Bismillah header, Sajda indicators
- Toggle translations and transliterations

### 📚 Hadith Collections
All 8 major collections via `hadithapi.pages.dev`:
- Sahih al-Bukhari (7,563 hadiths)
- Sahih Muslim (7,500)
- Sunan Abu Dawud (5,274)
- Jami' al-Tirmidhi (3,956)
- Sunan Ibn Majah (4,341)
- Sunan an-Nasa'i (5,758)
- Muwatta Imam Malik (1,852)
- Musnad Ahmad (27,647)

Browse by chapter/book, read Arabic + English/Urdu text, grade badges (Sahih/Hasan).

### 🔍 AI-Powered Search
- Semantic search using Claude AI across both Quran and Hadith
- Returns relevant ayahs (with Arabic text) + hadiths for any topic
- Filter results: All / Quran / Hadith
- Related topics suggestions
- Supports English, Urdu, Arabic query input

### 🌐 Multi-Language
- **English** — Full support
- **اردو (Urdu)** — Full UI + Nastaliq script for Hadith/Quran text
- **العربية (Arabic)** — Full RTL layout, Arabic UI labels
- Switch language in Settings; app rebuilds automatically

### 📥 Offline Mode
- Download complete Quran (all 114 surahs)
- Download any/all Hadith collections
- Progress indicator during download
- Reads from local storage when offline

### 🔖 Bookmarks
- Bookmark any ayah or hadith
- Stored locally with `shared_preferences`
- View, remove bookmarks from Bookmarks screen

### 🎵 Audio (Ready to integrate)
- Audio state management via Riverpod
- Integrate `just_audio` with any Quranic recitation CDN URL
- Per-ayah play/pause controls in reader

### Daily Ayah
- Home screen shows a different ayah each day (rotates by day of month)

---

## Setup

```bash
# Install Flutter (https://flutter.dev/docs/get-started/install)
flutter pub get

# Add fonts to assets/fonts/:
#   - Scheherazade New (Arabic): https://fonts.google.com/specimen/Scheherazade+New
#   - Noto Nastaliq Urdu: https://fonts.google.com/noto/specimen/Noto+Nastaliq+Urdu

# Run
flutter run
```

## API Sources

| Source | URL |
|--------|-----|
| Quran API | https://quranapi.pages.dev/api |
| Hadith API | https://hadithapi.pages.dev/api |
| AI Search | Claude claude-sonnet-4-20250514 via Anthropic API |

### Quran API Endpoints Used
```
GET /surah.json          → List of all 114 surahs
GET /surah/{no}.json     → Full surah with ayahs, translations
GET /page/{no}.json      → Quran page
GET /juz/{no}.json       → Juz content
```

### Hadith API Endpoints Used
```
GET /{collection}/chapters           → Chapter list
GET /{collection}/hadiths/{chapter}  → Hadiths in a chapter
GET /{collection}/hadiths?search=... → Keyword search
```

---

## Project Structure

```
lib/
├── core/
│   ├── constants/      # API URLs, collections list
│   ├── localization/   # en/ur/ar strings
│   ├── theme/          # Dark Islamic theme, colors, Arabic styles
│   └── utils/          # Router (GoRouter)
├── features/
│   ├── home/           # Home screen, daily ayah, feature grid
│   ├── quran/          # Surah list, reader (Mushaf + Card mode)
│   ├── hadith/         # Collection browser, chapter list, hadith reader
│   ├── search/         # AI semantic search screen
│   ├── downloads/      # Offline download manager
│   ├── bookmarks/      # Saved ayahs & hadiths
│   └── settings/       # Language, text size, about
└── shared/
    ├── widgets/        # Reusable cards (HadithCard, QuranAyahCard)
    └── services/       # API services, download service, bookmark service
```

## State Management

Uses **Flutter Riverpod** throughout:
- `surahListProvider` — FutureProvider for surah list
- `surahDetailProvider(n)` — FutureProvider.family for surah content
- `chaptersProvider(collection)` — FutureProvider.family for chapters
- `readingPositionProvider` — StateNotifierProvider for last read position
- `audioProvider` — StateNotifierProvider for audio playback state
- `localeProvider` — StateProvider for current language

## Recommended Next Steps

1. **Add Arabic/Urdu fonts** to `assets/fonts/` directory
2. **Audio recitation**: Wire `just_audio` in `QuranReaderScreen` using:
   `https://everyayah.com/data/Alafasy_128kbps/{surah:03d}{ayah:03d}.mp3`
3. **Tafsir**: Add tafsir tab in Quran reader using tafsir API
4. **User accounts**: Firebase Auth for cloud sync of bookmarks
5. **Push notifications**: Daily ayah via FCM
6. **Widget**: Home screen widget showing daily ayah
7. **App Store**: Add `android/` and `ios/` directories via `flutter create`
