import '../entities/expense.dart';
import '../entities/monthly_summary.dart';
import '../repositories/expense_repository.dart';

/// Use case: observe all expenses, newest first.
class WatchExpenses {
  const WatchExpenses(this._repository);

  final ExpenseRepository _repository;

  Stream<List<Expense>> call() => _repository.watchAll().map((items) {
        final sorted = [...items]..sort((a, b) => b.date.compareTo(a.date));
        return List.unmodifiable(sorted);
      });
}

class DeleteExpense {
  const DeleteExpense(this._repository);

  final ExpenseRepository _repository;

  Future<void> call(String id) => _repository.delete(id);
}

class SyncExpenses {
  const SyncExpenses(this._repository);

  final ExpenseRepository _repository;

  Future<SyncResult> call() => _repository.sync();
}

class CountPendingChanges {
  const CountPendingChanges(this._repository);

  final ExpenseRepository _repository;

  Future<int> call() => _repository.pendingChangesCount();
}

/// Use case: pure calculation of a month's totals. It has no side effects,
/// so it is tested without any database or UI.
class GetMonthlySummary {
  const GetMonthlySummary();

  MonthlySummary call(List<Expense> expenses, DateTime month) {
    final inMonth = expenses.where(
      (e) => e.date.year == month.year && e.date.month == month.month,
    );
    final byCategory = <ExpenseCategory, int>{};
    var total = 0;
    for (final e in inMonth) {
      total += e.amountCents;
      byCategory.update(e.category, (v) => v + e.amountCents,
          ifAbsent: () => e.amountCents);
    }
    return MonthlySummary(
      month: DateTime(month.year, month.month),
      totalCents: total,
      byCategory: Map.unmodifiable(byCategory),
    );
  }
}
