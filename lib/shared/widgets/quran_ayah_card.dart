import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_theme.dart';
import '../../features/quran/data/models/surah_model.dart';

class QuranAyahCard extends StatelessWidget {
  final AyahModel ayah;
  final String surahName;
  final String language;
  final bool showTransliteration;
  final bool isPlaying;
  final VoidCallback? onPlayTap;

  const QuranAyahCard({
    super.key, required this.ayah, required this.surahName,
    this.language = 'en', this.showTransliteration = false,
    this.isPlaying = false, this.onPlayTap,
  });

  String get _translation => language == 'ur' ? ayah.urduTranslation : ayah.englishTranslation;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: const BorderSide(color: AppColors.quranGreen, width: 3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Row(children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.quranGreen.withValues(alpha: 0.6)),
              ),
              child: Center(child: Text('${ayah.ayahNumber}', style: const TextStyle(fontSize: 12, color: AppColors.quranGreen, fontFamily: 'Lato', fontWeight: FontWeight.w700))),
            ),
            const SizedBox(width: 10),
            Text(surahName, style: const TextStyle(fontSize: 14, color: AppColors.quranGreen, fontFamily: 'Cinzel')),
            const Spacer(),
            if (ayah.sajda != null)
              const Padding(
                padding: EdgeInsets.only(right: 8),
                child: Text('SAJDA', style: TextStyle(fontSize: 10, letterSpacing: 2, color: AppColors.gold, fontFamily: 'Lato', fontWeight: FontWeight.w700)),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Text(
            ayah.arabic,
            style: quranArabicStyle(size: 24),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
        ),
        if (showTransliteration && ayah.englishTransliteration.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Text(ayah.englishTransliteration, style: const TextStyle(fontSize: 13, color: AppColors.textMuted, fontStyle: FontStyle.italic, fontFamily: 'Merriweather', height: 1.6)),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
          child: Text(
            _translation,
            style: language == 'ur'
                ? urduStyle(size: 16)
                : const TextStyle(fontSize: 15, color: AppColors.textSecondary, fontFamily: 'Merriweather', height: 1.8),
            textDirection: language == 'ur' ? TextDirection.rtl : TextDirection.ltr,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
          child: Row(children: [
            if (onPlayTap != null)
              IconButton(
                icon: Icon(isPlaying ? Icons.pause_circle : Icons.play_circle_outline, size: 22, color: AppColors.gold),
                onPressed: onPlayTap,
              ),
            const Spacer(),
            IconButton(icon: const Icon(Icons.copy, size: 18, color: AppColors.textMuted), onPressed: () {
              Clipboard.setData(ClipboardData(text: '${ayah.arabic}\n\n$_translation'));
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied'), duration: Duration(seconds: 1)));
            }),
            IconButton(icon: const Icon(Icons.share, size: 18, color: AppColors.textMuted), onPressed: () {
              Share.share('${ayah.arabic}\n\n$_translation\n\n— $surahName (${ayah.ayahNumber})');
            }),
            IconButton(icon: const Icon(Icons.bookmark_border, size: 18, color: AppColors.textMuted), onPressed: () {}),
          ]),
        ),
      ]),
    );
  }
}
