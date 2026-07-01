import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_theme.dart';
import '../../features/hadith/data/models/hadith_model.dart';
import '../../core/localization/app_localizations.dart';

class HadithCard extends StatefulWidget {
  final HadithModel hadith;
  final String language;
  final bool showArabic;
  const HadithCard({super.key, required this.hadith, this.language = 'en', this.showArabic = true});

  @override
  State<HadithCard> createState() => _HadithCardState();
}

class _HadithCardState extends State<HadithCard> {
  bool _expanded = false;

  String get _displayText {
    switch (widget.language) {
      case 'ur': return widget.hadith.urduText;
      case 'ar': return widget.hadith.arabicText;
      default:   return widget.hadith.englishText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: const BorderSide(color: AppColors.hadithBlue, width: 3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.hadith.collection.toUpperCase(), style: const TextStyle(fontSize: 11, letterSpacing: 3, color: AppColors.hadithBlue, fontFamily: 'Lato', fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(widget.hadith.reference, style: const TextStyle(fontSize: 13, color: AppColors.textMuted, fontFamily: 'Lato')),
            ])),
            if (widget.hadith.grade.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: widget.hadith.grade == 'Sahih' ? AppColors.quranGreen : AppColors.gold),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(widget.hadith.grade, style: TextStyle(
                  fontSize: 11, letterSpacing: 1,
                  color: widget.hadith.grade == 'Sahih' ? AppColors.quranGreen : AppColors.gold,
                  fontFamily: 'Lato', fontWeight: FontWeight.w700,
                )),
              ),
          ]),
        ),
        if (widget.showArabic && widget.hadith.arabicText.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Text(widget.hadith.arabicText, style: arabicStyle(size: 18), textAlign: TextAlign.right, textDirection: TextDirection.rtl),
          ),
        if (widget.hadith.narrator.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(children: [
              const Text('Narrated by ', style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Lato')),
              Text(widget.hadith.narrator, style: const TextStyle(fontSize: 12, color: AppColors.hadithBlue, fontFamily: 'Lato', fontStyle: FontStyle.italic)),
            ]),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Text(
            _displayText,
            style: widget.language == 'ur'
                ? urduStyle(size: 16)
                : const TextStyle(fontSize: 15, color: AppColors.textSecondary, fontFamily: 'Merriweather', height: 1.8),
            textDirection: widget.language == 'ur' || widget.language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
            maxLines: _expanded ? null : 4,
            overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: Row(children: [
            if (_displayText.length > 200)
              TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                child: Text(_expanded ? 'Show less' : 'Read more', style: const TextStyle(fontSize: 12, color: AppColors.gold, fontFamily: 'Lato')),
              ),
            const Spacer(),
            IconButton(icon: const Icon(Icons.copy, size: 18, color: AppColors.textMuted), onPressed: () {
              Clipboard.setData(ClipboardData(text: _displayText));
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied'), duration: Duration(seconds: 1)));
            }),
            IconButton(icon: const Icon(Icons.share, size: 18, color: AppColors.textMuted), onPressed: () {
              Share.share('\${widget.hadith.arabicText}\n\n\$_displayText\n\n— \${widget.hadith.reference}');
            }),
            IconButton(icon: const Icon(Icons.bookmark_border, size: 18, color: AppColors.textMuted), onPressed: () {}),
          ]),
        ),
      ]),
    );
  }
}
