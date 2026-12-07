/// A stable sort, matching Swift's `sorted(by:)`.
///
/// Swift's sort is stable: elements that compare equal keep their
/// original relative order. Dart's `List.sort` makes no such promise,
/// so every sort the Swift engine performs (price points by date,
/// corporate actions by date, commission rules by year, events by
/// date) goes through this helper to keep the port faithful where
/// equal keys occur.
library;

List<T> stableSorted<T>(Iterable<T> items, int Function(T a, T b) compare) {
  final decorated = <(int, T)>[
    for (var i = 0; i < items.length; i++) (i, items.elementAt(i)),
  ];
  decorated.sort((a, b) {
    final byValue = compare(a.$2, b.$2);
    return byValue != 0 ? byValue : a.$1.compareTo(b.$1);
  });
  return [for (final entry in decorated) entry.$2];
}

/// Deep equality for lists, mirroring Swift's `Equatable` synthesis.
bool listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Deep equality for string-keyed maps, mirroring Swift dictionary
/// equality (order-insensitive).
bool mapEquals<K, V>(Map<K, V> a, Map<K, V> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (final key in a.keys) {
    if (!b.containsKey(key) || b[key] != a[key]) return false;
  }
  return true;
}

/// Order-insensitive hash for a string-keyed map, consistent with
/// [mapEquals].
int mapHash<K, V>(Map<K, V> map) {
  var hash = 0;
  for (final entry in map.entries) {
    hash ^= Object.hash(entry.key, entry.value);
  }
  return hash;
}
