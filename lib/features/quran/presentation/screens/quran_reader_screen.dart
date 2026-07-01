import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/localization/app_localizations.dart';
import '../providers/quran_provider.dart';
import '../../data/models/surah_model.dart';
import '../../../../shared/widgets/quran_ayah_card.dart';

/// Main Quran reader — loads surah and displays in traditional format
class QuranReaderScreen extends ConsumerStatefulWidget {
  final int surahNo;
  const QuranReaderScreen({super.key, required this.surahNo});

  @override
  ConsumerState<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends ConsumerState<QuranReaderScreen> {
  bool _showTranslation = true;
  bool _showTransliteration = false;
  String _displayMode = 'card'; // 'card' | 'mushaf'

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final surahAsync = ref.watch(surahDetailProvider(widget.surahNo));
    final surahListAsync = ref.watch(surahListProvider);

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
          title: surahListAsync.maybeWhen(
          data: (list) {
            final s = list.firstWhere((s) => s.number == widget.surahNo, orElse: () => list.first);
            return Column(children: [
              Text(s.englishName, style: const TextStyle(fontFamily: 'Cinzel', fontSize: 16, color: AppColors.textPrimary)),
              Text(s.arabicName, style: arabicStyle(size: 16, color: AppColors.gold)),
            ]);
          },
          orElse: () => Text(l.get('quran')),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.format_size), onPressed: _showDisplayOptions),
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        ],
        ),
        body: surahAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.gold)),
        error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: AppColors.error))),
        data: (data) {
          final service = ref.read(quranApiProvider);
          final ayahs = service.parseAyahs(data, widget.surahNo);
          return Column(children: [
            // Bismillah
            if (widget.surahNo != 9 && widget.surahNo != 1)
              _BismillahHeader(),
            // Mode toggle
            _ModeBar(
              mode: _displayMode,
              onModeChange: (m) => setState(() => _displayMode = m),
              showTranslation: _showTranslation,
              onTranslationToggle: () => setState(() => _showTranslation = !_showTranslation),
              showTranslit: _showTransliteration,
              onTranslitToggle: () => setState(() => _showTransliteration = !_showTransliteration),
            ),
            Expanded(child: _displayMode == 'mushaf'
                ? _MushafView(ayahs: ayahs, lang: lang, showTranslation: _showTranslation)
                : _CardView(ayahs: ayahs, lang: lang, showTranslation: _showTranslation, showTranslit: _showTransliteration, surahNo: widget.surahNo)),
          ]);
        },
      ),
      ),
    );
  }

  void _showDisplayOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Display Options', style: TextStyle(fontFamily: 'Cinzel', fontSize: 18, color: AppColors.textPrimary)),
          const SizedBox(height: 20),
          _OptionRow(label: 'Show Translation', value: _showTranslation, onChanged: (v) { setState(() => _showTranslation = v); Navigator.pop(context); }),
          _OptionRow(label: 'Show Transliteration', value: _showTransliteration, onChanged: (v) { setState(() => _showTransliteration = v); Navigator.pop(context); }),
          const SizedBox(height: 16),
          const Text('View Mode', style: TextStyle(fontSize: 13, color: AppColors.textMuted, fontFamily: 'Lato')),
          const SizedBox(height: 10),
          Row(children: [
            _ModeButton(label: 'Card View', icon: Icons.view_agenda, active: _displayMode == 'card', onTap: () { setState(() => _displayMode = 'card'); Navigator.pop(context); }),
            const SizedBox(width: 10),
            _ModeButton(label: 'Mushaf', icon: Icons.menu_book, active: _displayMode == 'mushaf', onTap: () { setState(() => _displayMode = 'mushaf'); Navigator.pop(context); }),
          ]),
        ]),
      ),
    );
  }
}

class _BismillahHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 20),
      child: Text('بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ',
        style: arabicStyle(size: 26, color: AppColors.gold), textAlign: TextAlign.center, textDirection: TextDirection.rtl),
    );
  }
}

