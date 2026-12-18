import 'package:flutter_test/flutter_test.dart';
import 'package:masroof/domain/entities/expense.dart';
import 'package:masroof/domain/usecases/expense_usecases.dart';

import '../helpers.dart';

void main() {
  const getSummary = GetMonthlySummary();
  final december = DateTime(2026, 12);

  final expenses = [
    makeExpense('1', amountCents: 1000, date: DateTime(2026, 12, 1)),
    makeExpense('2',
        amountCents: 3000,
        category: ExpenseCategory.transport,
        date: DateTime(2026, 12, 18)),
    makeExpense('3', amountCents: 500, date: DateTime(2026, 12, 31, 23)),
    makeExpense('4', amountCents: 9999, date: DateTime(2026, 11, 30)),
    makeExpense('5', amountCents: 7777, date: DateTime(2027, 1, 1)),
  ];

  test('only expenses of the selected month count', () {
    final summary = getSummary(expenses, december);
    expect(summary.totalCents, 4500);
    expect(summary.month, december);
  });

  test('totals per category', () {
    final summary = getSummary(expenses, december);
    expect(summary.byCategory, {
      ExpenseCategory.food: 1500,
      ExpenseCategory.transport: 3000,
    });
  });

  test('an empty month has a total of 0', () {
    final summary = getSummary(expenses, DateTime(2026, 6));
    expect(summary.totalCents, 0);
    expect(summary.byCategory, isEmpty);
  });

  test('shareOf gives the fraction of the total', () {
    final summary = getSummary(expenses, december);
    expect(
        summary.shareOf(ExpenseCategory.transport), closeTo(3000 / 4500, 1e-9));
    expect(summary.shareOf(ExpenseCategory.health), 0);
  });

  test('shareOf is 0 when the total is 0', () {
    final summary = getSummary(const [], december);
    expect(summary.shareOf(ExpenseCategory.food), 0);
  });
}
