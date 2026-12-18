import 'package:flutter/material.dart';

import 'expenses_state.dart';
import 'widgets/empty_state.dart';
import 'widgets/expense_tile.dart';
import 'widgets/summary_card.dart';
import 'widgets/sync_status_banner.dart';

/// Declarative UI with state hoisting: this widget is a pure function of
/// [state] plus callbacks. It holds no state and never touches Provider,
/// so it can be tested with a hand-made [ExpensesUiState].
class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({
    super.key,
    required this.state,
    required this.isOnline,
    required this.onEvent,
    required this.onToggleNetwork,
    required this.onAddPressed,
  });

  final ExpensesUiState state;
  final bool isOnline;
  final Future<void> Function(ExpensesEvent event) onEvent;
  final VoidCallback onToggleNetwork;
  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Masroof'),
        actions: [
          IconButton(
            tooltip: isOnline ? 'Simulate offline' : 'Go online',
            icon: Icon(isOnline ? Icons.wifi : Icons.wifi_off),
            onPressed: onToggleNetwork,
          ),
          IconButton(
            tooltip: 'Sync now',
            onPressed:
                state.isSyncing ? null : () => onEvent(const SyncRequested()),
            icon: state.isSyncing
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync),
          ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => onEvent(const SyncRequested()),
              child: ListView(
                padding: const EdgeInsets.only(bottom: 88),
                children: [
                  SummaryCard(
                    summary: state.summary,
                    onPreviousMonth: () => onEvent(const MonthChanged(-1)),
                    onNextMonth: () => onEvent(const MonthChanged(1)),
                  ),
                  if (state.pendingSync > 0 || state.isOffline)
                    SyncStatusBanner(
                      pendingSync: state.pendingSync,
                      isOffline: state.isOffline,
                    ),
                  if (state.expenses.isEmpty)
                    const EmptyState()
                  else
                    for (final expense in state.expenses)
                      Dismissible(
                        key: ValueKey(expense.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          color: Theme.of(context).colorScheme.errorContainer,
                          child: const Icon(Icons.delete),
                        ),
                        onDismissed: (_) => onEvent(ExpenseDeleted(expense.id)),
                        child: ExpenseTile(expense: expense),
                      ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: onAddPressed,
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
    );
  }
}
