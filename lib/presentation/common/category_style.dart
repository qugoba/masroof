import 'package:flutter/material.dart';

import '../../domain/entities/expense.dart';

/// Icons and colours are a presentation concern, so they live here and not
/// in the domain [ExpenseCategory] enum.
extension ExpenseCategoryStyle on ExpenseCategory {
  IconData get icon => switch (this) {
        ExpenseCategory.food => Icons.restaurant,
        ExpenseCategory.transport => Icons.directions_bus,
        ExpenseCategory.education => Icons.school,
        ExpenseCategory.bills => Icons.receipt_long,
        ExpenseCategory.health => Icons.local_hospital,
        ExpenseCategory.other => Icons.category,
      };

  Color get color => switch (this) {
        ExpenseCategory.food => Colors.orange,
        ExpenseCategory.transport => Colors.blue,
        ExpenseCategory.education => Colors.purple,
        ExpenseCategory.bills => Colors.brown,
        ExpenseCategory.health => Colors.red,
        ExpenseCategory.other => Colors.blueGrey,
      };
}
