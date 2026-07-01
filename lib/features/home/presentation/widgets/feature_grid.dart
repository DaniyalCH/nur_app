import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/localization/app_localizations.dart';

class FeatureGrid extends StatelessWidget {
  const FeatureGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = [
      _GridItem(icon: Icons.menu_book, label: l.get('quran'), color: AppColors.quranGreen, route: '/quran'),
      _GridItem(icon: Icons.library_books, label: l.get('hadith'), color: AppColors.hadithBlue, route: '/hadith'),
      _GridItem(icon: Icons.search, label: l.get('search'), color: AppColors.gold, route: '/search'),
      _GridItem(icon: Icons.download, label: l.get('downloads'), color: const Color(0xFFB08A50), route: '/downloads'),
      _GridItem(icon: Icons.bookmark, label: l.get('bookmarks'), color: const Color(0xFF8A70C4), route: '/bookmarks'),
      _GridItem(icon: Icons.settings, label: l.get('settings'), color: AppColors.textMuted, route: '/settings'),
    ];
    return GridView.builder(
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.1,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) => GestureDetector(
        onTap: () => context.go(items[i].route),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                color: items[i].color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(items[i].icon, color: items[i].color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(items[i].label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontFamily: 'Lato'), textAlign: TextAlign.center),
          ]),
        ),
      ),
    );
  }
}

class _GridItem {
  final IconData icon;
  final String label;
  final Color color;
  final String route;
  const _GridItem({required this.icon, required this.label, required this.color, required this.route});
}
