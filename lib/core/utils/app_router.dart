import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/quran/presentation/screens/surah_list_screen.dart';
import '../../features/quran/presentation/screens/quran_reader_screen.dart';
import '../../features/quran/presentation/screens/complete_quran_reader_screen.dart';
import '../../features/hadith/presentation/screens/hadith_collection_screen.dart';
import '../../features/hadith/presentation/screens/hadith_list_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/downloads/presentation/downloads_screen.dart';
import '../../features/bookmarks/bookmarks_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../theme/app_theme.dart';

class AppShell extends StatefulWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _idx = 0;

  static const _routes = ['/', '/quran', '/search', '/hadith', '/settings'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.cardBorder)),
        ),
        child: BottomNavigationBar(
          currentIndex: _idx,
          onTap: (i) {
            setState(() => _idx = i);
            GoRouter.of(context).go(_routes[i]);
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.menu_book_outlined), activeIcon: Icon(Icons.menu_book), label: 'Quran'),
            BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
            BottomNavigationBarItem(icon: Icon(Icons.library_books_outlined), activeIcon: Icon(Icons.library_books), label: 'Hadith'),
            BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), activeIcon: Icon(Icons.settings), label: 'Settings'),
          ],
        ),
      ),
    );
  }
}

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (ctx, state, child) => AppShell(child: child),
      routes: [
        GoRoute(path: '/', builder: (ctx, _) => const HomeScreen()),
        GoRoute(path: '/quran', builder: (ctx, _) => const CompleteQuranReaderScreen()),
        GoRoute(path: '/quran/surahs', builder: (ctx, _) => const SurahListScreen()),
        GoRoute(path: '/quran/surah/:no', builder: (ctx, state) => QuranReaderScreen(surahNo: int.parse(state.pathParameters['no'] ?? '1'))),
        GoRoute(path: '/quran/page/:no', builder: (ctx, state) => QuranReaderScreen(surahNo: int.parse(state.pathParameters['no'] ?? '1'))),
        GoRoute(path: '/quran/juz/:no', builder: (ctx, state) => QuranReaderScreen(surahNo: int.parse(state.pathParameters['no'] ?? '1'))),
        GoRoute(path: '/search', builder: (ctx, _) => const SearchScreen()),
        GoRoute(path: '/hadith', builder: (ctx, _) => const HadithCollectionScreen(collection: 'bukhari')),
        GoRoute(path: '/hadith/:collection', builder: (ctx, state) => HadithCollectionScreen(collection: state.pathParameters['collection'] ?? 'bukhari')),
        GoRoute(path: '/hadith/:collection/:chapter', builder: (ctx, state) => HadithListScreen(collection: state.pathParameters['collection'] ?? 'bukhari', chapter: int.parse(state.pathParameters['chapter'] ?? '1'))),
        GoRoute(path: '/downloads', builder: (ctx, _) => const DownloadsScreen()),
        GoRoute(path: '/bookmarks', builder: (ctx, _) => const BookmarksScreen()),
        GoRoute(path: '/settings', builder: (ctx, _) => const SettingsScreen()),
      ],
    ),
  ],
);
