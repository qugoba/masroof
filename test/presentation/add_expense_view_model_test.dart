import 'package:flutter_test/flutter_test.dart';
import 'package:masroof/domain/entities/expense.dart';
import 'package:masroof/domain/usecases/add_expense.dart';
import 'package:masroof/presentation/add_expense/add_expense_view_model.dart';

import '../helpers.dart';

void main() {
  late RecordingExpenseRepository repository;
  late AddExpenseViewModel vm;

  setUp(() {
    repository = RecordingExpenseRepository();
    vm = AddExpenseViewModel(
      AddExpense(repository, clock: fixedClock),
      clock: fixedClock,
    );
  });

  test('an invalid amount shows an error and saves nothing', () async {
    vm.onTitleChanged('Lunch');
    vm.onAmountChanged('abc');
    await vm.submit();
    expect(vm.state.error, 'Enter a valid amount, e.g. 12.50');
    expect(vm.state.isSaved, isFalse);
    expect(repository.saved, isEmpty);
  });

  test('a valid form is saved', () async {
    vm.onTitleChanged('Taxi');
    vm.onAmountChanged('12,50');
    vm.onCategoryChanged(ExpenseCategory.transport);
    await vm.submit();
    expect(vm.state.isSaved, isTrue);
    expect(vm.state.error, isNull);
    expect(repository.saved.single.amountCents, 1250);
    expect(repository.saved.single.category, ExpenseCategory.transport);
  });

  test('a validation error from the use case is shown', () async {
    vm.onTitleChanged('   ');
    vm.onAmountChanged('5');
    await vm.submit();
    expect(vm.state.error, 'Please enter a title.');
    expect(vm.state.isSaving, isFalse);
  });

  test('editing a field clears the error', () async {
    await vm.submit();
    expect(vm.state.error, isNotNull);
    vm.onAmountChanged('1');
    expect(vm.state.error, isNull);
  });
}
