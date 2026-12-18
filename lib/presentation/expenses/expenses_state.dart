import 'package:flutter/foundation.dart';

import '../../domain/entities/expense.dart';
import '../../domain/entities/monthly_summary.dart';

/// Everything the expenses screen shows. Immutable: the view model replaces
/// it with a new copy on every change (state flows DOWN to the view).
@immutable
class ExpensesUiState {
  ExpensesUiState({
    this.isLoading = true,
    required this.month,
    this.expenses = const [],
    MonthlySummary? summary,
    this.pendingSync = 0,
    this.isSyncing = false,
    this.isOffline = false,
    this.message,
  }) : summary = summary ?? MonthlySummary.empty(month);

  final bool isLoading;

  /// First day of the month being shown.
  final DateTime month;

  /// Expenses of [month], newest first.
  final List<Expense> expenses;
  final MonthlySummary summary;

  /// Local changes not yet uploaded.
  final int pendingSync;
  final bool isSyncing;
  final bool isOffline;

  /// One-off text for a SnackBar; cleared with [MessageShown].
  final String? message;

  ExpensesUiState copyWith({
    bool? isLoading,
    DateTime? month,
    List<Expense>? expenses,
    MonthlySummary? summary,
    int? pendingSync,
    bool? isSyncing,
    bool? isOffline,
    String? message,
    bool clearMessage = false,
  }) {
    return ExpensesUiState(
      isLoading: isLoading ?? this.isLoading,
      month: month ?? this.month,
      expenses: expenses ?? this.expenses,
      summary: summary ?? this.summary,
      pendingSync: pendingSync ?? this.pendingSync,
      isSyncing: isSyncing ?? this.isSyncing,
      isOffline: isOffline ?? this.isOffline,
      message: clearMessage ? null : (message ?? this.message),
    );
  }
}

/// User intentions sent UP from the view to the view model.
sealed class ExpensesEvent {
  const ExpensesEvent();
}

final class ExpenseDeleted extends ExpensesEvent {
  const ExpenseDeleted(this.id);

  final String id;
}

final class SyncRequested extends ExpensesEvent {
  const SyncRequested({this.silent = false});

  /// A silent sync shows no SnackBar (used for background syncs).
  final bool silent;
}

final class MonthChanged extends ExpensesEvent {
  const MonthChanged(this.offset);

  /// -1 for the previous month, +1 for the next one.
  final int offset;
}

final class MessageShown extends ExpensesEvent {
  const MessageShown();
}
