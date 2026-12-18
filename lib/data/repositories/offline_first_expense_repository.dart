import 'dart:async';

import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/local/expense_local_data_source.dart';
import '../datasources/remote/expense_remote_data_source.dart';
import '../models/expense_record.dart';

/// Offline-first repository.
///
/// * The local database is the single source of truth: the UI only ever
///   reads from it, so the app works with no connection.
/// * Writes go to the local database immediately and are marked as pending.
/// * [sync] pushes pending changes, then pulls the server's copy
///   (last write wins, by `updatedAt`).
class OfflineFirstExpenseRepository implements ExpenseRepository {
  OfflineFirstExpenseRepository({
    required ExpenseLocalDataSource local,
    required ExpenseRemoteDataSource remote,
    DateTime Function()? clock,
  })  : _local = local,
        _remote = remote,
        _clock = clock ?? DateTime.now;

  final ExpenseLocalDataSource _local;
  final ExpenseRemoteDataSource _remote;
  final DateTime Function() _clock;

  final _changes = StreamController<void>.broadcast();
  Future<SyncResult>? _syncInProgress;

  void _notifyChanged() {
    if (!_changes.isClosed) _changes.add(null);
  }

  Future<List<Expense>> _visibleExpenses() async {
    final rows = await _local.getAll();
    return rows
        .where((r) => r.syncState != SyncState.pendingDelete)
        .map((r) => r.toEntity())
        .toList();
  }

  @override
  Stream<List<Expense>> watchAll() {
    late final StreamController<List<Expense>> controller;
    StreamSubscription<void>? changesSub;
    var generation = 0;

    Future<void> emit() async {
      final myGen = ++generation;
      try {
        final items = await _visibleExpenses();
        if (!controller.isClosed && myGen == generation) {
          controller.add(items);
        }
      } catch (e, st) {
        if (!controller.isClosed && myGen == generation) {
          controller.addError(e, st);
        }
      }
    }

    controller = StreamController<List<Expense>>(
      onListen: () {
        // Subscribe to changes before the first read so no change is missed.
        changesSub = _changes.stream.listen((_) => unawaited(emit()));
        unawaited(emit());
      },
      onCancel: () => changesSub?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<void> save(Expense expense) async {
    await _local.upsert(ExpenseRecord.fromEntity(
      expense,
      updatedAtMillis: _clock().millisecondsSinceEpoch,
      syncState: SyncState.pendingUpsert,
    ));
    _notifyChanged();
  }

  @override
  Future<void> delete(String id) async {
    final existing = await _local.getById(id);
    if (existing == null) return;
    // Soft delete: keep a "tombstone" until the server confirms the delete.
    await _local.upsert(existing.copyWith(syncState: SyncState.pendingDelete));
    _notifyChanged();
  }

  @override
  Future<int> pendingChangesCount() async {
    final rows = await _local.getAll();
    return rows.where((r) => r.syncState != SyncState.synced).length;
  }

  @override
  Future<SyncResult> sync() {
    // If a sync is already running, share it instead of starting a second one.
    return _syncInProgress ??=
        _runSync().whenComplete(() => _syncInProgress = null);
  }

  Future<SyncResult> _runSync() async {
    var pushed = 0;
    var pulled = 0;
    try {
      // 1. Push local changes.
      for (final row in await _local.getAll()) {
        if (row.syncState == SyncState.pendingUpsert) {
          await _remote.upsert(row.toRemoteJson());
          // Only mark as synced if the user did not edit it meanwhile.
          final current = await _local.getById(row.id);
          if (current != null &&
              current.updatedAtMillis == row.updatedAtMillis &&
              current.syncState == SyncState.pendingUpsert) {
            await _local.upsert(current.copyWith(syncState: SyncState.synced));
          }
          pushed++;
        } else if (row.syncState == SyncState.pendingDelete) {
          await _remote.delete(row.id);
          final current = await _local.getById(row.id);
          if (current != null && current.syncState == SyncState.pendingDelete) {
            await _local.remove(row.id);
          }
          pushed++;
        }
      }

      // 2. Pull the server's copy.
      for (final json in await _remote.fetchAll()) {
        final incoming = ExpenseRecord.fromRemoteJson(json);
        final existing = await _local.getById(incoming.id);
        final localHasUnsentChange =
            existing != null && existing.syncState != SyncState.synced;
        if (localHasUnsentChange) continue;
        if (existing == null ||
            incoming.updatedAtMillis > existing.updatedAtMillis) {
          await _local.upsert(incoming);
          pulled++;
        }
      }
      return SyncResult(pushed: pushed, pulled: pulled);
    } on NetworkException catch (e) {
      // Map a data-layer error to a domain error.
      throw SyncFailure(e.message);
    } finally {
      _notifyChanged();
    }
  }

  Future<void> dispose() => _changes.close();
}
