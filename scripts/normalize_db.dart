import 'dart:io';
import 'package:sqlite3/sqlite3.dart';
import 'conversion_map.dart'; // Import our map

void main() {
  print('--- Starting Database Normalization ---');

  // 1. Define file paths (Using database/ directory instead of assets/database/)
  final sourceDbPath = 'database/NASV\'01.db';
  final outputDbPath = 'database/lumina_amharic_v1.db';
  
  final sourceDbFile = File(sourceDbPath);
  if (!sourceDbFile.existsSync()) {
    print('Error: Source database not found at $sourceDbPath');
    return;
  }

  // Delete old output file if it exists to ensure a clean run
  final outputFile = File(outputDbPath);
  if (outputFile.existsSync()) {
    outputFile.deleteSync();
    print('Deleted existing output file.');
  }

  // 2. Open databases
  final sourceDb = sqlite3.open(sourceDbPath);
  final outputDb = sqlite3.open(outputDbPath);
  print('Databases opened.');

  // 3. Re-create tables in the new database with standard schema
  print('Creating new tables...');
  outputDb.execute('''
    CREATE TABLE verses (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      book_id INTEGER NOT NULL,
      chapter INTEGER NOT NULL,
      verse INTEGER NOT NULL,
      text TEXT NOT NULL
    );
  ''');
  outputDb.execute('''
    CREATE TABLE info (
      name TEXT PRIMARY KEY NOT NULL,
      value TEXT NOT NULL
    );
  ''');
  print('Tables created.');

  // 4. Extract, Transform, Load (ETL) for Verses
  print('Migrating verses data...');
  try {
    final resultSet = sourceDb.select('SELECT book_number, chapter, verse, text FROM verses ORDER BY book_number, chapter, verse');
    
    final stmt = outputDb.prepare('INSERT INTO verses (book_id, chapter, verse, text) VALUES (?, ?, ?, ?)');

    int count = 0;
    for (final row in resultSet) {
      final int oldBookId = row['book_number'];
      final int? newBookId = bookIdConversionMap[oldBookId];

      if (newBookId != null) {
        stmt.execute([
          newBookId,
          row['chapter'],
          row['verse'],
          row['text'],
        ]);
        count++;
      } else {
        print('Warning: Found unmapped book ID: $oldBookId');
      }
    }
    stmt.dispose();
    print('$count verses migrated.');
  } catch (e) {
    print('Error migrating verses: $e');
  }
  
  // 5. ETL for Info/Meta table
  print('Migrating info data...');
  try {
    final infoResultSet = sourceDb.select('SELECT name, value FROM info');
    final infoStmt = outputDb.prepare('INSERT INTO info (name, value) VALUES (?, ?)');
    for (final row in infoResultSet) {
      infoStmt.execute([row['name'], row['value']]);
    }
    infoStmt.dispose();
    print('Info data migrated.');
  } catch (e) {
    print('Warning: info table might not exist or failed to migrate: $e');
  }

  // 6. Close databases
  sourceDb.dispose();
  outputDb.dispose();
  print('--- Database Normalization Complete ---');
  print('New database created at: $outputDbPath');
}
