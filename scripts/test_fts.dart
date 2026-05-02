import 'dart:io';
import 'package:sqlite3/sqlite3.dart';

void main() {
  final dbPath = 'database/lumina_amharic_v1.db';
  print('Opening DB at \$dbPath');
  
  if (!File(dbPath).existsSync()) {
    print('DB not found!');
    return;
  }

  final db = sqlite3.open(dbPath);
  
  print('Dropping verse_search');
  db.execute('DROP TABLE IF EXISTS verse_search');
  
  print('Creating verse_search with unicode61');
  db.execute("CREATE VIRTUAL TABLE IF NOT EXISTS verse_search USING fts5(text, content=verses, content_rowid=id, tokenize='unicode61')");
  
  print('Rebuilding verse_search');
  db.execute("INSERT INTO verse_search(verse_search) VALUES('rebuild')");
  
  final countRs = db.select('SELECT count(*) as c FROM verse_search');
  print("Rows in verse_search: \${countRs.first['c']}");
  
  final query = 'ማቴ*';
  print('Searching for: \$query');
  
  final searchSql = '''
    SELECT verses.id, verses.text FROM verse_search 
    JOIN verses ON verses.id = verse_search.rowid 
    WHERE verse_search MATCH ? 
    ORDER BY rank 
    LIMIT 5
  ''';
  
  try {
    final results = db.select(searchSql, [query]);
    print('Found \${results.length} results:');
    for (var row in results) {
      print("ID: \${row['id']}, Text: \${row['text']}");
    }
  } catch (e) {
    print('Search error: \$e');
  }
  
  db.dispose();
}
