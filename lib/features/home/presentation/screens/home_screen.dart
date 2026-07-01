import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../shared/widgets/gold_divider.dart';
import '../widgets/home_header.dart';
import '../widgets/daily_ayah_card.dart';
import '../widgets/feature_grid.dart';
import 'dart:math' as dart_math;
import '../../../../core/constants/app_constants.dart';



class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 220,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(children: [
              // Background pattern
              Positioned.fill(child: CustomPaint(painter: _GeometricPainter())),
              const Align(alignment: Alignment.center, child: HomeHeader()),
            ]),
          ),
          bottom: PreferredSize(preferredSize: const Size.fromHeight(1.0), child: GoldDivider()),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList(delegate: SliverChildListDelegate([
            // Search bar shortcut
            GestureDetector(
              onTap: () => context.go('/search'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(children: [
                  const Icon(Icons.search, color: AppColors.gold, size: 22),
                  const SizedBox(width: 14),
                  Text(l.get('search_placeholder'), style: const TextStyle(color: AppColors.textDisabled, fontFamily: 'Merriweather', fontSize: 14)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)), borderRadius: BorderRadius.circular(4)),
                    child: const Text('AI', style: TextStyle(fontSize: 11, color: AppColors.gold, fontFamily: 'Lato', letterSpacing: 1, fontWeight: FontWeight.w700)),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 28),
            const DailyAyahCard(),
            const SizedBox(height: 18),
            GestureDetector(
              onTap: () => context.go('/quran'),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [AppColors.quranGreen.withValues(alpha: 0.16), AppColors.card], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.quranGreen.withValues(alpha: 0.35)),
                ),
                child: Row(children: [
                  Container(width: 46, height: 46, decoration: BoxDecoration(color: AppColors.quranGreen.withValues(alpha: 0.14), shape: BoxShape.circle), child: const Icon(Icons.menu_book, color: AppColors.quranGreen)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Read the complete Quran', style: TextStyle(fontSize: 15, color: AppColors.textPrimary, fontFamily: 'Merriweather', fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('Start from page 1 and continue without picking a surah.', style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Lato')),
                  ])),
                  const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textMuted),
                ]),
              ),
            ),
            const SizedBox(height: 28),
            const SectionLabel(label: 'Explore'),
            const SizedBox(height: 16),
            const FeatureGrid(),
            const SizedBox(height: 28),
            const SectionLabel(label: 'Hadith Collections', color: AppColors.hadithBlue),
            const SizedBox(height: 16),
            const _HadithCollectionList(),
            const SizedBox(height: 28),
          ])),
        ),
      ]),
    );
  }
}

class _HadithCollectionList extends StatelessWidget {
  const _HadithCollectionList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: AppConstants.hadithCollections.map((col) => GestureDetector(
        onTap: () => GoRouter.of(context).push('/hadith/${col["slug"]}'),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(children: [
            Container(
              width: 8, height: 40,
              decoration: BoxDecoration(
                color: Color(col['color'] as int),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(col['name'] as String, style: const TextStyle(fontSize: 15, color: AppColors.textPrimary, fontFamily: 'Merriweather', fontWeight: FontWeight.w600)),
              const SizedBox(height: 3),
              Text('${col["count"]} hadiths', style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Lato')),
            ])),
            Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textMuted),
          ]),
        ),
      )).toList(),
    );
  }
}


class _GeometricPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    final cx = size.width / 2;
    final cy = size.height / 2;
    for (var r in [40.0, 80.0, 120.0, 160.0, 200.0]) {
      canvas.drawCircle(Offset(cx, cy), r, paint);
    }
    for (var i = 0; i < 8; i++) {
      final angle = i * 3.14159 / 4;
      canvas.drawLine(
        Offset(cx + 40 * dart_math.cos(angle), cy + 40 * dart_math.sin(angle)),
        Offset(cx + 200 * dart_math.cos(angle), cy + 200 * dart_math.sin(angle)),
        paint,
      );
    }
  }
  @override bool shouldRepaint(covariant CustomPainter old) => false;
}