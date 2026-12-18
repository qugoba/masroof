import 'expense.dart';

/// Totals for one calendar month, overall and per category.
class MonthlySummary {
  const MonthlySummary({
    required this.month,
    required this.totalCents,
    required this.byCategory,
  });

  factory MonthlySummary.empty(DateTime month) => MonthlySummary(
        month: DateTime(month.year, month.month),
        totalCents: 0,
        byCategory: const {},
      );

  /// First day of the month this summary covers.
  final DateTime month;
  final int totalCents;
  final Map<ExpenseCategory, int> byCategory;

  /// Share of the month's total spent in [category], between 0 and 1.
  double shareOf(ExpenseCategory category) {
    if (totalCents == 0) return 0;
    return (byCategory[category] ?? 0) / totalCents;
  }
}
