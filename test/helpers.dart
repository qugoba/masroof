import 'dart:async';

import 'package:masroof/domain/entities/expense.dart';
import 'package:masroof/domain/repositories/expense_repository.dart';

/// Lets pending microtasks and zero-delay timers run.
Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

/// "Now" in every test: 18 Dec 2026, 12:00.
final fixedNow = DateTime(2026, 12, 18, 12);

DateTime fixedClock() => fixedNow;

Expense makeExpense(
  String id, {
  String? title,
  int amountCents = 1000,
  ExpenseCategory category = ExpenseCategory.food,
  DateTime? date,
}) {
  return Expense(
    id: id,
    title: title ?? 'Item $id',
    amountCents: amountCents,
    category: category,
    date: date ?? fixedNow,
  );
}

/// Hand-written fake for use-case tests: records what was saved.
class RecordingExpenseRepository implements ExpenseRepository {
  final saved = <Expense>[];

  @override
  Future<void> save(Expense expense) async => saved.add(expense);

  @override
  Stream<List<Expense>> watchAll() => Stream.value(List.of(saved));

  @override
  Future<void> delete(String id) async => saved.removeWhere((e) => e.id == id);

  @override
  Future<int> pendingChangesCount() async => 0;

  @override
  Future<SyncResult> sync() async => const SyncResult(pushed: 0, pulled: 0);
}
