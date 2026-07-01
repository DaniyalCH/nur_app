import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../features/quran/presentation/providers/quran_provider.dart';

// Show Al-Fatiha ayah 1 as daily ayah (rotate by day in prod)
class DailyAyahCard extends ConsumerWidget {
  const DailyAyahCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final surahAsync = ref.watch(surahDetailProvider(1));
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [AppColors.surfaceElevated, AppColors.card],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.auto_awesome, size: 14, color: AppColors.gold),
          const SizedBox(width: 8),
          Text(l.get('daily_ayah').toUpperCase(), style: const TextStyle(fontSize: 11, letterSpacing: 3, color: AppColors.gold, fontFamily: 'Lato', fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 16),
        surahAsync.when(
          loading: () => Column(children: [
            Container(height: 2, color: AppColors.gold.withValues(alpha: 0.3)),
            const SizedBox(height: 10),
            const LinearProgressIndicator(color: AppColors.gold, backgroundColor: AppColors.cardBorder),
          ]),
          error: (e, _) => const Text('Unable to load', style: TextStyle(color: AppColors.textMuted)),
          data: (data) {
            final arabicList = (data['arabic1'] as List?)?.cast<String>()
              ?? (data['arabic'] as List?)?.cast<String>()
              ?? [];
            final engList = (data['english'] as List?)?.cast<String>()
              ?? (data['translation'] as List?)?.cast<String>()
              ?? [];
            if (arabicList.isEmpty) return const SizedBox();
            // Day-based rotation
            final dayIdx = DateTime.now().day % arabicList.length;
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(arabicList[dayIdx], style: arabicStyle(size: 22), textAlign: TextAlign.right, textDirection: TextDirection.rtl),
              const SizedBox(height: 12),
              Container(height: 1, color: AppColors.gold.withValues(alpha: 0.2)),
              const SizedBox(height: 12),
              Text('"${engList.length > dayIdx ? engList[dayIdx] : ""}"', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, fontFamily: 'Merriweather', fontStyle: FontStyle.italic, height: 1.8)),
              const SizedBox(height: 10),
              Text('Al-Fatiha (${dayIdx + 1})', style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontFamily: 'Lato', letterSpacing: 1)),
            ]);
          },
        ),
      ]),
    );
  }
}
