/// Domain layer: pure Dart, no Flutter or database imports.
library;

enum ExpenseCategory { food, transport, education, bills, health, other }

extension ExpenseCategoryLabel on ExpenseCategory {
  String get label => switch (this) {
        ExpenseCategory.food => 'Food',
        ExpenseCategory.transport => 'Transport',
        ExpenseCategory.education => 'Education',
        ExpenseCategory.bills => 'Bills',
        ExpenseCategory.health => 'Health',
        ExpenseCategory.other => 'Other',
      };
}

/// A single expense. Money is stored as an integer number of cents
/// (agorot) so that totals never suffer from floating-point rounding.
class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amountCents,
    required this.category,
    required this.date,
  });

  final String id;
  final String title;
  final int amountCents;
  final ExpenseCategory category;
  final DateTime date;

  Expense copyWith({
    String? title,
    int? amountCents,
    ExpenseCategory? category,
    DateTime? date,
  }) {
    return Expense(
      id: id,
      title: title ?? this.title,
      amountCents: amountCents ?? this.amountCents,
      category: category ?? this.category,
      date: date ?? this.date,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Expense &&
      other.id == id &&
      other.title == title &&
      other.amountCents == amountCents &&
      other.category == category &&
      other.date == date;

  @override
  int get hashCode => Object.hash(id, title, amountCents, category, date);

  @override
  String toString() => 'Expense($id, $title, $amountCents, ${category.name})';
}
