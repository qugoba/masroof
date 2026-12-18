import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../models/expense_record.dart';
import 'expense_local_data_source.dart';

/// SQLite implementation used on Android, iOS and macOS.
class SqfliteExpenseLocalDataSource implements ExpenseLocalDataSource {
  SqfliteExpenseLocalDataSource._(this._db);

  static const _table = 'expenses';

  final Database _db;

  static Future<SqfliteExpenseLocalDataSource> open() async {
    final path = p.join(await getDatabasesPath(), 'masroof.db');
    final db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE $_table (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          amount_cents INTEGER NOT NULL,
          category TEXT NOT NULL,
          date INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          sync_state TEXT NOT NULL
        )
      '''),
    );
    return SqfliteExpenseLocalDataSource._(db);
  }

  @override
  Future<List<ExpenseRecord>> getAll() async {
    final rows = await _db.query(_table);
    return rows.map(ExpenseRecord.fromMap).toList();
  }

  @override
  Future<ExpenseRecord?> getById(String id) async {
    final rows =
        await _db.query(_table, where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : ExpenseRecord.fromMap(rows.first);
  }

  @override
  Future<void> upsert(ExpenseRecord record) async {
    await _db.insert(
      _table,
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> remove(String id) async {
    await _db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}
