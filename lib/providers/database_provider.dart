import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/database/app_database.dart';
import '../data/repositories/bible_repository.dart';

// 1. Provider for the single AppDatabase instance
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

// 2. Provider for the BibleRepository
final bibleRepositoryProvider = Provider<BibleRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return BibleRepository(db);
});

// 3. Async provider to fetch chapter data
// Used by the UI to show loading/error/data states
final chapterProvider = FutureProvider.family<List<Verse>, ({int bookId, int chapterId})>((ref, chapterRef) {
  final repository = ref.watch(bibleRepositoryProvider);
  return repository.getChapter(chapterRef.bookId, chapterRef.chapterId);
});

// 4. Async provider to fetch the list of available books
final availableBooksProvider = FutureProvider<List<int>>((ref) {
  final repository = ref.watch(bibleRepositoryProvider);
  return repository.getAvailableBooks();
});

// 5. Async provider to fetch the number of chapters for a specific book
final chapterCountProvider = FutureProvider.family<int, int>((ref, bookId) {
  final repository = ref.watch(bibleRepositoryProvider);
  return repository.getChapterCount(bookId);
});

// 6. Async provider to search verses
final searchProvider = FutureProvider.family<List<Verse>, String>((ref, query) {
  if (query.trim().isEmpty) return Future.value([]);
  final repository = ref.watch(bibleRepositoryProvider);
  return repository.searchVerses(query);
});
