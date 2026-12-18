import 'package:flutter/material.dart';

import '../../../domain/entities/expense.dart';
import '../../../domain/entities/monthly_summary.dart';
import '../../common/category_style.dart';
import '../../common/money.dart';

/// Month selector, month total and a bar per category.
class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.summary,
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  final MonthlySummary summary;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final categories = ExpenseCategory.values
        .where((c) => summary.byCategory.containsKey(c))
        .toList();

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  icon: const Icon(Icons.chevron_left),
                  onPressed: onPreviousMonth,
                ),
                Expanded(
                  child: Text(
                    formatMonth(summary.month),
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Next month',
                  icon: const Icon(Icons.chevron_right),
                  onPressed: onNextMonth,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 8),
              child: Text(
                formatCents(summary.totalCents),
                style: textTheme.headlineMedium,
              ),
            ),
            for (final c in categories)
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 6),
                child: Row(
                  children: [
                    Icon(c.icon, size: 18, color: c.color),
                    const SizedBox(width: 8),
                    SizedBox(width: 80, child: Text(c.label)),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: summary.shareOf(c),
                        color: c.color,
                        backgroundColor: c.color.withValues(alpha: 0.15),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(formatCents(summary.byCategory[c]!)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
