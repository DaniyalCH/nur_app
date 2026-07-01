import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/localization/app_localizations.dart';
import '../../shared/services/bookmark_service.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  final _service = BookmarkService();
  List<BookmarkItem> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await _service.getAll();
    setState(() => _items = items);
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
        appBar: AppBar(title: Text(l.get('bookmarks'))),
        body: _items.isEmpty
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.bookmark_border, size: 64, color: AppColors.textDisabled),
              const SizedBox(height: 16),
              Text('No bookmarks yet', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppColors.textMuted)),
              const SizedBox(height: 8),
              const Text('Bookmark ayahs and hadiths while reading', style: TextStyle(fontSize: 13, color: AppColors.textMuted, fontFamily: 'Lato')),
            ]))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              itemBuilder: (ctx, i) => _BookmarkTile(
                item: _items[i],
                onRemove: () async {
                  await _service.remove(_items[i].id);
                  _load();
                },
              ),
            ),
      ),
    );
  }
}

class _BookmarkTile extends StatelessWidget {
  final BookmarkItem item;
  final VoidCallback onRemove;
  const _BookmarkTile({required this.item, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final isQuran = item.type == 'quran';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: isQuran ? AppColors.quranGreen : AppColors.hadithBlue, width: 3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Text(item.title, style: TextStyle(fontSize: 14, color: isQuran ? AppColors.quranGreen : AppColors.hadithBlue, fontFamily: 'Merriweather', fontWeight: FontWeight.w600)),
          const Spacer(),
          IconButton(icon: const Icon(Icons.bookmark_remove, size: 18, color: AppColors.textMuted), onPressed: onRemove, padding: EdgeInsets.zero, constraints: const BoxConstraints()),
        ]),
        if (item.arabicText.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(item.arabicText, style: arabicStyle(size: 18), textAlign: TextAlign.right, textDirection: TextDirection.rtl),
        ],
        const SizedBox(height: 8),
        Text(item.text, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, fontFamily: 'Merriweather', height: 1.7), maxLines: 3, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 4),
        Text(item.subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontFamily: 'Lato')),
      ]),
    );
  }
}




