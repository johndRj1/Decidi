import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/decision.dart';

abstract class DecisionRepository {
  Future<List<Decision>> all();
  Future<void> save(Decision decision);
  Future<void> delete(String id);
  Future<void> clear();
  Future<String?> getSetting(String key);
  Future<void> setSetting(String key, String value);
}

class SqliteDecisionRepository implements DecisionRepository {
  SqliteDecisionRepository({this.factory, this.path});
  final DatabaseFactory? factory;
  final String? path;
  Future<Database>? _db;

  Future<Database> get _database => _db ??= _open();

  Future<Database> _open() async {
    final f = factory ?? databaseFactory;
    return f.openDatabase(
      path ?? p.join(await f.getDatabasesPath(), 'decidi.db'),
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute(
              'CREATE TABLE decisions(id TEXT PRIMARY KEY, updated_at TEXT NOT NULL, json TEXT NOT NULL)');
          await db.execute('CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT NOT NULL)');
        },
      ),
    );
  }

  Future<void> close() async => (await _database).close();

  @override
  Future<List<Decision>> all() async {
    final rows = await (await _database).query('decisions', orderBy: 'updated_at DESC');
    final result = <Decision>[];
    for (final row in rows) {
      try {
        result.add(Decision.fromJson(jsonDecode(row['json'] as String) as Map<String, dynamic>));
      } catch (_) {
        // Um registro corrompido não impede a abertura dos demais.
      }
    }
    return result;
  }

  @override
  Future<void> save(Decision d) async {
    await (await _database).insert(
      'decisions',
      {'id': d.id, 'updated_at': d.updatedAt.toIso8601String(), 'json': jsonEncode(d.toJson())},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> delete(String id) async {
    await (await _database).delete('decisions', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> clear() async {
    final db = await _database;
    await db.delete('decisions');
    await db.delete('settings');
  }

  @override
  Future<String?> getSetting(String key) async {
    final rows = await (await _database).query('settings', where: 'key = ?', whereArgs: [key]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  @override
  Future<void> setSetting(String key, String value) async {
    await (await _database).insert('settings', {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }
}

class MemoryDecisionRepository implements DecisionRepository {
  final _items = <String, Decision>{};
  final _settings = <String, String>{};

  @override
  Future<List<Decision>> all() async =>
      _items.values.toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  @override
  Future<void> save(Decision d) async => _items[d.id] = d;
  @override
  Future<void> delete(String id) async => _items.remove(id);
  @override
  Future<void> clear() async {
    _items.clear();
    _settings.clear();
  }

  @override
  Future<String?> getSetting(String key) async => _settings[key];
  @override
  Future<void> setSetting(String key, String value) async => _settings[key] = value;
}
