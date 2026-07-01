import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/localization/app_localizations.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const SizedBox(height: 40),
      Text(l.get('app_name'), style: const TextStyle(
        fontFamily: 'Cinzel', fontSize: 52, color: AppColors.gold, fontWeight: FontWeight.w400, letterSpacing: 4,
      )),
      const SizedBox(height: 6),
      Text(l.get('app_subtitle'), style: const TextStyle(
        fontSize: 12, letterSpacing: 4, color: AppColors.textMuted, fontFamily: 'Lato',
      )),
      const SizedBox(height: 14),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: const [
        _Dot(), SizedBox(width: 8),
        Text('☽', style: TextStyle(color: AppColors.gold, fontSize: 16)),
        SizedBox(width: 8), _Dot(), SizedBox(width: 8),
        Text('✦', style: TextStyle(color: AppColors.gold, fontSize: 12)),
        SizedBox(width: 8), _Dot(),
      ]),
    ]);
  }
}

class _Dot extends StatelessWidget {
  const _Dot();
  @override
  Widget build(BuildContext context) => Container(
    width: 4, height: 4,
    decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.gold),
  );
}
