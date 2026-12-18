import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:masroof/data/datasources/local/expense_local_data_source.dart';
import 'package:masroof/data/datasources/remote/expense_remote_data_source.dart';
import 'package:masroof/data/models/expense_record.dart';
import 'package:masroof/data/repositories/offline_first_expense_repository.dart';
import 'package:masroof/domain/entities/expense.dart';
import 'package:masroof/domain/repositories/expense_repository.dart';

import '../helpers.dart';

void main() {
  late bool online;
  late InMemoryExpenseLocalDataSource local;
  late FakeExpenseRemoteDataSource remote;
  late OfflineFirstExpenseRepository repository;

  setUp(() {
    online = false;
    local = InMemoryExpenseLocalDataSource();
    remote = FakeExpenseRemoteDataSource(
      latency: Duration.zero,
      isOnline: () => online,
    );
    repository = OfflineFirstExpenseRepository(
      local: local,
      remote: remote,
      clock: fixedClock,
    );
  });

  tearDown(() => repository.dispose());

  Map<String, Object?> remoteJson(String id,
          {required String title, required DateTime updatedAt}) =>
      {
        'id': id,
        'title': title,
        'amount_cents': 700,
        'category': 'transport',
        'date': fixedNow.millisecondsSinceEpoch,
        'updated_at': updatedAt.millisecondsSinceEpoch,
      };

  test('1. a save while offline is visible at once and pending', () async {
    final emissions = <List<Expense>>[];
    final sub = repository.watchAll().listen(emissions.add);
    await settle();

    await repository.save(makeExpense('a'));
    await settle();

    expect(emissions.last.map((e) => e.id), ['a']);
    expect(await repository.pendingChangesCount(), 1);
    await sub.cancel();
  });

  test('2. sync while offline throws SyncFailure and keeps the change',
      () async {
    await repository.save(makeExpense('a'));

    await expectLater(repository.sync(), throwsA(isA<SyncFailure>()));
    expect(await repository.pendingChangesCount(), 1);
    expect(remote.storedCount, 0);
  });

  test('3. sync while online pushes the pending change', () async {
    await repository.save(makeExpense('a'));
    online = true;

    final result = await repository.sync();

    expect(result.pushed, 1);
    expect(remote.storedCount, 1);
    expect(await repository.pendingChangesCount(), 0);
  });

  test('4. delete hides the item at once and is removed after sync', () async {
    online = true;
    await repository.save(makeExpense('a'));
    await repository.sync();

    await repository.delete('a');
    final visible = await repository.watchAll().first;
    expect(visible, isEmpty);
    expect(await repository.pendingChangesCount(), 1);

    await repository.sync();
    expect(remote.storedCount, 0);
    expect(await local.getById('a'), isNull);
    expect(await repository.pendingChangesCount(), 0);
  });

  test('5. a record made on another device is pulled', () async {
    online = true;
    remote.seed(remoteJson('r', title: 'From phone', updatedAt: fixedNow));

    final result = await repository.sync();

    expect(result.pulled, 1);
    final row = await local.getById('r');
    expect(row?.title, 'From phone');
    expect(row?.syncState, SyncState.synced);
  });

  test('6. a local unsent edit is not overwritten by an older remote copy',
      () async {
    remote.seed(remoteJson('a',
        title: 'Old title',
        updatedAt: fixedNow.subtract(const Duration(hours: 1))));
    await repository.save(makeExpense('a', title: 'New title'));
    online = true;

    await repository.sync();

    expect((await local.getById('a'))?.title, 'New title');
    final onServer = await remote.fetchAll();
    expect(onServer.single['title'], 'New title');
  });

  test('7. a newer remote copy replaces an already-synced local copy',
      () async {
    online = true;
    await repository.save(makeExpense('a', title: 'Mine'));
    await repository.sync();

    remote.seed(remoteJson('a',
        title: 'Edited on laptop',
        updatedAt: fixedNow.add(const Duration(hours: 1))));
    final result = await repository.sync();

    expect(result.pulled, 1);
    expect((await local.getById('a'))?.title, 'Edited on laptop');
  });

  test('8. two sync() calls at once share the same Future', () async {
    online = true;
    await repository.save(makeExpense('a'));

    final first = repository.sync();
    final second = repository.sync();

    expect(identical(first, second), isTrue);
    expect((await first).pushed, 1);
  });

  test('9. an edit made while an upload is in flight stays pendingUpsert',
      () async {
    var now = fixedNow;
    final uploadGate = Completer<void>();
    final slowRemote =
        _GatedRemoteDataSource(onUpsert: () => uploadGate.future);
    final repo = OfflineFirstExpenseRepository(
      local: local,
      remote: slowRemote,
      clock: () => now,
    );
    addTearDown(repo.dispose);

    await repo.save(makeExpense('a', title: 'v1'));
    final syncFuture = repo.sync();
    await settle();

    // User edits the same expense while v1 is still uploading.
    now = fixedNow.add(const Duration(seconds: 5));
    await repo.save(makeExpense('a', title: 'v2'));

    uploadGate.complete();
    await syncFuture;

    final stored = await local.getById('a');
    expect(stored?.title, 'v2');
    expect(stored?.syncState, SyncState.pendingUpsert);
    expect(await repo.pendingChangesCount(), 1);
  });

  test('10. watchAll drops an out-of-order stale read', () async {
    final firstReadGate = Completer<void>();
    final gatedLocal = _OutOfOrderLocalDataSource(firstReadGate: firstReadGate);
    final repo = OfflineFirstExpenseRepository(
      local: gatedLocal,
      remote: remote,
      clock: fixedClock,
    );
    addTearDown(repo.dispose);

    final emissions = <List<Expense>>[];
    final sub = repo.watchAll().listen(emissions.add);
    await settle();

    // Save triggers a second read that completes immediately.
    await repo.save(makeExpense('a', title: 'Fresh'));
    await settle();
    expect(emissions.last.map((e) => e.id), ['a']);

    // Now let the older initial empty read finish; it must NOT overwrite ['a'].
    firstReadGate.complete();
    await settle();
    expect(emissions.length, 1);
    expect(emissions.last.map((e) => e.id), ['a']);
    await sub.cancel();
  });

  test('11. dispose during an in-flight sync does not throw StateError',
      () async {
    final uploadGate = Completer<void>();
    final slowRemote =
        _GatedRemoteDataSource(onUpsert: () => uploadGate.future);
    final repo = OfflineFirstExpenseRepository(
      local: local,
      remote: slowRemote,
      clock: fixedClock,
    );

    await repo.save(makeExpense('a'));
    final syncFuture = repo.sync();
    await settle();

    await repo.dispose();
    uploadGate.complete();
    await expectLater(syncFuture, completes);
  });
}

class _GatedRemoteDataSource implements ExpenseRemoteDataSource {
  _GatedRemoteDataSource({required this.onUpsert});

  final Future<void> Function() onUpsert;
  final Map<String, Map<String, Object?>> _store = {};

  @override
  Future<void> upsert(Map<String, Object?> json) async {
    await onUpsert();
    _store[json['id']! as String] = Map.of(json);
  }

  @override
  Future<void> delete(String id) async => _store.remove(id);

  @override
  Future<List<Map<String, Object?>>> fetchAll() async => _store.values.toList();
}

class _OutOfOrderLocalDataSource extends InMemoryExpenseLocalDataSource {
  _OutOfOrderLocalDataSource({required this.firstReadGate});

  final Completer<void> firstReadGate;
  var _reads = 0;

  @override
  Future<List<ExpenseRecord>> getAll() async {
    final call = ++_reads;
    final snapshot = await super.getAll();
    if (call == 1) await firstReadGate.future;
    return snapshot;
  }
}
