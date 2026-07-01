import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../shared/widgets/gold_divider.dart';
import '../../data/search_service.dart';

const _suggestions = [
  'patience during hardship', 'importance of knowledge',
  'caring for parents', 'forgiveness and mercy',
  'rights of neighbors', 'charity and giving',
  'honesty and truthfulness', 'prayer and remembrance',
  'صبر', 'رحمت', 'تقوی', 'علم',
];

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> with SingleTickerProviderStateMixin {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  final _service = SearchService();
  bool _loading = false;
  Map<String, dynamic>? _results;
  String? _error;
  String _activeTab = 'all';
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose(); _focus.dispose(); _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) return;
    setState(() { _loading = true; _error = null; _results = null; });
    try {
      final lang = Localizations.localeOf(context).languageCode;
      final res = await _service.semanticSearch(query, lang);
      setState(() { _results = res; _loading = false; });
    } catch (e) {
      setState(() { _error = 'Search failed. Please try again.'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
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
        body: FadeTransition(
          opacity: _fadeAnim,
          child: CustomScrollView(slivers: [
          SliverAppBar(
            pinned: true, floating: true,
            title: Text(l.get('search'), style: const TextStyle(fontFamily: 'Cinzel', letterSpacing: 2)),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(72),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: TextField(
                  controller: _ctrl,
                  focusNode: _focus,
                  onSubmitted: _search,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: l.get('search_placeholder'),
                    prefixIcon: const Icon(Icons.search, color: AppColors.gold),
                    suffixIcon: _loading
                        ? const Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.gold)))
                        : IconButton(icon: const Icon(Icons.send, color: AppColors.gold, size: 20), onPressed: () => _search(_ctrl.text)),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(delegate: SliverChildListDelegate([
              if (_results == null && !_loading && _error == null) ...[
                const SectionLabel(label: 'Suggested Topics'),
                const SizedBox(height: 14),
                Wrap(spacing: 8, runSpacing: 8, children: _suggestions.map((s) => NurChip(
                  label: s,
                  onTap: () { _ctrl.text = s; _search(s); },
                )).toList()),
              ],
              if (_error != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.1), border: Border.all(color: AppColors.error.withValues(alpha: 0.3)), borderRadius: BorderRadius.circular(8)),
                  child: Text(_error!, style: const TextStyle(color: AppColors.error)),
                ),
              if (_results != null) _buildResults(l),
            ])),
          ),
        ]),
        ),
      ),
    );
  }

  Widget _buildResults(AppLocalizations l) {
    final quran = (_results!['quran'] as List?) ?? [];
    final hadith = (_results!['hadith'] as List?) ?? [];
    final related = (_results!['related_topics'] as List?) ?? [];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Topic summary
      Container(
        width: double.infinity, padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.only(bottom: 24),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [AppColors.surfaceElevated, AppColors.card], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text((_results!['topic'] ?? '').toString().toUpperCase(), style: const TextStyle(fontSize: 11, letterSpacing: 3, color: AppColors.gold, fontFamily: 'Lato', fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Text(_results!['summary'] ?? '', style: const TextStyle(fontSize: 15, color: AppColors.textSecondary, fontFamily: 'Merriweather', height: 1.8)),
        ]),
      ),
      // Tabs
      _ResultTabs(
        active: _activeTab,
        quranCount: quran.length,
        hadithCount: hadith.length,
        onChanged: (t) => setState(() => _activeTab = t),
      ),
      const SizedBox(height: 20),
      // Quran results first
      if (_activeTab != 'hadith' && quran.isNotEmpty) ...[
        const SectionLabel(label: 'The Holy Quran', color: AppColors.quranGreen),
        const SizedBox(height: 14),
        ...quran.map((q) => _QuranResultCard(data: q as Map<String, dynamic>)),
        const SizedBox(height: 20),
      ],
      // Hadith results second
      if (_activeTab != 'quran' && hadith.isNotEmpty) ...[
        const SectionLabel(label: 'Hadith', color: AppColors.hadithBlue),
        const SizedBox(height: 14),
        ...hadith.map((h) => _HadithResultCard(data: h as Map<String, dynamic>)),
        const SizedBox(height: 20),
      ],
      // Related
      if (related.isNotEmpty) ...[
        const SectionLabel(label: 'Explore Related'),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: related.map((t) => NurChip(
          label: t.toString(),
          onTap: () { _ctrl.text = t.toString(); _search(t.toString()); },
        )).toList()),
        const SizedBox(height: 20),
      ],
    ]);
  }
}

class _ResultTabs extends StatelessWidget {
  final String active;
  final int quranCount, hadithCount;
  final ValueChanged<String> onChanged;
  const _ResultTabs({required this.active, required this.quranCount, required this.hadithCount, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        _T(label: 'All (${quranCount + hadithCount})', id: 'all', active: active, onTap: onChanged),
        const SizedBox(width: 8),
        _T(label: 'Quran ($quranCount)', id: 'quran', active: active, onTap: onChanged, color: AppColors.quranGreen),
        const SizedBox(width: 8),
        _T(label: 'Hadith ($hadithCount)', id: 'hadith', active: active, onTap: onChanged, color: AppColors.hadithBlue),
      ]),
    );
  }
}

class _T extends StatelessWidget {
  final String label, id, active;
  final ValueChanged<String> onTap;
  final Color color;
  const _T({required this.label, required this.id, required this.active, required this.onTap, this.color = AppColors.gold});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => onTap(id),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: active == id ? color.withValues(alpha: 0.12) : Colors.transparent,
        border: Border.all(color: active == id ? color : AppColors.cardBorder),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: TextStyle(fontSize: 12, color: active == id ? color : AppColors.textMuted, fontFamily: 'Lato', fontWeight: FontWeight.w600)),
    ),
  );
}

