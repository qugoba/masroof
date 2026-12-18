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
- What it produced: (filled in below as work progresses)
- What I accepted:
- What was wrong or what I changed, and why:

## <date> — <free tool name> (free) — TO BE FILLED IN BY ANAS
- Purpose: review
- What I asked (1–2 lines): critical review of
  `lib/data/repositories/offline_first_expense_repository.dart`
- What it produced:
- What I accepted:
- What was wrong or what I changed, and why:
