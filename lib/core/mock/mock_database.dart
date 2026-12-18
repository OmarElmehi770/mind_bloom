import 'fixtures_loader.dart';

typedef JsonMap = Map<String, dynamic>;

/// Single in-memory "backend" shared by every mock data source.
///
/// Per specification, this store is strictly in-memory and resets on app restart.
/// Tables are seeded from JSON fixtures in assets/mock/.
///
/// This class is **mock-only** and can be swapped out once real REST APIs (Dio) are wired.
class MockDatabase {
  MockDatabase({this.loader = const FixturesLoader()});

  final FixturesLoader loader;

  /// Tables seeded from `assets/mock/<name>.json`.
  static const seededTables = <String>[
    'users',
    'children',
    'milestones',
    'observations',
    'timeline_events',
    'articles',
    'tasks',
    'calendar_events',
    'specialists',
    'bookings',
    'consents',
    'products',
    'orders',
    'community_posts',
    'notifications',
  ];

  final Map<String, List<JsonMap>> _tables = {};

  Future<void> init() async {
    for (final table in seededTables) {
      if (!_tables.containsKey(table)) {
        _tables[table] = await loader.load(table);
      }
    }
  }

  /// Wipes user-created data and reloads the original fixtures.
  Future<void> reset() async {
    _tables.clear();
    await init();
  }

  /// Returns copies so callers cannot mutate the store accidentally.
  List<JsonMap> all(String table) =>
      (_tables[table] ?? const []).map(JsonMap.of).toList();

  List<JsonMap> where(String table, bool Function(JsonMap row) test) =>
      all(table).where(test).toList();

  JsonMap? findById(String table, String id) {
    for (final row in _tables[table] ?? const <JsonMap>[]) {
      if (row['id'] == id) return JsonMap.of(row);
    }
    return null;
  }

  Future<JsonMap> insert(String table, JsonMap row) async {
    (_tables[table] ??= []).add(JsonMap.of(row));
    return JsonMap.of(row);
  }

  /// Replaces the row with the same `id`. Returns `null` if not found.
  Future<JsonMap?> update(String table, JsonMap row) async {
    final rows = _tables[table] ?? [];
    final i = rows.indexWhere((r) => r['id'] == row['id']);
    if (i < 0) return null;
    rows[i] = JsonMap.of(row);
    return JsonMap.of(row);
  }

  Future<bool> delete(String table, String id) async {
    final rows = _tables[table] ?? [];
    final before = rows.length;
    rows.removeWhere((r) => r['id'] == id);
    return rows.length != before;
  }
}
