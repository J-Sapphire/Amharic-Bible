import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Provider for SharedPreferences instance
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) {
  return SharedPreferences.getInstance();
});

// Class to hold last read data
class LastRead {
  final int? bookId;
  final int? chapterId;
  LastRead({this.bookId, this.chapterId});
}

// Notifier to manage the state
class LastReadNotifier extends StateNotifier<AsyncValue<LastRead>> {
  final Ref ref;
  LastReadNotifier(this.ref) : super(const AsyncValue.loading()) {
    _loadLastRead();
  }

  Future<void> _loadLastRead() async {
    try {
      final prefs = await ref.read(sharedPreferencesProvider.future);
      final bookId = prefs.getInt('last_read_book');
      final chapterId = prefs.getInt('last_read_chapter');
      state = AsyncValue.data(LastRead(bookId: bookId, chapterId: chapterId));
    } catch (e, s) {
      state = AsyncValue.error(e, s);
    }
  }

  Future<void> saveLastRead(int bookId, int chapterId) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setInt('last_read_book', bookId);
    await prefs.setInt('last_read_chapter', chapterId);
    state = AsyncValue.data(LastRead(bookId: bookId, chapterId: chapterId));
  }
}

final lastReadProvider = StateNotifierProvider<LastReadNotifier, AsyncValue<LastRead>>((ref) {
  return LastReadNotifier(ref);
});
