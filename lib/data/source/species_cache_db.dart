import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';
import '../model/species.dart';

class SpeciesCacheDb {
  Database? _db;

  Future<Database> _open() async {
    final existing = _db;
    if (existing != null) return existing;

    final dir = await getDatabasesPath();
    final db = await openDatabase(
      p.join(dir, AppConstants.speciesCacheDb),
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE ${AppConstants.speciesCacheTable} ('
              'id INTEGER PRIMARY KEY AUTOINCREMENT, '
              'query TEXT NOT NULL, '
              'speciesKey INTEGER, '
              'scientificName TEXT NOT NULL, '
              'canonicalName TEXT NOT NULL, '
              'family TEXT, '
              'rank TEXT, '
              'cachedAt INTEGER NOT NULL)',
        );
        await db.execute(
          'CREATE INDEX idx_species_cache_query '
              'ON ${AppConstants.speciesCacheTable}(query)',
        );
      },
    );
    _db = db;
    return db;
  }

  Future<List<Species>> read(String query, {Duration? maxAge}) async {
    final db = await _open();
    final cutoff = maxAge == null
        ? null
        : DateTime.now().subtract(maxAge).millisecondsSinceEpoch;
    final rows = await db.query(
      AppConstants.speciesCacheTable,
      where: cutoff == null ? 'query = ?' : 'query = ? AND cachedAt >= ?',
      whereArgs: cutoff == null ? [query] : [query, cutoff],
      orderBy: 'id ASC',
    );
    return rows.map(Species.fromCache).toList();
  }

  Future<void> replace(String query, List<Species> species) async {
    final db = await _open();
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.transaction((txn) async {
      await txn.delete(
        AppConstants.speciesCacheTable,
        where: 'query = ?',
        whereArgs: [query],
      );
      final batch = txn.batch();
      for (final s in species) {
        batch.insert(AppConstants.speciesCacheTable, s.toCache(query, now));
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> deleteExpired({int days = AppConstants.speciesCacheDays}) async {
    final db = await _open();
    final cutoff =
        DateTime.now().subtract(Duration(days: days)).millisecondsSinceEpoch;
    await db.delete(
      AppConstants.speciesCacheTable,
      where: 'cachedAt < ?',
      whereArgs: [cutoff],
    );
  }

  Future<void> clear() async {
    final db = await _open();
    await db.delete(AppConstants.speciesCacheTable);
  }
}