# AI use log — Masroof (Task 2, ITCS4326)

One entry per interaction with an AI tool. Entries are factual; nothing is
invented. Where a step produced no problems, the entry says so.

## 2026-12-18 — Claude (claude.ai chat, Anthropic)
- Purpose: compare architectures, generate code, doc draft (instructions file).
- What I asked (1–2 lines): help me choose an app idea, a platform and at
  least two architecture patterns for Task 2, then write the core layers.
- What it produced: offered several app ideas; I chose an expense tracker in
  Flutter. It proposed the pattern set (Clean Architecture, MVVM with
  unidirectional data flow, offline-first Repository, dependency injection
  with Provider, declarative UI with state hoisting) and wrote the domain
  and data layer files (`lib/domain/**`, `lib/data/**`,
  `lib/core/simulated_network.dart`, `pubspec.yaml`,
  `analysis_options.yaml`), plus a step-by-step instructions file for
  Claude Code.
- What I accepted: the pattern set and all Phase 2 files as written.
  Deliberate design choices in that code: money stored as integer cents;
  sync metadata (`SyncState`, `updatedAt`) kept in the data-layer
  `ExpenseRecord`, not in the domain `Expense`; soft-delete "tombstones"
  until the server confirms a delete; a pushed row is only marked synced if
  it was not edited during the upload; two concurrent `sync()` calls share
  one in-flight Future.
- What was wrong or what I changed, and why: `flutter pub get` and
  `flutter analyze` on these files (Flutter 3.38.3, Dart 3.10.1) reported
  **No issues found**, so nothing was changed at this step.

## 2026-12-18 — Claude Code (Anthropic, paid subscription)
- Purpose: generate code (presentation layer, `main.dart`, tests), run
  analyzer/tests, explain.
- What I asked (1–2 lines): follow the instructions file: create the
  project, copy the Phase 2 files, write the Phase 3 files and tests, then
  verify.
- What it produced: the Flutter project (`flutter create`, Flutter 3.38.3 /
  Dart 3.10.1), the whole presentation layer (`money.dart`,
  `category_style.dart`, `ExpensesUiState` + sealed `ExpensesEvent`,
  `ExpensesViewModel`, `AddExpenseViewModel`, the stateless
  `ExpensesScreen` and its widgets, `ExpensesRoute`, the add-expense
  sheet), `app.dart`, `main.dart` (composition root), 8 test files with
  55 tests, `tool/check_layers.sh`, the git history, the emulator run and
  the screenshots in `report/screenshots/`.
- What I accepted: all of the above, after `flutter analyze` (No issues
  found), `flutter test` (55/55 passed), the layer check (passed) and the
  7-step manual scenario on an Android emulator (all steps passed, see
  `report/manual_test_results.md`).
