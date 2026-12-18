import 'package:flutter_test/flutter_test.dart';
import 'package:masroof/domain/entities/expense.dart';
import 'package:masroof/domain/usecases/add_expense.dart';

import '../helpers.dart';

void main() {
  late RecordingExpenseRepository repository;
  late AddExpense addExpense;

  setUp(() {
    repository = RecordingExpenseRepository();
    addExpense = AddExpense(
      repository,
      clock: fixedClock,
      idGenerator: () => 'id-1',
    );
  });

  Future<Expense> add({
    String title = 'Lunch',
    int amountCents = 1250,
    DateTime? date,
  }) =>
      addExpense(
        title: title,
        amountCents: amountCents,
        category: ExpenseCategory.food,
        date: date,
      );

  Matcher throwsValidation() => throwsA(isA<ExpenseValidationException>());

  test('trims the title', () async {
    final expense = await add(title: '  Lunch  ');
    expect(expense.title, 'Lunch');
  });

  test('rejects an empty title', () {
    expect(add(title: '   '), throwsValidation());
  });

  test('rejects a 61-character title', () {
    expect(add(title: 'a' * 61), throwsValidation());
  });

  test('rejects zero and negative amounts', () async {
    await expectLater(add(amountCents: 0), throwsValidation());
    await expectLater(add(amountCents: -5), throwsValidation());
  });

  test('rejects an amount above the maximum', () {
    expect(add(amountCents: AddExpense.maxAmountCents + 1), throwsValidation());
  });

  test("rejects tomorrow's date", () {
    expect(
        add(date: fixedNow.add(const Duration(days: 1))), throwsValidation());
  });

  test("accepts today's date", () async {
    final expense = await add(date: DateTime(2026, 12, 18, 23, 59));
    expect(expense.date, DateTime(2026, 12, 18, 23, 59));
  });

  test('uses the injected id generator', () async {
    final expense = await add();
    expect(expense.id, 'id-1');
  });

  test('the repository receives the expense', () async {
    final expense = await add();
    expect(repository.saved, [expense]);
    expect(repository.saved.single.amountCents, 1250);
  });

  test('nothing is saved when validation fails', () async {
    await expectLater(add(title: ''), throwsValidation());
    expect(repository.saved, isEmpty);
  });
}
