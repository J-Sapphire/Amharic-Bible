import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/home/home_screen.dart';
import '../features/reader/reader_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/search/search_screen.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/reader/:bookId/:chapterId',
        builder: (context, state) {
          final bookId = int.parse(state.pathParameters['bookId']!);
          final chapterId = int.parse(state.pathParameters['chapterId']!);
          return ReaderScreen(bookId: bookId, chapterId: chapterId);
        },
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchScreen(),
      ),
    ],
  );
});
