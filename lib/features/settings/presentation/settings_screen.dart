import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/app_localizations.dart';

final localeProvider = StateProvider<Locale>((_) => const Locale('en'));
final fontSizeProvider = StateProvider<double>((_) => 1.0); // 0.8 small, 1.0 normal, 1.2 large

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final fontSize = ref.watch(fontSizeProvider);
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
        appBar: AppBar(title: Text(l.get('settings'))),
        body: ListView(padding: const EdgeInsets.all(20), children: [
        _ActionTile(label: 'Bookmarks', subtitle: 'Open saved Quran and hadith bookmarks', onTap: () => context.go('/bookmarks')),
        const SizedBox(height: 12),
        _ActionTile(label: 'Read Complete Quran', subtitle: 'Start the full page-by-page reading flow', onTap: () => context.go('/quran')),
        const SizedBox(height: 24),
        _SectionHeader(label: 'Language'),
        const SizedBox(height: 12),
        ...AppConstants.languages.map((lang) => _RadioTile(
          label: '${lang["native"]} — ${lang["label"]}',
          selected: locale.languageCode == lang['code'],
          onTap: () => ref.read(localeProvider.notifier).state = Locale(lang['code']!),
        )),
        const SizedBox(height: 24),
        _SectionHeader(label: 'Text Size'),
        const SizedBox(height: 12),
        Row(children: [
          const Text('A', style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Merriweather')),
          Expanded(child: Slider(
            value: fontSize, min: 0.8, max: 1.4, divisions: 3,
            activeColor: AppColors.gold, inactiveColor: AppColors.cardBorder,
            onChanged: (v) => ref.read(fontSizeProvider.notifier).state = v,
          )),
          const Text('A', style: TextStyle(fontSize: 20, color: AppColors.textMuted, fontFamily: 'Merriweather')),
        ]),
        const SizedBox(height: 24),
        _SectionHeader(label: 'About'),
        const SizedBox(height: 12),
        _InfoTile(label: 'App Version', value: '1.0.0'),
        _InfoTile(label: 'Quran Source', value: 'quranapi.pages.dev'),
        _InfoTile(label: 'Hadith Source', value: 'hadithapi.pages.dev'),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.cardBorder)),
          child: Column(children: [
            Text('بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ', style: arabicStyle(size: 20, color: AppColors.gold), textAlign: TextAlign.center, textDirection: TextDirection.rtl),
            const SizedBox(height: 10),
            const Text('In the name of Allah, the Most Gracious, the Most Merciful', style: TextStyle(fontSize: 13, color: AppColors.textMuted, fontFamily: 'Merriweather', fontStyle: FontStyle.italic, height: 1.6), textAlign: TextAlign.center),
          ]),
        ),
      ]),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});
  @override Widget build(BuildContext context) => Text(label.toUpperCase(), style: const TextStyle(fontSize: 11, letterSpacing: 4, color: AppColors.gold, fontFamily: 'Lato', fontWeight: FontWeight.w700));
}

class _RadioTile extends StatelessWidget {
  final String label; final bool selected; final VoidCallback onTap;
  const _RadioTile({required this.label, required this.selected, required this.onTap});
  @override Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: selected ? AppColors.gold.withValues(alpha: 0.08) : AppColors.card,
        border: Border.all(color: selected ? AppColors.gold : AppColors.cardBorder),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(children: [
        Icon(selected ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: selected ? AppColors.gold : AppColors.textMuted, size: 20),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(fontSize: 15, color: selected ? AppColors.textPrimary : AppColors.textSecondary, fontFamily: 'Merriweather')),
      ]),
    ),
  );
}

class _ActionTile extends StatelessWidget {
  final String label; final String subtitle; final VoidCallback onTap;
  const _ActionTile({required this.label, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.cardBorder)),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 14, color: AppColors.textPrimary, fontFamily: 'Merriweather', fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Lato')),
        ])),
        const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textMuted),
      ]),
    ),
  );
}

class _InfoTile extends StatelessWidget {
  final String label, value;
  const _InfoTile({required this.label, required this.value});
  @override Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.cardBorder)),
    child: Row(children: [
      Text(label, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, fontFamily: 'Lato')),
      const Spacer(),
      Text(value, style: const TextStyle(fontSize: 13, color: AppColors.textMuted, fontFamily: 'Lato')),
    ]),
  );
}
