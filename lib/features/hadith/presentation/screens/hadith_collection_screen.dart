import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../providers/hadith_provider.dart';
import '../../data/models/hadith_model.dart';

class HadithCollectionScreen extends ConsumerWidget {
  final String collection;
  const HadithCollectionScreen({super.key, required this.collection});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chaptersAsync = ref.watch(chaptersProvider(collection));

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
          title: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: collection,
              isDense: true,
              dropdownColor: AppColors.surface,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontFamily: 'Lato', fontWeight: FontWeight.w600),
              items: AppConstants.hadithCollections.map((item) {
                final slug = item['slug'] as String;
                return DropdownMenuItem<String>(
                  value: slug,
                  child: Text(item['name'] as String, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null && value != collection) {
                  context.go('/hadith/$value');
                }
              },
            ),
          ),
        ),
        body: chaptersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator(color: AppColors.gold)),
          error: (e, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Error loading chapters: $e', style: const TextStyle(color: AppColors.error), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.refresh(chaptersProvider(collection)),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.surface),
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
          data: (chapters) => ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: chapters.length,
            itemBuilder: (ctx, i) => _ChapterTile(chapter: chapters[i], collection: collection),
          ),
        ),
      ),
    );
  }
}

class _ChapterTile extends StatelessWidget {
  final HadithChapter chapter;
  final String collection;
  const _ChapterTile({required this.chapter, required this.collection});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/hadith/$collection/${chapter.chapterNumber}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card, borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.hadithBlue.withValues(alpha: 0.5))),
            child: Center(child: Text('${chapter.chapterNumber}', style: const TextStyle(fontSize: 12, color: AppColors.hadithBlue, fontFamily: 'Lato', fontWeight: FontWeight.w700))),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(chapter.englishTitle, style: const TextStyle(fontSize: 14, color: AppColors.textPrimary, fontFamily: 'Merriweather', fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            if (chapter.arabicTitle.isNotEmpty)
              Text(chapter.arabicTitle, style: arabicStyle(size: 14, color: AppColors.arabicText), textDirection: TextDirection.rtl),
            if (chapter.totalHadith > 0)
              Text('${chapter.totalHadith} hadiths', style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontFamily: 'Lato')),
          ])),
          const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textMuted),
        ]),
      ),
    );
  }
}

