import '../database/app_database.dart';

class BibleRepository {
  final AppDatabase _db;
  BibleRepository(this._db);

  Future<List<Verse>> getChapter(int bookId, int chapterId) {
    return _db.getChapter(bookId, chapterId);
  }

  Future<List<int>> getAvailableBooks() {
    return _db.getAvailableBooks();
  }

  Future<int> getChapterCount(int bookId) {
    return _db.getChapterCount(bookId);
  }
  
  Future<List<Verse>> searchVerses(String query) {
    return _db.searchVerses(query);
  }
  
  // ... Add methods for search, metadata, etc. ...
}
