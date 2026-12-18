import '../../models/expense_record.dart';

/// Local storage contract. Two implementations: SQLite for the real app,
/// in-memory for tests and for platforms where sqflite is unavailable.
abstract interface class ExpenseLocalDataSource {
  Future<List<ExpenseRecord>> getAll();

  Future<ExpenseRecord?> getById(String id);

  Future<void> upsert(ExpenseRecord record);

  Future<void> remove(String id);
}

class InMemoryExpenseLocalDataSource implements ExpenseLocalDataSource {
  final Map<String, ExpenseRecord> _rows = {};

  @override
  Future<List<ExpenseRecord>> getAll() async => _rows.values.toList();

  @override
  Future<ExpenseRecord?> getById(String id) async => _rows[id];

  @override
  Future<void> upsert(ExpenseRecord record) async => _rows[record.id] = record;

  @override
  Future<void> remove(String id) async => _rows.remove(id);
}
