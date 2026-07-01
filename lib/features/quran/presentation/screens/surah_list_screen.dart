import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/localization/app_localizations.dart';
import '../providers/quran_provider.dart';
import '../../data/models/surah_model.dart';

class SurahListScreen extends ConsumerStatefulWidget {
  const SurahListScreen({super.key});

  @override
  ConsumerState<SurahListScreen> createState() => _SurahListScreenState();
}

class _SurahListScreenState extends ConsumerState<SurahListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final surahsAsync = ref.watch(surahListProvider);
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
        title: Text(l.get('quran')),
        bottom: TabBar(
          controller: _tabs,
          labelColor: AppColors.gold,
          unselectedLabelColor: AppColors.textMuted,
          indicatorColor: AppColors.gold,
          labelStyle: const TextStyle(fontFamily: 'Lato', fontSize: 12, letterSpacing: 1.5),
          tabs: const [Tab(text: 'SURAH'), Tab(text: 'JUZ'), Tab(text: 'PAGE')],
        ),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.quranGreen.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.quranGreen.withValues(alpha: 0.3)),
              ),
              child: Row(children: [
                Expanded(child: Text('Read the complete Quran from start to end, page by page.', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontFamily: 'Merriweather'))),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () => context.go('/quran'),
                  icon: const Icon(Icons.menu_book, size: 16),
                  label: const Text('Read Quran'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.quranGreen),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search Surah...',
                prefixIcon: const Icon(Icons.search, color: AppColors.gold, size: 20),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
          ),
        ),
        Expanded(child: TabBarView(controller: _tabs, children: [
          // Surah list
          surahsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator(color: AppColors.gold)),
            error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: AppColors.error))),
            data: (surahs) {
              final filtered = _searchQuery.isEmpty
                  ? surahs
                  : surahs.where((s) =>
                      s.englishName.toLowerCase().contains(_searchQuery) ||
                      s.arabicName.contains(_searchQuery) ||
                      s.number.toString() == _searchQuery).toList();
              return ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (ctx, i) => _SurahTile(surah: filtered[i]),
              );
            },
          ),
          // Juz list
          ListView.builder(
            itemCount: 30,
            itemBuilder: (ctx, i) => ListTile(
              leading: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.gold.withValues(alpha: 0.4))),
                child: Center(child: Text('${i+1}', style: const TextStyle(color: AppColors.gold, fontSize: 13, fontFamily: 'Lato', fontWeight: FontWeight.w700))),
              ),
              title: Text('Juz ${i+1}', style: const TextStyle(color: AppColors.textPrimary, fontFamily: 'Merriweather')),
              subtitle: Text('Part ${i+1} of 30', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textMuted),
              onTap: () => context.push('/quran/juz/${i+1}'),
            ),
          ),
          // Page list
          GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 1.2,
            ),
            itemCount: 604,
            itemBuilder: (ctx, i) => GestureDetector(
              onTap: () => context.push('/quran/page/${i+1}'),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Center(child: Text('${i+1}', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontFamily: 'Lato'))),
              ),
            ),
          ),
        ])),
      ]),
      ),
    );
  }
}

class _SurahTile extends StatelessWidget {
  final SurahModel surah;
  const _SurahTile({required this.surah});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/quran/surah/${surah.number}'),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.quranGreen.withValues(alpha: 0.1), border: Border.all(color: AppColors.quranGreen.withValues(alpha: 0.4))),
            child: Center(child: Text('${surah.number}', style: const TextStyle(fontSize: 12, color: AppColors.quranGreen, fontFamily: 'Lato', fontWeight: FontWeight.w700))),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(surah.englishName, style: const TextStyle(fontSize: 15, color: AppColors.textPrimary, fontFamily: 'Merriweather', fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: AppColors.quranGreen.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(3)),
                child: Text(surah.revelationType, style: const TextStyle(fontSize: 10, color: AppColors.quranGreen, fontFamily: 'Lato', letterSpacing: 0.5)),
              ),
              const SizedBox(width: 8),
              Text('${surah.totalAyah} verses', style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontFamily: 'Lato')),
            ]),
          ])),
          Text(surah.arabicName, style: arabicStyle(size: 20)),
        ]),
      ),
    );
  }
}
