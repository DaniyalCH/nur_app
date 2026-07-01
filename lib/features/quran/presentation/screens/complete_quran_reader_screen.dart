import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/services/bookmark_service.dart';
import '../../../../shared/services/quran_api_service.dart';
import '../../../../shared/services/quran_progress_service.dart';
import '../../data/models/surah_model.dart';

class CompleteQuranReaderScreen extends ConsumerStatefulWidget {
  const CompleteQuranReaderScreen({super.key});

  @override
  ConsumerState<CompleteQuranReaderScreen> createState() => _CompleteQuranReaderScreenState();
}

class _CompleteQuranReaderScreenState extends ConsumerState<CompleteQuranReaderScreen> with WidgetsBindingObserver {
  final _quranApi = QuranApiService();
  final _progressService = QuranProgressService();
  final _bookmarkService = BookmarkService();
  late final PageController _pageController;

  List<AyahModel> _ayahs = [];
  List<List<AyahModel>> _pages = const [];
  Map<int, String> _surahNames = {};
  bool _loading = true;
  bool _showTranslation = true;
  bool _bookmarked = false;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pageController = PageController();
    _loadFullQuran();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadFullQuran() async {
    try {
      final surahs = await _quranApi.getSurahList();
      final names = {for (final surah in surahs) surah.number: surah.englishName};
      final ayahs = <AyahModel>[];
      for (final surah in surahs) {
        final data = await _quranApi.getSurah(surah.number);
        ayahs.addAll(_quranApi.parseAyahs(data, surah.number));
      }
      final pages = <List<AyahModel>>[];
      for (var i = 0; i < ayahs.length; i += 15) {
        pages.add(ayahs.sublist(i, math.min(i + 15, ayahs.length)));
      }
      final progress = await _progressService.load();
      if (!mounted) return;
      setState(() {
        _ayahs = ayahs;
        _pages = pages;
        _surahNames = names;
        _loading = false;
        _currentPage = progress.pageIndex.clamp(0, pages.isEmpty ? 0 : pages.length - 1);
      });
      if (pages.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _pageController.jumpToPage(_currentPage));
      }
      _updateBookmarkStatus();
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Unable to load Quran: $e')));
    }
  }

  Future<void> _updateBookmarkStatus() async {
    final pageId = 'quran-page-${_currentPage + 1}';
    final bookmarked = await _bookmarkService.isBookmarked(pageId);
    if (mounted) setState(() => _bookmarked = bookmarked);
  }

  Future<void> _saveProgress() async {
    final pageIndex = _currentPage.clamp(0, _pages.isEmpty ? 0 : _pages.length - 1);
    final firstAyah = _pages.isNotEmpty && _pages[pageIndex].isNotEmpty ? _pages[pageIndex].first : null;
    await _progressService.save(QuranReadingProgress(
      pageIndex: pageIndex,
      surahNumber: firstAyah?.surahNumber ?? 1,
      ayahNumber: firstAyah?.ayahNumber ?? 1,
    ));
  }

  Future<void> _toggleBookmark() async {
    final pageId = 'quran-page-${_currentPage + 1}';
    final firstAyah = _pages.isNotEmpty && _pages[_currentPage].isNotEmpty ? _pages[_currentPage].first : null;
    final pageLabel = 'Page ${_currentPage + 1}';
    final surahName = firstAyah == null ? 'Quran' : _surahNames[firstAyah.surahNumber] ?? 'Surah ${firstAyah.surahNumber}';
    final item = BookmarkItem(
      type: 'quran',
      id: pageId,
      title: pageLabel,
      subtitle: 'Continue from $surahName, ayah ${firstAyah?.ayahNumber ?? 1}',
      text: 'Bookmarked Quran page ${_currentPage + 1}',
      arabicText: '',
      savedAt: DateTime.now(),
    );
    if (_bookmarked) {
      await _bookmarkService.remove(pageId);
    } else {
      await _bookmarkService.add(item);
    }
    await _updateBookmarkStatus();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _saveProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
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
        appBar: AppBar(
          title: Text('Complete Quran', style: const TextStyle(fontFamily: 'Cinzel')),
          actions: [
            IconButton(
              icon: Icon(_bookmarked ? Icons.bookmark : Icons.bookmark_border),
              onPressed: _pages.isEmpty ? null : _toggleBookmark,
              tooltip: 'Bookmark page',
            ),
            IconButton(
              icon: Icon(_showTranslation ? Icons.translate : Icons.translate_outlined),
              onPressed: () => setState(() => _showTranslation = !_showTranslation),
              tooltip: 'Show translation',
            ),
            IconButton(icon: const Icon(Icons.format_list_bulleted), onPressed: () => context.go('/quran/surahs'), tooltip: 'Browse surahs'),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.gold))
            : _pages.isEmpty
                ? Center(child: Text(l.get('quran')))
                : Stack(children: [
                    PageView.builder(
                      controller: _pageController,
                      itemCount: _pages.length,
                      onPageChanged: (index) {
                        _currentPage = index;
                        _updateBookmarkStatus();
                        _saveProgress();
                      },
                      itemBuilder: (context, index) => _FullPageView(
                        ayahs: _pages[index],
                        pageNumber: index + 1,
                        showTranslation: _showTranslation,
                        surahNames: _surahNames,
                      ),
                    ),
                    Positioned(
                      bottom: 18,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.surface.withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
                          ),
                          child: Text('Page ${_currentPage + 1} / ${_pages.length}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Lato')),
                        ),
                      ),
                    ),
                  ]),
      ),
    );
  }
}

class _FullPageView extends StatelessWidget {
  final List<AyahModel> ayahs;
  final int pageNumber;
  final bool showTranslation;
  final Map<int, String> surahNames;

  const _FullPageView({required this.ayahs, required this.pageNumber, required this.showTranslation, required this.surahNames});

  @override
  Widget build(BuildContext context) {
    final first = ayahs.isNotEmpty ? ayahs.first : null;
    final pageSurahLabel = first == null ? 'Quran' : (surahNames[first.surahNumber] ?? 'Surah ${first.surahNumber}');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 72),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF3E0),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
          boxShadow: [BoxShadow(color: AppColors.gold.withValues(alpha: 0.08), blurRadius: 18)],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Page $pageNumber', style: const TextStyle(fontSize: 11, color: Color(0xFF8A7D6A), fontFamily: 'Lato', letterSpacing: 2)),
          const SizedBox(height: 4),
          Text(pageSurahLabel, style: const TextStyle(fontSize: 13, color: AppColors.quranGreen, fontFamily: 'Cinzel')),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFD4AF37)),
          const SizedBox(height: 8),
          ...ayahs.map((ayah) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(
                ayah.arabic,
                style: quranArabicStyle(size: 22),
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 4),
              Text('﴿${ayah.ayahNumber}﴾', style: const TextStyle(fontSize: 12, color: Color(0xFF8A5000), fontFamily: 'Lato', fontWeight: FontWeight.w700)),
              if (showTranslation) ...[
                const SizedBox(height: 6),
                Text(
                  ayah.englishTranslation.isNotEmpty ? ayah.englishTranslation : ayah.urduTranslation,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF3A2A10), fontFamily: 'Merriweather', height: 1.7),
                ),
              ],
            ]),
          )),
        ]),
      ),
    );
  }
}
