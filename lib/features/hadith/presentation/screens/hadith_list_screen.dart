import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/hadith_provider.dart';
import '../../../../shared/widgets/hadith_card.dart';
import '../../data/models/hadith_model.dart';

class HadithListScreen extends ConsumerStatefulWidget {
  final String collection;
  final int chapter;
  const HadithListScreen({super.key, required this.collection, required this.chapter});

  @override
  ConsumerState<HadithListScreen> createState() => _HadithListScreenState();
}

class _HadithListScreenState extends ConsumerState<HadithListScreen> {
  final List<HadithModel> _hadiths = [];
  int _page = 1;
  final int _limit = 30;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPage();
  }

  Future<void> _loadPage() async {
    if (!_hasMore && _page > 1) return;
    setState(() {
      _error = null;
      if (_page == 1) {
        _isLoading = true;
        _hadiths.clear();
      } else {
        _isLoadingMore = true;
      }
    });

    try {
      final newHadiths = await ref.read(hadithApiProvider).getHadiths(widget.collection, widget.chapter, page: _page, limit: _limit);
      setState(() {
        _hadiths.addAll(newHadiths);
        _hasMore = newHadiths.length == _limit;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _hasMore = false;
      });
    } finally {
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  void _loadMore() {
    if (_isLoadingMore || !_hasMore) return;
    setState(() => _page += 1);
    _loadPage();
  }

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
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
        appBar: AppBar(title: Text('${widget.collection.toUpperCase()} · Ch. ${widget.chapter}')),
        body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.gold))
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Error: $_error', style: const TextStyle(color: AppColors.error)),
                      const SizedBox(height: 14),
                      ElevatedButton(
                        onPressed: _loadPage,
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.surface),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _hadiths.isEmpty
                  ? const Center(child: Text('No hadiths found.', style: TextStyle(color: AppColors.textMuted)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _hadiths.length + (_hasMore ? 1 : 0),
                      itemBuilder: (ctx, i) {
                        if (i < _hadiths.length) {
                          return HadithCard(hadith: _hadiths[i], language: lang);
                        }
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: ElevatedButton(
                              onPressed: _isLoadingMore ? null : _loadMore,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.gold,
                                foregroundColor: AppColors.surface,
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                              ),
                              child: _isLoadingMore
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.surface, strokeWidth: 2))
                                  : const Text('Load more'),
                            ),
                          ),
                        );
                      },
                    ),
      ),
    );
  }
}
