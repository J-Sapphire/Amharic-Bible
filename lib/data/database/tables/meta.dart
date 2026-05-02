import 'package:drift/drift.dart';

@DataClassName('MetaEntry')
class Meta extends Table {
  TextColumn get field => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {field};
}
