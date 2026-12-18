import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/simulated_network.dart';
import '../add_expense/add_expense_sheet.dart';
import 'expenses_screen.dart';
import 'expenses_state.dart';
import 'expenses_view_model.dart';

/// The only place that connects [ExpensesViewModel] to [ExpensesScreen].
class ExpensesRoute extends StatelessWidget {
  const ExpensesRoute({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => ExpensesViewModel(
        watchExpenses: c.read(),
        deleteExpense: c.read(),
        syncExpenses: c.read(),
        countPendingChanges: c.read(),
        getMonthlySummary: c.read(),
      )..start(),
      child: const _ExpensesView(),
    );
  }
}

class _ExpensesView extends StatefulWidget {
  const _ExpensesView();

  @override
  State<_ExpensesView> createState() => _ExpensesViewState();
}

class _ExpensesViewState extends State<_ExpensesView> {
  late final ExpensesViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = context.read<ExpensesViewModel>();
    _vm.addListener(_showMessage);
  }

  /// One-off messages: show the SnackBar, then tell the VM it was shown.
  void _showMessage() {
    final message = _vm.state.message;
    if (message == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    unawaited(_vm.onEvent(const MessageShown()));
  }

  void _toggleNetwork() {
    final network = context.read<SimulatedNetwork>();
    network.toggle();
    if (network.isOnline) unawaited(_vm.onEvent(const SyncRequested()));
  }

  Future<void> _addExpense() async {
    final saved = await showAddExpenseSheet(context);
    if (saved == true) await _vm.onEvent(const SyncRequested(silent: true));
  }

  @override
  void dispose() {
    _vm.removeListener(_showMessage);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExpensesScreen(
      state: context.watch<ExpensesViewModel>().state,
      isOnline: context.watch<SimulatedNetwork>().isOnline,
      onEvent: _vm.onEvent,
      onToggleNetwork: _toggleNetwork,
      onAddPressed: _addExpense,
    );
  }
}
