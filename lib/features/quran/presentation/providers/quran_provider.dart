import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/surah_model.dart';
import '../../../../shared/services/quran_api_service.dart';

final quranApiProvider = Provider((_) => QuranApiService());

final surahListProvider = FutureProvider<List<SurahModel>>((ref) async {
  return ref.read(quranApiProvider).getSurahList();
});

final surahDetailProvider = FutureProvider.family<Map<String, dynamic>, int>((ref, surahNo) async {
  return ref.read(quranApiProvider).getSurah(surahNo);
});

final quranPageProvider = FutureProvider.family<Map<String, dynamic>, int>((ref, pageNo) async {
  return ref.read(quranApiProvider).getPage(pageNo);
});

// Current reading position
class ReadingPosition {
  final int surah;
  final int ayah;
  final int page;
  const ReadingPosition({this.surah = 1, this.ayah = 1, this.page = 1});
}

class ReadingPositionNotifier extends StateNotifier<ReadingPosition> {
  ReadingPositionNotifier() : super(const ReadingPosition());
  void update({int? surah, int? ayah, int? page}) {
    state = ReadingPosition(
      surah: surah ?? state.surah,
      ayah: ayah ?? state.ayah,
      page: page ?? state.page,
    );
  }
}

final readingPositionProvider = StateNotifierProvider<ReadingPositionNotifier, ReadingPosition>(
  (_) => ReadingPositionNotifier(),
);

// Audio playback
class AudioState {
  final bool isPlaying;
  final int? currentAyah;
  final String reciter;
  const AudioState({this.isPlaying = false, this.currentAyah, this.reciter = 'Mishary Rashid Al-Afasy'});
}

class AudioNotifier extends StateNotifier<AudioState> {
  AudioNotifier() : super(const AudioState());
  void play(int ayah) => state = AudioState(isPlaying: true, currentAyah: ayah, reciter: state.reciter);
  void pause() => state = AudioState(isPlaying: false, currentAyah: state.currentAyah, reciter: state.reciter);
  void stop() => state = const AudioState();
  void setReciter(String r) => state = AudioState(isPlaying: state.isPlaying, currentAyah: state.currentAyah, reciter: r);
}

final audioProvider = StateNotifierProvider<AudioNotifier, AudioState>((_) => AudioNotifier());
