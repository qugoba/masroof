import 'package:flutter/material.dart';

import '../../../domain/entities/expense.dart';
import '../../common/category_style.dart';
import '../../common/money.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final category = expense.category;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: category.color.withValues(alpha: 0.15),
        foregroundColor: category.color,
        child: Icon(category.icon),
      ),
      title: Text(expense.title),
      subtitle: Text('${formatDate(expense.date)} · ${category.label}'),
      trailing: Text(
        formatCents(expense.amountCents),
        style: Theme.of(context).textTheme.titleSmall,
      ),
    );
  }
}
