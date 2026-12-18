import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/expense.dart';
import '../../domain/usecases/add_expense.dart';
import '../common/category_style.dart';
import '../common/money.dart';
import 'add_expense_view_model.dart';

/// Opens the "Add expense" form. Completes with `true` when an expense was
/// saved.
Future<bool?> showAddExpenseSheet(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => ChangeNotifierProvider(
      create: (c) => AddExpenseViewModel(c.read<AddExpense>()),
      child: const _AddExpenseForm(),
    ),
  );
}

class _AddExpenseForm extends StatefulWidget {
  const _AddExpenseForm();

  @override
  State<_AddExpenseForm> createState() => _AddExpenseFormState();
}

class _AddExpenseFormState extends State<_AddExpenseForm> {
  late final AddExpenseViewModel _vm;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _vm = context.read<AddExpenseViewModel>();
    _vm.addListener(_closeWhenSaved);
  }

  // Navigation is a side effect, so it happens in a listener, not in build.
  void _closeWhenSaved() {
    if (_vm.state.isSaved && !_closed) {
      _closed = true;
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: DateUtils.dateOnly(_vm.state.date),
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today,
    );
    if (picked != null) _vm.onDateChanged(picked);
  }

  @override
  void dispose() {
    _vm.removeListener(_closeWhenSaved);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AddExpenseViewModel>().state;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Add expense', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(labelText: 'Title'),
              maxLength: AddExpense.maxTitleLength,
              textCapitalization: TextCapitalization.sentences,
              onChanged: _vm.onTitleChanged,
            ),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '$currencySymbol ',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: _vm.onAmountChanged,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in ExpenseCategory.values)
                  ChoiceChip(
                    // The default checkmark is drawn over the avatar icon.
                    showCheckmark: false,
                    avatar: Icon(c.icon, size: 18, color: c.color),
                    label: Text(c.label),
                    selected: state.category == c,
                    onSelected: (_) => _vm.onCategoryChanged(c),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today),
              label: Text(formatDate(state.date)),
              onPressed: state.isSaving ? null : _pickDate,
            ),
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  state.error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: state.isSaving ? null : _vm.submit,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
