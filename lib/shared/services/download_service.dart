import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'quran_api_service.dart';
import 'hadith_api_service.dart';

enum DownloadStatus { notDownloaded, downloading, downloaded, error }

class DownloadProgress {
  final double progress; // 0.0 - 1.0
  final String message;
  final DownloadStatus status;
  const DownloadProgress({required this.progress, required this.message, required this.status});
}

class DownloadService {
  final _quranApi = QuranApiService();
  final _hadithApi = HadithApiService();

  Future<Directory> get _dir async {
    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory('${appDir.path}/nur_offline');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<bool> isQuranDownloaded() async {
    final dir = await _dir;
    return File('${dir.path}/quran_full.json').existsSync();
  }

  Future<bool> isHadithDownloaded(String collection) async {
    final dir = await _dir;
    return File('${dir.path}/hadith_$collection.json').existsSync();
  }

  Stream<DownloadProgress> downloadQuran() async* {
    yield const DownloadProgress(progress: 0, message: 'Starting Quran download...', status: DownloadStatus.downloading);
    try {
      final surahs = await _quranApi.getSurahList();
      final allData = <Map<String, dynamic>>[];
      for (int i = 0; i < surahs.length; i++) {
        final data = await _quranApi.getSurah(surahs[i].number);
        allData.add(data);
        yield DownloadProgress(
          progress: (i + 1) / surahs.length,
          message: 'Downloading \${surahs[i].englishName} (\${i+1}/\${surahs.length})',
          status: DownloadStatus.downloading,
        );
      }
      final dir = await _dir;
      await File('${dir.path}/quran_full.json').writeAsString(jsonEncode(allData));
      yield const DownloadProgress(progress: 1.0, message: 'Quran downloaded successfully!', status: DownloadStatus.downloaded);
    } catch (e) {
      yield DownloadProgress(progress: 0, message: 'Error: \$e', status: DownloadStatus.error);
    }
  }

  Stream<DownloadProgress> downloadHadith(String collection) async* {
    yield DownloadProgress(progress: 0, message: 'Starting \$collection download...', status: DownloadStatus.downloading);
    try {
      final allHadiths = <Map<String, dynamic>>[];
      int page = 1;
      int total = 1;
      do {
        final data = await _hadithApi.getCollectionHadiths(collection, page: page, limit: 100);
        final hadiths = data['hadiths'] ?? data['data'] ?? [];
        allHadiths.addAll((hadiths as List).cast<Map<String, dynamic>>());
        total = data['totalHadiths'] ?? data['total'] ?? allHadiths.length;
        yield DownloadProgress(
          progress: allHadiths.length / (total == 0 ? 1 : total),
          message: 'Downloading \$collection: \${allHadiths.length}/\$total',
          status: DownloadStatus.downloading,
        );
        page++;
        if (allHadiths.length >= total || hadiths.isEmpty) break;
      } while (true);
      final dir = await _dir;
      await File('${dir.path}/hadith_$collection.json').writeAsString(jsonEncode(allHadiths));
      yield const DownloadProgress(progress: 1.0, message: 'Downloaded successfully!', status: DownloadStatus.downloaded);
    } catch (e) {
      yield DownloadProgress(progress: 0, message: 'Error: \$e', status: DownloadStatus.error);
    }
  }

  Future<List<dynamic>?> loadOfflineQuran() async {
    final dir = await _dir;
    final f = File('${dir.path}/quran_full.json');
    if (!f.existsSync()) return null;
    return jsonDecode(await f.readAsString()) as List<dynamic>;
  }

  Future<List<dynamic>?> loadOfflineHadith(String collection) async {
    final dir = await _dir;
    final f = File('${dir.path}/hadith_$collection.json');
    if (!f.existsSync()) return null;
    return jsonDecode(await f.readAsString()) as List<dynamic>;
  }
}