- What was wrong or what I changed, and why (real events, in order):
  1. `flutter analyze` reported **no issues** on the first run, both for
     the Phase 2 files and for the new presentation layer. Nothing had to
     be fixed for the analyzer.
  2. `dart format .` re-wrapped 9 files (including two Phase 2 files,
     `add_expense.dart` and `main.dart`). Layout only, no behaviour change.
  3. `git add` failed with "Filename too long" on an iOS file, because the
     project folder path is very long. Fixed with
     `git config core.longpaths true`.
  4. Design change versus the instructions: on `ExpenseDeleted` the view
     model now removes the item from its list **before** awaiting the
     repository. Reason: Flutter's `Dismissible` asserts if a dismissed
     tile is still in the tree when it rebuilds; with the original order
     the "syncing" state change could rebuild the list before the
     repository stream re-emitted. This was found by reasoning about the
     code, not by a crash, and the widget test for swiping models the
     same rule (the parent removes the item).
  5. Design change: `ExpensesScreen.onEvent` returns a `Future`, so the
     pull-to-refresh spinner stays visible until the sync finishes.
  6. The Android emulator ("Pixel_7a") would not start: "Not enough space
     to create userdata partition" (C: had 2.1 GB free, it needed 12 GB).
     A second emulator was created on drive E: with a 4 GB data partition.
  7. `flutter build apk` failed: the shader compiler could not write
     `.../build/app/intermediates/.../stretch_effect.frag` because the
     path was 269 characters (Windows limit 260). The APK was built from a
     clone of the repository in a short folder (`E:\masroof_build`).
  8. UI bug found during the manual test: the selected category chip drew
     its checkmark on top of the category icon. Fixed with
     `showCheckmark: false` (commit "Hide chip checkmark ...").
  9. Limitation noticed while reviewing (not fixed, documented): if the
     user deletes an item while a sync is already running, the view model
     skips the second sync request, so that delete waits until the next
     sync. Also, last-write-wins compares device clocks, and deletes made
     on another device are never pulled.
  10. Reference check: every candidate reference was opened. The Claude
      Code page has moved from docs.anthropic.com to
      `https://code.claude.com/docs/en/overview` (title "Overview"); the
      new URL is used. The IEEE Xplore page confirmed pages 754–768 for
      Pearce et al. All other titles matched. The two statistics quoted in
      the report (≈40% vulnerable programs; 55.8% faster) were checked
      against the arXiv abstracts.
  11. Report: Claude Code drafted the text and generated
      `report/202513056-Task2.docx` with `report/build_report.py`
      (python-docx) and Figure 1 with `report/make_figures.py`
      (matplotlib). Word's PDF export gives 6 pages. Two layout problems
      were fixed after looking at the PDF: a code snippet split across two
      pages, and a screenshot that showed part of the keyboard. The two
      places that only Anas can fill in (the free tool and its review) are
      highlighted in yellow in the report.

## 2026-12-18 — Gemini (Google Antigravity, free tier)
- Purpose: critical code review of `offline_first_expense_repository.dart`,
  full codebase and report audit against the Task 2 rubric, and targeted fixes.
- What I asked (1–2 lines): review the submission against the Task 2 brief,
  perform a critical review of
  `lib/data/repositories/offline_first_expense_repository.dart`, fix real bugs,
  and finalize the report within the 6-page limit.
- What it produced:
  1. Identified four issues in `offline_first_expense_repository.dart`:
     `_notifyChanged()` could throw `StateError` if invoked after `dispose()`;
     `watchAll()` had no ordering guard against out-of-order stale reads and
     did not forward read errors to the stream; `pendingDelete` lacked an
     in-flight state re-check before `_local.remove(row.id)`; and the
     edit-during-upload guard had no unit test despite being claimed as tested.
  2. Flagged two wider issues: `AddExpenseViewModel` lacked a `_disposed`
     guard (unlike `ExpensesViewModel`), and `tool/check_layers.sh` allowed
     `../../` imports inside `lib/domain/`.
  3. Noted minor report mismatches (`macOS` omitted from the `sqflite` list,
     title date vs. December 2026 screenshots/references) and filled the
     Section 5 placeholders.
- What I accepted: all four repository fixes plus three new unit tests
  (total tests: 58), the `_disposed` guard in `AddExpenseViewModel`, the
  stricter `tool/check_layers.sh` regex, and the report updates. Verified with
  `flutter analyze` (No issues found), `flutter test` (58/58 passed),
  `tool/check_layers.sh` (Layer check passed), and MS Word PDF export (6 pages).
- What was wrong or what I changed, and why:
  - Rejected hard-deleting `pendingUpsert` rows locally without creating a
    tombstone, because an edited previously-synced expense also has state
    `pendingUpsert`; skipping the tombstone would leave a stale copy on the
    server that would reappear on the next pull.
  - Rejected adding server-side tombstones / version vectors now, because it
    would over-engineer a two-screen prototype with a simulated backend;
    kept as documented limitations in Section 6.