class _ModeBar extends StatelessWidget {
  final String mode;
  final ValueChanged<String> onModeChange;
  final bool showTranslation;
  final VoidCallback onTranslationToggle;
  final bool showTranslit;
  final VoidCallback onTranslitToggle;
  const _ModeBar({required this.mode, required this.onModeChange, required this.showTranslation, required this.onTranslationToggle, required this.showTranslit, required this.onTranslitToggle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: AppColors.surface,
      child: Row(children: [
        _Tab(label: 'Cards', active: mode == 'card', onTap: () => onModeChange('card')),
        const SizedBox(width: 8),
        _Tab(label: 'Mushaf', active: mode == 'mushaf', onTap: () => onModeChange('mushaf')),
        const Spacer(),
        _Toggle(label: 'Trans', active: showTranslation, onTap: onTranslationToggle),
        const SizedBox(width: 8),
        _Toggle(label: 'Translit', active: showTranslit, onTap: onTranslitToggle),
      ]),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label; final bool active; final VoidCallback onTap;
  const _Tab({required this.label, required this.active, required this.onTap});
  @override Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: active ? AppColors.quranGreen.withValues(alpha: 0.15) : Colors.transparent,
        border: Border.all(color: active ? AppColors.quranGreen : AppColors.cardBorder),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: TextStyle(fontSize: 11, color: active ? AppColors.quranGreen : AppColors.textMuted, fontFamily: 'Lato', letterSpacing: 0.5)),
    ),
  );
}

class _Toggle extends StatelessWidget {
  final String label; final bool active; final VoidCallback onTap;
  const _Toggle({required this.label, required this.active, required this.onTap});
  @override Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(active ? Icons.check_box : Icons.check_box_outline_blank, size: 16, color: active ? AppColors.gold : AppColors.textMuted),
      const SizedBox(width: 4),
      Text(label, style: TextStyle(fontSize: 11, color: active ? AppColors.gold : AppColors.textMuted, fontFamily: 'Lato')),
    ]),
  );
}

class _OptionRow extends StatelessWidget {
  final String label; final bool value; final ValueChanged<bool> onChanged;
  const _OptionRow({required this.label, required this.value, required this.onChanged});
  @override Widget build(BuildContext context) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontFamily: 'Merriweather', fontSize: 14)),
    value: value,
    activeThumbColor: AppColors.gold,
    onChanged: onChanged,
  );
}

class _ModeButton extends StatelessWidget {
  final String label; final IconData icon; final bool active; final VoidCallback onTap;
  const _ModeButton({required this.label, required this.icon, required this.active, required this.onTap});
  @override Widget build(BuildContext context) => Expanded(child: GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: active ? AppColors.quranGreen.withValues(alpha: 0.15) : AppColors.card,
        border: Border.all(color: active ? AppColors.quranGreen : AppColors.cardBorder),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(children: [
        Icon(icon, color: active ? AppColors.quranGreen : AppColors.textMuted, size: 22),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(fontSize: 12, color: active ? AppColors.quranGreen : AppColors.textMuted, fontFamily: 'Lato')),
      ]),
    ),
  ));
}

/// Card-based ayah view
class _CardView extends StatelessWidget {
  final List<AyahModel> ayahs;
  final String lang;
  final bool showTranslation;
  final bool showTranslit;
  final int surahNo;
  const _CardView({required this.ayahs, required this.lang, required this.showTranslation, required this.showTranslit, required this.surahNo});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: ayahs.length,
      itemBuilder: (ctx, i) => QuranAyahCard(
        ayah: ayahs[i],
        surahName: 'Surah \$surahNo',
        language: showTranslation ? lang : 'none',
        showTransliteration: showTranslit,
      ),
    );
  }
}

/// Mushaf-style: 15 lines per page, Arabic only
class _MushafView extends StatefulWidget {
  final List<AyahModel> ayahs;
  final String lang;
  final bool showTranslation;
  const _MushafView({required this.ayahs, required this.lang, required this.showTranslation});

