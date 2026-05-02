Map<int, int> generateBookIdMap() {
  final map = <int, int>{};
  
  // Old Testament (Standard 1-39 mapped from 10, 20... 390)
  for (int i = 1; i <= 39; i++) {
    map[i * 10] = i;
  }
  
  // New Testament (Standard 40-66 mapped from 470, 480... 730)
  // Accounts for the 7 skipped Apocrypha books (400-460)
  for (int i = 40; i <= 66; i++) {
    map[(i + 7) * 10] = i;
  }
  
  return map;
}

final Map<int, int> bookIdConversionMap = generateBookIdMap();
