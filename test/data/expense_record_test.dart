import 'package:flutter_test/flutter_test.dart';
import 'package:masroof/data/models/expense_record.dart';
import 'package:masroof/domain/entities/expense.dart';

import '../helpers.dart';

void main() {
  final record = ExpenseRecord.fromEntity(
    makeExpense('a', title: 'Bus', category: ExpenseCategory.transport),
    updatedAtMillis: 42,
    syncState: SyncState.pendingUpsert,
  );

  test('toMap / fromMap round trip keeps every field', () {
    final copy = ExpenseRecord.fromMap(record.toMap());
    expect(copy.toMap(), record.toMap());
    expect(copy.syncState, SyncState.pendingUpsert);
    expect(copy.toEntity(), record.toEntity());
  });

  test('toRemoteJson does not contain sync_state', () {
    final json = record.toRemoteJson();
    expect(json.containsKey('sync_state'), isFalse);
    expect(json['amount_cents'], 1000);
  });

  test('an unknown category becomes "other"', () {
    final map = record.toMap()..['category'] = 'crypto';
    expect(
        ExpenseRecord.fromMap(map).toEntity().category, ExpenseCategory.other);
  });

  test('a record from the server is marked as synced', () {
    final remote = ExpenseRecord.fromRemoteJson(record.toRemoteJson());
    expect(remote.syncState, SyncState.synced);
  });
}
