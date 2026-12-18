import '../entities/expense.dart';

/// Contract the domain layer depends on. The data layer provides the
/// implementation (dependency inversion), so use cases never know whether
/// data comes from SQLite, memory or the network.
abstract interface class ExpenseRepository {
  /// Emits the current list of expenses and a new list after every change.
  Stream<List<Expense>> watchAll();

  /// Saves locally first; the change is uploaded on the next [sync].
  Future<void> save(Expense expense);

  Future<void> delete(String id);

  /// Number of local changes that have not reached the server yet.
  Future<int> pendingChangesCount();

  /// Pushes pending local changes, then pulls remote changes.
  /// Throws [SyncFailure] when the server cannot be reached.
  Future<SyncResult> sync();
}

class SyncResult {
  const SyncResult({required this.pushed, required this.pulled});

  final int pushed;
  final int pulled;
}

class SyncFailure implements Exception {
  const SyncFailure(this.message);

  final String message;

  @override
  String toString() => 'SyncFailure: $message';
}