  @override
  State<_MushafView> createState() => _MushafViewState();
}

class _MushafViewState extends State<_MushafView> {
  late final PageController _ctrl;
  static const _linesPerPage = 15;

  @override
  void initState() {
    super.initState();
    _ctrl = PageController();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  /// Split ayahs into pages of _linesPerPage
  List<List<AyahModel>> get _pages {
    final pages = <List<AyahModel>>[];
    for (var i = 0; i < widget.ayahs.length; i += _linesPerPage) {
      pages.add(widget.ayahs.sublist(i, (i + _linesPerPage).clamp(0, widget.ayahs.length)));
    }
    return pages;
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pages;
    return Stack(children: [
      PageView.builder(
        controller: _ctrl,
        itemCount: pages.length,
        itemBuilder: (ctx, pageIdx) => _MushafPage(
          ayahs: pages[pageIdx],
          pageNumber: pageIdx + 1,
          showTranslation: widget.showTranslation,
          lang: widget.lang,
        ),
      ),
      // Page indicator
      Positioned(
        bottom: 16, left: 0, right: 0,
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.gold.withValues(alpha: 0.3))),
              child: Text(
                'Page \\${_ctrl.hasClients ? (_ctrl.page?.round() ?? 1) : 1} / \\${pages.length}',
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Lato'),
              ),
            ),
          ]),
        ),
      ),
    ]);
  }
}

class _MushafPage extends StatelessWidget {
  final List<AyahModel> ayahs;
  final int pageNumber;
  final bool showTranslation;
  final String lang;
  const _MushafPage({required this.ayahs, required this.pageNumber, required this.showTranslation, required this.lang});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 60),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF3E0),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.5), width: 2),
          boxShadow: [BoxShadow(color: AppColors.gold.withValues(alpha: 0.1), blurRadius: 20)],
        ),
        child: Column(children: [
          // Page number top
          Text('Page $pageNumber', style: const TextStyle(fontSize: 11, color: Color(0xFF8A7D6A), fontFamily: 'Lato', letterSpacing: 2)),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFD4AF37)),
          const SizedBox(height: 16),
          // Arabic text, right-to-left flowing
          ...ayahs.map((ayah) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              Flexible(child: RichText(
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                text: TextSpan(
                  style: const TextStyle(fontFamily: 'Scheherazade New', fontSize: 20, color: Color(0xFF1A0A00), height: 2.0),
                  children: [
                    TextSpan(text: ayah.arabic),
                    TextSpan(
                      text: ' ﴿${ayah.ayahNumber}﴾ ',
                      style: const TextStyle(fontSize: 18, color: Color(0xFF8A5000)),
                    ),
                  ],
                ),
              )),
            ]),
          )),
          if (showTranslation) ...[
            const SizedBox(height: 16),
            const Divider(color: Color(0xFFD4AF37)),
            const SizedBox(height: 12),
            ...ayahs.map((ayah) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                Text('${ayah.ayahNumber}. ', style: const TextStyle(fontSize: 11, color: Color(0xFF8A5000), fontFamily: 'Lato', fontWeight: FontWeight.w700)),
                Expanded(child: Text(
                  lang == 'ur' ? ayah.urduTranslation : ayah.englishTranslation,
                  style: lang == 'ur'
                      ? urduStyle(size: 14, color: const Color(0xFF2A1A00), height: 2.0)
                      : const TextStyle(fontSize: 13, color: Color(0xFF3A2A10), fontFamily: 'Merriweather', height: 1.7),
                  textDirection: lang == 'ur' ? TextDirection.rtl : TextDirection.ltr,
                )),
              ]),
            )),
          ],
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFD4AF37)),
          const SizedBox(height: 4),
          Text('Page $pageNumber', style: const TextStyle(fontSize: 11, color: Color(0xFF8A7D6A), fontFamily: 'Lato', letterSpacing: 2)),
        ]),
      ),
    );
  }
}
