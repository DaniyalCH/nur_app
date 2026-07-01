import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/services/download_service.dart';

class DownloadsScreen extends ConsumerStatefulWidget {
  const DownloadsScreen({super.key});

  @override
  ConsumerState<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends ConsumerState<DownloadsScreen> {
  final _service = DownloadService();
  final Map<String, DownloadProgress> _progress = {};
  Map<String, bool> _downloaded = {};

  @override
  void initState() {
    super.initState();
    _checkDownloads();
  }

  Future<void> _checkDownloads() async {
    final quranDone = await _service.isQuranDownloaded();
    final results = <String, bool>{'quran': quranDone};
    for (final col in AppConstants.hadithCollections) {
      results[col['slug']!] = await _service.isHadithDownloaded(col['slug']!);
    }
    setState(() => _downloaded = results);
  }

  void _startQuranDownload() {
    _service.downloadQuran().listen((p) {
      setState(() => _progress['quran'] = p);
      if (p.status == DownloadStatus.downloaded) _checkDownloads();
    });
  }

  void _startHadithDownload(String slug) {
    _service.downloadHadith(slug).listen((p) {
      setState(() => _progress[slug] = p);
      if (p.status == DownloadStatus.downloaded) _checkDownloads();
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        } else {
          context.go('/');
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Downloads')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
        const _InfoBox(),
        const SizedBox(height: 20),
        // Quran
        _DownloadTile(
          title: 'The Holy Quran',
          subtitle: 'Complete Quran with translations',
          icon: Icons.menu_book,
          color: AppColors.quranGreen,
          isDownloaded: _downloaded['quran'] ?? false,
          progress: _progress['quran'],
          onDownload: _startQuranDownload,
        ),
        const SizedBox(height: 10),
        // Hadith collections
        ...AppConstants.hadithCollections.map((col) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _DownloadTile(
            title: col['name'] as String,
            subtitle: '\${col["count"]} hadiths',
            icon: Icons.library_books,
            color: Color(col['color'] as int),
            isDownloaded: _downloaded[col['slug']] ?? false,
            progress: _progress[col['slug']],
            onDownload: () => _startHadithDownload(col['slug']!),
          ),
        )),
      ]),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox();
  @override Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: 0.08), border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)), borderRadius: BorderRadius.circular(8)),
    child: const Row(children: [
      Icon(Icons.info_outline, color: AppColors.gold, size: 18),
      SizedBox(width: 12),
      Expanded(child: Text('Download content to read offline without internet connection.', style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontFamily: 'Merriweather', height: 1.6))),
    ]),
  );
}

class _DownloadTile extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final Color color;
  final bool isDownloaded;
  final DownloadProgress? progress;
  final VoidCallback onDownload;
  const _DownloadTile({required this.title, required this.subtitle, required this.icon, required this.color, required this.isDownloaded, this.progress, required this.onDownload});

  bool get _isDownloading => progress?.status == DownloadStatus.downloading;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.cardBorder)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle), child: Icon(icon, color: color, size: 20)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 15, color: AppColors.textPrimary, fontFamily: 'Merriweather', fontWeight: FontWeight.w600)),
            Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Lato')),
          ])),
          if (isDownloaded)
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(border: Border.all(color: AppColors.quranGreen), borderRadius: BorderRadius.circular(20)), child: const Text('Downloaded', style: TextStyle(fontSize: 11, color: AppColors.quranGreen, fontFamily: 'Lato')))
          else if (!_isDownloading)
            ElevatedButton.icon(
              onPressed: onDownload,
              icon: const Icon(Icons.download, size: 16),
              label: const Text('Download'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), textStyle: const TextStyle(fontSize: 12)),
            ),
        ]),
        if (_isDownloading && progress != null) ...[
          const SizedBox(height: 12),
          LinearProgressIndicator(value: progress!.progress, color: color, backgroundColor: AppColors.cardBorder),
          const SizedBox(height: 6),
          Text(progress!.message, style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontFamily: 'Lato')),
        ],
      ]),
    );
  }
}
