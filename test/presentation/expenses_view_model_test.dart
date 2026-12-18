import 'package:flutter_test/flutter_test.dart';
import 'package:masroof/data/datasources/local/expense_local_data_source.dart';
import 'package:masroof/data/datasources/remote/expense_remote_data_source.dart';
import 'package:masroof/data/repositories/offline_first_expense_repository.dart';
import 'package:masroof/domain/usecases/expense_usecases.dart';
import 'package:masroof/presentation/expenses/expenses_state.dart';
import 'package:masroof/presentation/expenses/expenses_view_model.dart';

import '../helpers.dart';

void main() {
  late bool online;
  late OfflineFirstExpenseRepository repository;
  late ExpensesViewModel vm;

  setUp(() async {
    online = true;
    repository = OfflineFirstExpenseRepository(
      local: InMemoryExpenseLocalDataSource(),
      remote: FakeExpenseRemoteDataSource(
        latency: Duration.zero,
        isOnline: () => online,
      ),
      clock: fixedClock,
    );
    await repository.save(makeExpense('dec-1', date: DateTime(2026, 12, 3)));
    await repository.save(makeExpense('dec-2', date: DateTime(2026, 12, 17)));
    await repository.save(makeExpense('nov-1', date: DateTime(2026, 11, 20)));

    vm = ExpensesViewModel(
      watchExpenses: WatchExpenses(repository),
      deleteExpense: DeleteExpense(repository),
      syncExpenses: SyncExpenses(repository),
      countPendingChanges: CountPendingChanges(repository),
      getMonthlySummary: const GetMonthlySummary(),
      clock: fixedClock,
    );
  });

  tearDown(() async {
    vm.dispose();
    await repository.dispose();
  });

  test('start() loads the data and stops loading', () async {
    expect(vm.state.isLoading, isTrue);
    vm.start();
    await settle();
    expect(vm.state.isLoading, isFalse);
    expect(vm.state.pendingSync, 0); // the silent start-up sync ran
  });

  test('only the current month is listed, newest first', () async {
    vm.start();
    await settle();
    expect(vm.state.month, DateTime(2026, 12));
    expect(vm.state.expenses.map((e) => e.id), ['dec-2', 'dec-1']);
    expect(vm.state.summary.totalCents, 2000);
  });

  test('MonthChanged(-1) shows the previous month', () async {
    vm.start();
    await settle();
    await vm.onEvent(const MonthChanged(-1));
    expect(vm.state.month, DateTime(2026, 11));
    expect(vm.state.expenses.map((e) => e.id), ['nov-1']);
  });

  test('ExpenseDeleted removes the item', () async {
    vm.start();
    await settle();
    await vm.onEvent(const ExpenseDeleted('dec-1'));
    expect(vm.state.expenses.map((e) => e.id), ['dec-2']);
    await settle();
    expect(vm.state.expenses.map((e) => e.id), ['dec-2']);
  });

  test('a failed sync sets isOffline and a message; MessageShown clears it',
      () async {
    online = false;
    vm.start();
    await settle();
    expect(vm.state.isOffline, isTrue);
    expect(vm.state.message, isNull); // the start-up sync is silent

    await vm.onEvent(const SyncRequested());
    expect(vm.state.isOffline, isTrue);
    expect(vm.state.message, 'Offline — 3 change(s) saved on this device');
    expect(vm.state.isSyncing, isFalse);

    await vm.onEvent(const MessageShown());
    expect(vm.state.message, isNull);
  });

  test('a successful sync reports what was sent', () async {
    online = false;
    vm.start();
    await settle();
    online = true;
    await vm.onEvent(const SyncRequested());
    expect(vm.state.isOffline, isFalse);
    expect(vm.state.message, 'Synced: 3 sent, 0 received');
    expect(vm.state.pendingSync, 0);
  });
}
