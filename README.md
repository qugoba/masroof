# Masroof (مصروف)

An offline-first Flutter expense tracker built for **ITCS4326 – Task 2** (Al-Azhar University – Gaza) by **Anas Akram Mohammed Shakshak** (`202513056`).

## Architecture & Patterns

- **Clean Architecture** (`lib/domain`, `lib/data`, `lib/presentation`) with strict inward dependencies enforced by `tool/check_layers.sh`.
- **MVVM with Unidirectional Data Flow** (`ExpensesViewModel`, immutable `ExpensesUiState`, sealed `ExpensesEvent`).
- **Offline-First Repository Pattern** (`OfflineFirstExpenseRepository`) with SQLite (`sqflite`) as the single source of truth, tombstone soft-deletes, and last-write-wins sync.
- **Dependency Injection** via `Provider` in `lib/main.dart` (composition root).
- **Declarative UI with State Hoisting** (`ExpensesScreen` is a stateless widget driven purely by state and callbacks).

## Running & Verifying

```bash
flutter pub get
flutter analyze          # No issues found
flutter test             # 58 passing unit & widget tests
bash tool/check_layers.sh
flutter run
```

## Documentation

- Report: [`report/202513056-Task2.docx`](report/202513056-Task2.docx)
- AI Usage Log: [`AI_USE_LOG.md`](AI_USE_LOG.md)
- Manual Emulator Test Log: [`report/manual_test_results.md`](report/manual_test_results.md)
