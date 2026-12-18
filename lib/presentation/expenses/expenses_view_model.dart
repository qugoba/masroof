import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/usecases/expense_usecases.dart';
import 'expenses_state.dart';

/// MVVM with unidirectional data flow:
/// the screen reads [state] (down) and calls [onEvent] (up). Nothing else.
///
/// The view model depends on use cases only, never on the repository
/// implementation or on the database.
class ExpensesViewModel extends ChangeNotifier {
  ExpensesViewModel({
    required WatchExpenses watchExpenses,
    required DeleteExpense deleteExpense,
    required SyncExpenses syncExpenses,
    required CountPendingChanges countPendingChanges,
    required GetMonthlySummary getMonthlySummary,
    DateTime Function()? clock,
  })  : _watchExpenses = watchExpenses,
        _deleteExpense = deleteExpense,
        _syncExpenses = syncExpenses,
        _countPending = countPendingChanges,
        _getMonthlySummary = getMonthlySummary {
    final now = (clock ?? DateTime.now)();
    _state = ExpensesUiState(month: DateTime(now.year, now.month));
  }

  final WatchExpenses _watchExpenses;
  final DeleteExpense _deleteExpense;
  final SyncExpenses _syncExpenses;
  final CountPendingChanges _countPending;
  final GetMonthlySummary _getMonthlySummary;

  late ExpensesUiState _state;
  ExpensesUiState get state => _state;

  /// Every expense (all months), newest first, as last emitted.
  List<Expense> _all = const [];
  StreamSubscription<List<Expense>>? _subscription;
  bool _disposed = false;

  void start() {
    _subscription ??= _watchExpenses().listen(_onExpenses);
    unawaited(onEvent(const SyncRequested(silent: true)));
  }

  Future<void> _onExpenses(List<Expense> all) async {
    _all = all;
    final pending = await _countPending();
    // Build from the CURRENT state: other events may have changed it
    // while we were waiting.
    _emit(_project(_state.copyWith(isLoading: false, pendingSync: pending)));
  }

  Future<void> onEvent(ExpensesEvent event) async {
    switch (event) {
      case ExpenseDeleted(:final id):
        // Remove it from the screen at once, so the swiped tile is gone
        // before any other state change rebuilds the list.
        _all = _all.where((e) => e.id != id).toList();
        _emit(_project(_state));
        await _deleteExpense(id);
        unawaited(onEvent(const SyncRequested(silent: true)));
      case SyncRequested(:final silent):
        await _sync(silent: silent);
      case MonthChanged(:final offset):
        final m = _state.month;
        _emit(_project(
            _state.copyWith(month: DateTime(m.year, m.month + offset))));
      case MessageShown():
        _emit(_state.copyWith(clearMessage: true));
    }
  }

  Future<void> _sync({required bool silent}) async {
    if (_state.isSyncing) return;
    _emit(_state.copyWith(isSyncing: true));
    try {
      final result = await _syncExpenses();
      _emit(_state.copyWith(
        isOffline: false,
        message: silent
            ? null
            : 'Synced: ${result.pushed} sent, ${result.pulled} received',
      ));
    } on SyncFailure {
      final pending = await _countPending();
      _emit(_state.copyWith(
        isOffline: true,
        message:
            silent ? null : 'Offline — $pending change(s) saved on this device',
      ));
    } finally {
      final pending = await _countPending();
      _emit(_state.copyWith(isSyncing: false, pendingSync: pending));
    }
  }

  /// Derives the selected month's list and summary from [_all].
  ExpensesUiState _project(ExpensesUiState s) {
    final inMonth = _all
        .where(
            (e) => e.date.year == s.month.year && e.date.month == s.month.month)
        .toList(growable: false);
    return s.copyWith(
      expenses: inMonth,
      summary: _getMonthlySummary(_all, s.month),
    );
  }

  void _emit(ExpensesUiState next) {
    if (_disposed) return;
    _state = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
