import 'dart:math';

import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class ExpenseValidationException implements Exception {
  const ExpenseValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Use case: validate a new expense and store it.
/// The business rules live here, not in the UI and not in the database code.
class AddExpense {
  AddExpense(
    this._repository, {
    DateTime Function()? clock,
    String Function()? idGenerator,
  })  : _clock = clock ?? DateTime.now,
        _newId = idGenerator ?? _defaultId;

  static const maxTitleLength = 60;

  /// Upper limit of 1,000,000.00 to catch typing mistakes.
  static const maxAmountCents = 100000000;

  final ExpenseRepository _repository;
  final DateTime Function() _clock;
  final String Function() _newId;

  static final _random = Random();

  static String _defaultId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(1 << 32)}';

  Future<Expense> call({
    required String title,
    required int amountCents,
    required ExpenseCategory category,
    DateTime? date,
  }) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) {
      throw const ExpenseValidationException('Please enter a title.');
    }
    if (cleanTitle.length > maxTitleLength) {
      throw const ExpenseValidationException(
          'Title must be $maxTitleLength characters or fewer.');
    }
    if (amountCents <= 0) {
      throw const ExpenseValidationException(
          'Amount must be greater than zero.');
    }
    if (amountCents > maxAmountCents) {
      throw const ExpenseValidationException('Amount is too large.');
    }

    final now = _clock();
    final when = date ?? now;
    final today = DateTime(now.year, now.month, now.day);
    if (DateTime(when.year, when.month, when.day).isAfter(today)) {
      throw const ExpenseValidationException(
          'Date cannot be in the future.');
    }

    final expense = Expense(
      id: _newId(),
      title: cleanTitle,
      amountCents: amountCents,
      category: category,
      date: when,
    );
    await _repository.save(expense);
    return expense;
  }
}
