import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/simulated_network.dart';
import 'data/datasources/local/expense_local_data_source.dart';
import 'data/datasources/local/sqflite_expense_local_data_source.dart';
import 'data/datasources/remote/expense_remote_data_source.dart';
import 'data/repositories/offline_first_expense_repository.dart';
import 'domain/repositories/expense_repository.dart';
import 'domain/usecases/add_expense.dart';
import 'domain/usecases/expense_usecases.dart';

/// Composition root (dependency injection). This is the only file that
/// knows about every layer; everything else receives its dependencies.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final network = SimulatedNetwork();
  final ExpenseLocalDataSource local;
  if (_sqfliteSupported) {
    local = await SqfliteExpenseLocalDataSource.open();
  } else {
    debugPrint('sqflite is not available on this platform: '
        'using in-memory storage (data is lost on restart).');
    local = InMemoryExpenseLocalDataSource(); // web / Windows fallback
  }
  final remote = FakeExpenseRemoteDataSource(isOnline: () => network.isOnline);
  final ExpenseRepository repository =
      OfflineFirstExpenseRepository(local: local, remote: remote);

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider<SimulatedNetwork>.value(value: network),
      Provider<ExpenseRepository>.value(value: repository),
      Provider(create: (c) => AddExpense(c.read<ExpenseRepository>())),
      Provider(create: (c) => WatchExpenses(c.read<ExpenseRepository>())),
      Provider(create: (c) => DeleteExpense(c.read<ExpenseRepository>())),
      Provider(create: (c) => SyncExpenses(c.read<ExpenseRepository>())),
      Provider(create: (c) => CountPendingChanges(c.read<ExpenseRepository>())),
      Provider(create: (_) => const GetMonthlySummary()),
    ],
    child: const MasroofApp(),
  ));
}

bool get _sqfliteSupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS);
