import '../../domain/entities/expense.dart';

/// Sync bookkeeping is a data-layer concern, so it lives here and never
/// leaks into the domain [Expense] entity.
enum SyncState { synced, pendingUpsert, pendingDelete }

/// Row stored in the local database: an expense plus sync metadata.
class ExpenseRecord {
  const ExpenseRecord({
    required this.id,
    required this.title,
    required this.amountCents,
    required this.category,
    required this.dateMillis,
    required this.updatedAtMillis,
    required this.syncState,
  });

  factory ExpenseRecord.fromEntity(
    Expense e, {
    required int updatedAtMillis,
    required SyncState syncState,
  }) {
    return ExpenseRecord(
      id: e.id,
      title: e.title,
      amountCents: e.amountCents,
      category: e.category.name,
      dateMillis: e.date.millisecondsSinceEpoch,
      updatedAtMillis: updatedAtMillis,
      syncState: syncState,
    );
  }

  /// Reads a row from SQLite.
  factory ExpenseRecord.fromMap(Map<String, Object?> map) {
    return ExpenseRecord(
      id: map['id']! as String,
      title: map['title']! as String,
      amountCents: map['amount_cents']! as int,
      category: map['category']! as String,
      dateMillis: map['date']! as int,
      updatedAtMillis: map['updated_at']! as int,
      syncState: SyncState.values.byName(map['sync_state']! as String),
    );
  }

  /// Reads a record received from the server. Anything that came from the
  /// server is, by definition, in sync.
  factory ExpenseRecord.fromRemoteJson(Map<String, Object?> json) {
    return ExpenseRecord(
      id: json['id']! as String,
      title: json['title']! as String,
      amountCents: json['amount_cents']! as int,
      category: json['category']! as String,
      dateMillis: json['date']! as int,
      updatedAtMillis: json['updated_at']! as int,
      syncState: SyncState.synced,
    );
  }

  final String id;
  final String title;
  final int amountCents;
  final String category;
  final int dateMillis;
  final int updatedAtMillis;
  final SyncState syncState;

  Map<String, Object?> toMap() => {
        ...toRemoteJson(),
        'sync_state': syncState.name,
      };

  Map<String, Object?> toRemoteJson() => {
        'id': id,
        'title': title,
        'amount_cents': amountCents,
        'category': category,
        'date': dateMillis,
        'updated_at': updatedAtMillis,
      };

  Expense toEntity() => Expense(
        id: id,
        title: title,
        amountCents: amountCents,
        // Unknown categories (e.g. added by a newer app version) fall back
        // to "other" instead of crashing.
        category: ExpenseCategory.values.asNameMap()[category] ??
            ExpenseCategory.other,
        date: DateTime.fromMillisecondsSinceEpoch(dateMillis),
      );

  ExpenseRecord copyWith({SyncState? syncState}) => ExpenseRecord(
        id: id,
        title: title,
        amountCents: amountCents,
        category: category,
        dateMillis: dateMillis,
        updatedAtMillis: updatedAtMillis,
        syncState: syncState ?? this.syncState,
      );
}
