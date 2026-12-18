import 'package:flutter/foundation.dart';

import '../../domain/entities/expense.dart';
import '../../domain/usecases/add_expense.dart';
import '../common/money.dart';

@immutable
class AddExpenseUiState {
  const AddExpenseUiState({
    this.title = '',
    this.amountText = '',
    this.category = ExpenseCategory.food,
    required this.date,
    this.isSaving = false,
    this.error,
    this.isSaved = false,
  });

  final String title;
  final String amountText;
  final ExpenseCategory category;
  final DateTime date;
  final bool isSaving;
  final String? error;

  /// Becomes true once the expense is stored; the sheet then closes.
  final bool isSaved;

  AddExpenseUiState copyWith({
    String? title,
    String? amountText,
    ExpenseCategory? category,
    DateTime? date,
    bool? isSaving,
    String? error,
    bool clearError = false,
    bool? isSaved,
  }) {
    return AddExpenseUiState(
      title: title ?? this.title,
      amountText: amountText ?? this.amountText,
      category: category ?? this.category,
      date: date ?? this.date,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
      isSaved: isSaved ?? this.isSaved,
    );
  }
}

class AddExpenseViewModel extends ChangeNotifier {
  AddExpenseViewModel(this._addExpense, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now {
    _state = AddExpenseUiState(date: _clock());
  }

  final AddExpense _addExpense;
  final DateTime Function() _clock;

  late AddExpenseUiState _state;
  AddExpenseUiState get state => _state;
  bool _disposed = false;

  // Editing any field clears the previous error message.
  void onTitleChanged(String value) =>
      _emit(_state.copyWith(title: value, clearError: true));

  void onAmountChanged(String value) =>
      _emit(_state.copyWith(amountText: value, clearError: true));

  void onCategoryChanged(ExpenseCategory value) =>
      _emit(_state.copyWith(category: value, clearError: true));

  /// The date picker returns midnight; keep the current time of day so that
  /// expenses added on the same day still sort newest first.
  void onDateChanged(DateTime day) {
    final now = _clock();
    _emit(_state.copyWith(
      date: DateTime(day.year, day.month, day.day, now.hour, now.minute),
      clearError: true,
    ));
  }

  Future<void> submit() async {
    if (_state.isSaving || _state.isSaved) return;
    final cents = parseAmountToCents(_state.amountText);
    if (cents == null) {
      _emit(_state.copyWith(error: 'Enter a valid amount, e.g. 12.50'));
      return;
    }
    _emit(_state.copyWith(isSaving: true, clearError: true));
    try {
      await _addExpense(
        title: _state.title,
        amountCents: cents,
        category: _state.category,
        date: _state.date,
      );
      _emit(_state.copyWith(isSaving: false, isSaved: true));
    } on ExpenseValidationException catch (e) {
      _emit(_state.copyWith(isSaving: false, error: e.message));
    }
  }

  void _emit(AddExpenseUiState next) {
    if (_disposed) return;
    _state = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
