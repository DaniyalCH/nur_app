import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class GoldDivider extends StatelessWidget {
  final double indent;
  const GoldDivider({super.key, this.indent = 0});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: EdgeInsets.symmetric(horizontal: indent),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.transparent, AppColors.gold, AppColors.goldLight, AppColors.gold, Colors.transparent],
        ),
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  final String label;
  final Color color;
  const SectionLabel({super.key, required this.label, this.color = AppColors.gold});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Text(label.toUpperCase(), style: TextStyle(fontSize: 11, letterSpacing: 4, color: color, fontFamily: 'Lato', fontWeight: FontWeight.w700)),
      const SizedBox(width: 12),
      Expanded(child: Container(height: 1, color: color.withValues(alpha: 0.2))),
    ]);
  }
}

class NurChip extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool selected;
  const NurChip({super.key, required this.label, this.onTap, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.gold.withValues(alpha: 0.15) : AppColors.surfaceElevated,
          border: Border.all(color: selected ? AppColors.gold : AppColors.cardBorder),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: TextStyle(
          fontSize: 12, color: selected ? AppColors.gold : AppColors.textMuted,
          fontFamily: 'Lato', letterSpacing: 0.3,
        )),
      ),
    );
  }
}

class LoadingShimmer extends StatelessWidget {
  final double height;
  final double? width;
  const LoadingShimmer({super.key, this.height = 20, this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height, width: width,
      decoration: BoxDecoration(
        color: AppColors.cardBorder,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