class _QuranResultCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _QuranResultCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final surahName = (data['surahName'] ?? '').toString();
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: const BorderSide(color: AppColors.quranGreen, width: 3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(data['surah'] ?? 'Surah ${data['surahNumber'] ?? ""}', style: const TextStyle(fontSize: 14, color: AppColors.quranGreen, fontFamily: 'Cinzel', fontWeight: FontWeight.w600)),
            if (surahName.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(surahName, style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Lato')),
            ],
          ])),
          const SizedBox(width: 8),
          const _Label(text: 'QURAN', color: AppColors.quranGreen),
        ]),
        const SizedBox(height: 12),
        if ((data['arabic'] ?? '').isNotEmpty)
          Text(data['arabic'], style: arabicStyle(size: 22), textAlign: TextAlign.right, textDirection: TextDirection.rtl),
        const SizedBox(height: 10),
        Text('"${data['translation'] ?? ""}"', style: const TextStyle(fontSize: 15, color: AppColors.textSecondary, fontFamily: 'Merriweather', height: 1.8, fontStyle: FontStyle.italic)),
        if ((data['ayahNumber'] ?? '').toString().isNotEmpty) ...[
          const SizedBox(height: 6),
          Text('Ayah ${data['ayahNumber']}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Lato')),
        ],
        if ((data['relevance'] ?? '').toString().isNotEmpty) ...[
          const SizedBox(height: 10),
          Text('↳ ${data['relevance']}', style: const TextStyle(fontSize: 13, color: AppColors.textMuted, fontFamily: 'Lato', height: 1.5)),
        ],
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: IconButton(
            tooltip: 'Copy ayah',
            icon: const Icon(Icons.copy, size: 18, color: AppColors.gold),
            onPressed: () => _copyToClipboard(context, _buildQuranCopyText(data), 'ayah'),
          ),
        ),
      ]),
    );
  }
}

class _HadithResultCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _HadithResultCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: const BorderSide(color: AppColors.hadithBlue, width: 3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(data['collection'] ?? '', style: const TextStyle(fontSize: 14, color: AppColors.hadithBlue, fontFamily: 'Merriweather', fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(data['reference'] ?? '', style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Lato')),
          ])),
          const SizedBox(width: 8),
          if ((data['grade'] ?? '').isNotEmpty)
            _Label(text: data['grade'], color: data['grade'] == 'Sahih' ? AppColors.quranGreen : AppColors.gold),
        ]),
        if ((data['narrator'] ?? '').toString().isNotEmpty) ...[
          const SizedBox(height: 6),
          Text('Narrated by ${data['narrator']}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Lato', fontStyle: FontStyle.italic)),
        ],
        if ((data['arabic'] ?? '').isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(data['arabic'], style: arabicStyle(size: 17), textAlign: TextAlign.right, textDirection: TextDirection.rtl),
        ],
        const SizedBox(height: 10),
        Text(data['text'] ?? '', style: const TextStyle(fontSize: 15, color: AppColors.textSecondary, fontFamily: 'Merriweather', height: 1.8)),
        if ((data['relevance'] ?? '').toString().isNotEmpty) ...[
          const SizedBox(height: 10),
          Text('↳ ${data['relevance']}', style: const TextStyle(fontSize: 13, color: AppColors.textMuted, fontFamily: 'Lato', height: 1.5)),
        ],
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: IconButton(
            tooltip: 'Copy hadith',
            icon: const Icon(Icons.copy, size: 18, color: AppColors.hadithBlue),
            onPressed: () => _copyToClipboard(context, _buildHadithCopyText(data), 'hadith'),
          ),
        ),
      ]),
    );
  }
}

class _Label extends StatelessWidget {
  final String text; final Color color;
  const _Label({required this.text, required this.color});
  @override Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(border: Border.all(color: color.withValues(alpha: 0.5)), borderRadius: BorderRadius.circular(20)),
    child: Text(text, style: TextStyle(fontSize: 11, color: color, fontFamily: 'Lato', letterSpacing: 1, fontWeight: FontWeight.w700)),
  );
}

void _copyToClipboard(BuildContext context, String text, String label) {
  Clipboard.setData(ClipboardData(text: text));
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Copied $label')));
}

String _buildQuranCopyText(Map<String, dynamic> data) {
  final surahNumber = data['surahNumber'] ?? '';
  final surahName = (data['surahName'] ?? '').toString();
  final ayahNumber = data['ayahNumber'] ?? '';
  final arabic = (data['arabic'] ?? '').toString();
  final translation = (data['translation'] ?? '').toString();
  final surahLine = surahName.isNotEmpty ? 'Surah $surahNumber ($surahName)' : 'Surah $surahNumber';
  return '$surahLine\nAyah $ayahNumber\n\nArabic:\n$arabic\n\nTranslation:\n$translation';
}

String _buildHadithCopyText(Map<String, dynamic> data) {
  final collection = (data['collection'] ?? '').toString();
  final reference = (data['reference'] ?? '').toString();
  final narrator = (data['narrator'] ?? '').toString();
  final arabic = (data['arabic'] ?? '').toString();
  final text = (data['text'] ?? '').toString();
  final grade = (data['grade'] ?? '').toString();

  final lines = <String>[
    if (collection.isNotEmpty) 'Collection: $collection',
    if (reference.isNotEmpty) 'Reference: $reference',
    if (narrator.isNotEmpty) 'Narrated by: $narrator',
    if (grade.isNotEmpty) 'Grade: $grade',
    if (arabic.isNotEmpty) '\nArabic:\n$arabic',
    if (text.isNotEmpty) '\nEnglish:\n$text',
  ];
  return lines.join('\n');
}

