const _alphabet = 'абвгғдеёжзиӣйкқлмнопрстуӯфхҳчҷшъэюя';
final _positions = {
  for (final (index, letter) in _alphabet.runes.indexed) letter: index,
};

int compareNames(String first, String second) {
  final a = first.toLowerCase().runes.iterator;
  final b = second.toLowerCase().runes.iterator;
  while (a.moveNext()) {
    if (!b.moveNext()) return 1;
    int rank(int letter) =>
        _positions[letter] ??
        switch (letter) {
          <= 0x39 => letter - 0x40,
          _ => letter + _alphabet.length,
        };
    final order = rank(a.current).compareTo(rank(b.current));
    if (order != 0) return order;
  }
  return b.moveNext() ? -1 : 0;
}

int compareStudentNames(
  (String, String, String, int) first,
  (String, String, String, int) second,
) {
  final surname = compareNames(first.$1, second.$1);
  if (surname != 0) return surname;
  final name = compareNames(first.$2, second.$2);
  if (name != 0) return name;
  final patronymic = compareNames(first.$3, second.$3);
  return patronymic != 0 ? patronymic : first.$4.compareTo(second.$4);
}

int compareStudentRows(
  Map<String, Object?> a,
  Map<String, Object?> b,
  String id,
) {
  (String, String, String, int) name(Map<String, Object?> row) => (
    row['last_name'] as String,
    row['first_name'] as String,
    row['middle_name'] as String,
    row[id] as int,
  );
  return compareStudentNames(name(a), name(b));
}
