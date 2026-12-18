import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroof/domain/entities/expense.dart';
import 'package:masroof/domain/usecases/expense_usecases.dart';
import 'package:masroof/presentation/common/money.dart';
import 'package:masroof/presentation/expenses/expenses_screen.dart';
import 'package:masroof/presentation/expenses/expenses_state.dart';
import 'package:masroof/presentation/expenses/widgets/expense_tile.dart';

import '../helpers.dart';

/// Builds a state by hand: no view model, no repository.
ExpensesUiState stateWith(List<Expense> expenses,
    {int pendingSync = 0, bool isOffline = false}) {
  final month = DateTime(2026, 12);
  return ExpensesUiState(
    isLoading: false,
    month: month,
    expenses: expenses,
    summary: const GetMonthlySummary()(expenses, month),
    pendingSync: pendingSync,
    isOffline: isOffline,
  );
}

void main() {
  late List<ExpensesEvent> events;
  late bool addPressed;

  setUp(() {
    events = [];
    addPressed = false;
  });

  Widget app(ExpensesUiState state) => MaterialApp(
        home: ExpensesScreen(
          state: state,
          isOnline: true,
          onEvent: (e) async => events.add(e),
          onToggleNetwork: () {},
          onAddPressed: () => addPressed = true,
        ),
      );

  final lunch = makeExpense('a', title: 'Lunch', amountCents: 1250);
  final bus = makeExpense('b',
      title: 'Bus', amountCents: 300, category: ExpenseCategory.transport);

  testWidgets('shows the empty state when there are no expenses',
      (tester) async {
    await tester.pumpWidget(app(stateWith(const [])));
    expect(find.text('No expenses this month'), findsOneWidget);
    expect(find.byType(ExpenseTile), findsNothing);
  });

  testWidgets('tiles show the title and the formatted amount', (tester) async {
    await tester.pumpWidget(app(stateWith([lunch, bus])));
    expect(find.byType(ExpenseTile), findsNWidgets(2));
    final firstTile = find.byType(ExpenseTile).first;
    expect(find.descendant(of: firstTile, matching: find.text('Lunch')),
        findsOneWidget);
    expect(
        find.descendant(of: firstTile, matching: find.text(formatCents(1250))),
        findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
  });

  testWidgets('the banner shows the pending count', (tester) async {
    await tester.pumpWidget(app(stateWith([lunch], pendingSync: 3)));
    expect(find.text('3 changes waiting to sync'), findsOneWidget);

    await tester
        .pumpWidget(app(stateWith([lunch], pendingSync: 1, isOffline: true)));
    expect(find.text('Offline · 1 change waiting to sync'), findsOneWidget);
  });

  testWidgets('no banner when everything is synced', (tester) async {
    await tester.pumpWidget(app(stateWith([lunch])));
    expect(find.textContaining('waiting to sync'), findsNothing);
  });

  testWidgets('tapping the FAB calls onAddPressed', (tester) async {
    await tester.pumpWidget(app(stateWith(const [])));
    await tester.tap(find.text('Add expense'));
    expect(addPressed, isTrue);
  });

  testWidgets('swiping a tile sends ExpenseDeleted with its id',
      (tester) async {
    // The parent owns the state (state hoisting) and removes the item when
    // the event arrives, like the real view model does.
    var expenses = [lunch, bus];
    await tester.pumpWidget(MaterialApp(
      home: StatefulBuilder(
        builder: (context, setState) => ExpensesScreen(
          state: stateWith(expenses),
          isOnline: true,
          onEvent: (e) async {
            events.add(e);
            if (e is ExpenseDeleted) {
              setState(() =>
                  expenses = expenses.where((x) => x.id != e.id).toList());
            }
          },
          onToggleNetwork: () {},
          onAddPressed: () {},
        ),
      ),
    ));

    await tester.drag(find.byKey(const ValueKey('b')), const Offset(-600, 0));
    await tester.pumpAndSettle();

    expect(events.whereType<ExpenseDeleted>().single.id, 'b');
    expect(find.text('Bus'), findsNothing);
  });
}
