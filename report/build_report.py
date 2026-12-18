"""Builds 202513056-Task2.docx. Run from the project root:
    python report/build_report.py
Citations are written as {key}; they are numbered [n] in order of first use,
and the reference list is printed in that order (IEEE style)."""
import re
from pathlib import Path

from docx import Document
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_COLOR_INDEX
from docx.opc.constants import RELATIONSHIP_TYPE
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Inches, Pt, RGBColor

REPO_URL = "https://github.com/qugoba/masroof"

FIG = Path("report/figures")
OUT = Path("report/202513056-Task2.docx")
ACCESSED = "Accessed: Dec. 18, 2026."

REFS = {
    "flutter_guide": 'Flutter, "Guide to app architecture," Flutter Documentation. [Online]. '
                     "Available: https://docs.flutter.dev/app-architecture/guide. " + ACCESSED,
    "flutter_reco": 'Flutter, "Architecture recommendations and resources," Flutter Documentation. [Online]. '
                    "Available: https://docs.flutter.dev/app-architecture/recommendations. " + ACCESSED,
    "android_guide": 'Android Developers, "Guide to app architecture." [Online]. '
                     "Available: https://developer.android.com/topic/architecture. " + ACCESSED,
    "android_offline": 'Android Developers, "Build an offline-first app." [Online]. Available: '
                       "https://developer.android.com/topic/architecture/data-layer/offline-first. " + ACCESSED,
    "provider": 'Dash Overflow, "provider," pub.dev package repository. [Online]. '
                "Available: https://pub.dev/packages/provider. " + ACCESSED,
    "martin": "R. C. Martin, *Clean Architecture: A Craftsman's Guide to Software Structure and Design*. "
              "Boston, MA, USA: Pearson, 2017.",
    "ms_mvvm": 'Microsoft, "Model-View-ViewModel," in *Enterprise Application Patterns Using .NET MAUI*. '
               "[Online]. Available: https://learn.microsoft.com/en-us/dotnet/architecture/maui/mvvm. " + ACCESSED,
    "sqflite": 'Tekartik, "sqflite," pub.dev package repository. [Online]. '
               "Available: https://pub.dev/packages/sqflite. " + ACCESSED,
    "fowler_poeaa": "M. Fowler, *Patterns of Enterprise Application Architecture*. Boston, MA, USA: "
                    "Addison-Wesley, 2002.",
    "fowler_di": 'M. Fowler, "Inversion of control containers and the dependency injection pattern," '
                 "martinfowler.com, Jan. 2004. [Online]. Available: https://martinfowler.com/articles/injection.html. "
                 + ACCESSED,
    "flutter_simple": 'Flutter, "Simple app state management," Flutter Documentation. [Online]. '
                      "Available: https://docs.flutter.dev/data-and-backend/state-mgmt/simple. " + ACCESSED,
    "flutter_decl": 'Flutter, "Start thinking declaratively," Flutter Documentation. [Online]. '
                    "Available: https://docs.flutter.dev/data-and-backend/state-mgmt/declarative. " + ACCESSED,
    "claude_code": 'Anthropic, "Overview," Claude Code Docs. [Online]. '
                   "Available: https://code.claude.com/docs/en/overview. " + ACCESSED,
    "pearce": 'H. Pearce, B. Ahmad, B. Tan, B. Dolan-Gavitt, and R. Karri, "Asleep at the keyboard? Assessing '
              "the security of GitHub Copilot's code contributions,\" in *Proc. IEEE Symp. Security and Privacy "
              "(SP)*, 2022, pp. 754–768, doi: 10.1109/SP46214.2022.9833571.",
    "peng": 'S. Peng, E. Kalliamvakou, P. Cihon, and M. Demirer, "The impact of AI on developer productivity: '
            'Evidence from GitHub Copilot," arXiv:2302.06590, Feb. 2023.',
}

order: list[str] = []


def cite(text: str) -> str:
    def repl(m):
        key = m.group(1)
        if key not in REFS:
            raise KeyError(key)
        if key not in order:
            order.append(key)
        return f"[{order.index(key) + 1}]"

    return re.sub(r"\{(\w+)\}", repl, text)


# ---------------------------------------------------------------- styling
doc = Document()
sec = doc.sections[0]
sec.page_width, sec.page_height = Cm(21), Cm(29.7)
for side in ("left_margin", "right_margin", "top_margin", "bottom_margin"):
    setattr(sec, side, Cm(2.54))

normal = doc.styles["Normal"]
normal.font.name = "Calibri"
normal.element.rPr.rFonts.set(qn("w:eastAsia"), "Calibri")
normal.font.size = Pt(11)
normal.paragraph_format.line_spacing = 1.13
normal.paragraph_format.space_after = Pt(5)
normal.paragraph_format.space_before = Pt(0)

for name, size, before in (("Heading 1", 13, 10), ("Heading 2", 11.5, 6)):
    st = doc.styles[name]
    st.font.name = "Calibri"
    rfonts = st.element.rPr.rFonts
    for attr in ("w:asciiTheme", "w:hAnsiTheme", "w:eastAsiaTheme", "w:cstheme"):
        rfonts.attrib.pop(qn(attr), None)
    st.font.size = Pt(size)
    st.font.bold = True
    st.font.italic = False
    st.font.color.rgb = RGBColor(0x0B, 0x3D, 0x5C)
    st.paragraph_format.space_before = Pt(before)
    st.paragraph_format.space_after = Pt(3)
    st.paragraph_format.keep_with_next = True


def add_runs(par, text, size=None, font=None):
    """Very small markup: **bold**, *italic*, ==highlight==."""
    text = cite(text)
    for part in re.split(r"(\*\*[^*]+\*\*|\*[^*]+\*|==[^=]+==)", text):
        if not part:
            continue
        if part.startswith("**"):
            run = par.add_run(part[2:-2])
            run.bold = True
        elif part.startswith("=="):
            run = par.add_run(part[2:-2])
            run.font.highlight_color = WD_COLOR_INDEX.YELLOW
            run.bold = True
        elif part.startswith("*"):
            run = par.add_run(part[1:-1])
            run.italic = True
        else:
            run = par.add_run(part)
        if size:
            run.font.size = Pt(size)
        if font:
            run.font.name = font
    return par


def p(text, align=WD_ALIGN_PARAGRAPH.JUSTIFY, **kw):
    par = doc.add_paragraph()
    par.alignment = align
    return add_runs(par, text, **kw)


def h1(text):
    doc.add_heading(text, level=1)


def h2(text):
    doc.add_heading(text, level=2)


def shade(cell_or_par_pr, color):
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), color)
    cell_or_par_pr.append(shd)


def code(lines):
    doc.paragraphs[-1].paragraph_format.keep_with_next = True
    par = doc.add_paragraph()
    pf = par.paragraph_format
    pf.line_spacing = 1.0
    pf.space_after = Pt(6)
    pf.left_indent = Cm(0.3)
    pf.keep_together = True
    shade(par._p.get_or_add_pPr(), "F2F4F7")
    for i, line in enumerate(lines):
        run = par.add_run(line)
        run.font.name = "Consolas"
        run._element.rPr.rFonts.set(qn("w:hAnsi"), "Consolas")
        run.font.size = Pt(9)
        if i < len(lines) - 1:
            run.add_break()


def caption(text, before=0):
    par = doc.add_paragraph()
    par.alignment = WD_ALIGN_PARAGRAPH.CENTER
    par.paragraph_format.space_before = Pt(before)
    par.paragraph_format.space_after = Pt(6)
    par.paragraph_format.keep_with_next = text.startswith("Table")
    add_runs(par, text, size=10)
    for r in par.runs:
        r.italic = True
    return par


def table(rows, widths, header=True, size=9):
    t = doc.add_table(rows=len(rows), cols=len(rows[0]))
    t.style = "Table Grid"
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    for i, row in enumerate(rows):
        for j, val in enumerate(row):
            cell = t.cell(i, j)
            cell.width = widths[j]
            par = cell.paragraphs[0]
            par.paragraph_format.space_after = Pt(0)
            par.paragraph_format.line_spacing = 1.0
            add_runs(par, val, size=size)
            if header and i == 0:
                for r in par.runs:
                    r.bold = True
                shade(cell._tc.get_or_add_tcPr(), "DCE6EE")
    # keep table rows together with the caption above
    for row in t.rows:
        for cell in row.cells:
            for par in cell.paragraphs:
                par.paragraph_format.keep_with_next = True
    spacer = doc.add_paragraph()
    spacer.paragraph_format.space_after = Pt(2)
    spacer.paragraph_format.line_spacing = 1.0
    spacer.add_run().font.size = Pt(4)
    return t


def add_hyperlink(par, text, url, size=10):
    r_id = par.part.relate_to(url, RELATIONSHIP_TYPE.HYPERLINK, is_external=True)
    hyperlink = OxmlElement("w:hyperlink")
    hyperlink.set(qn("r:id"), r_id)

    new_run = OxmlElement("w:r")
    rPr = OxmlElement("w:rPr")
    rFonts = OxmlElement("w:rFonts")
    rFonts.set(qn("w:ascii"), "Calibri")
    rFonts.set(qn("w:hAnsi"), "Calibri")
    rPr.append(rFonts)
    color = OxmlElement("w:color")
    color.set(qn("w:val"), "0B5394")
    rPr.append(color)
    u = OxmlElement("w:u")
    u.set(qn("w:val"), "single")
    rPr.append(u)
    sz = OxmlElement("w:sz")
    sz.set(qn("w:val"), str(int(size * 2)))
    rPr.append(sz)
    new_run.append(rPr)

    t = OxmlElement("w:t")
    t.text = text
    new_run.append(t)
    hyperlink.append(new_run)
    par._p.append(hyperlink)


# ---------------------------------------------------------------- title block
tp = doc.add_paragraph()
tp.alignment = WD_ALIGN_PARAGRAPH.CENTER
tp.paragraph_format.space_after = Pt(4)
r = tp.add_run("Masroof: An Offline-First Expense Tracker Built with Clean Architecture, "
               "MVVM and the Repository Pattern")
r.bold = True
r.font.size = Pt(15)
r.font.color.rgb = RGBColor(0x0B, 0x3D, 0x5C)
for line in ("Anas Akram Mohammed Shakshak · Student ID 202513056",
             "ITCS4326 (section 100.ITCS4326.2216.31) · Task 2 (individual)",
             "Al-Azhar University – Gaza · December 2026"):
    lp = doc.add_paragraph()
    lp.alignment = WD_ALIGN_PARAGRAPH.CENTER
    lp.paragraph_format.space_after = Pt(0)
    lp.add_run(line)
rp = doc.add_paragraph()
rp.alignment = WD_ALIGN_PARAGRAPH.CENTER
rp.paragraph_format.space_after = Pt(6)
lbl = rp.add_run("Source repository: ")
lbl.font.size = Pt(10)
add_hyperlink(rp, REPO_URL, REPO_URL, size=10)

# ---------------------------------------------------------------- 1
h1("1. Introduction")
p("When the internet connection is unreliable, an app that needs the network to save data quickly "
  "becomes useless. Masroof (مصروف, \"expense\") is a small expense tracker that records a purchase in a few "
  "seconds, shows a monthly summary per category, and keeps working with no connection: every change is "
  "stored on the phone first and uploaded later. I built it with Flutter 3.38.3 (Dart 3.10.1, Material 3) "
  "and ran it on an Android 15 emulator. The task had two goals. The first was to apply recognised "
  "architecture patterns to a working prototype; I applied five, one per layer plus the glue between them "
  "(Section 3). The second was to use AI tools during development and evaluate their output critically "
  "instead of trusting it; Section 5 reports what the tools produced, what I accepted and what I changed.")

# ---------------------------------------------------------------- 2
h1("2. Choosing the Architecture")
p("Before writing code I asked an AI assistant to compare candidate patterns for each concern of the app. "
  "Table 1 summarises the comparison and my decision. I then checked each decision against official "
  "guidance: the Flutter architecture guide and recommendations {flutter_guide}, {flutter_reco} and the "
  "Android architecture guides {android_guide}, {android_offline}. All four recommend a separate UI layer "
  "and data layer, view models that expose immutable UI state, and, for apps that must work offline, a "
  "local database as the single source of truth.")
caption("Table 1. Candidate patterns compared (AI-assisted, checked against [1]–[4]).")
table([
    ["Concern", "Option", "Strength", "Weakness", "Decision"],
    ["State / UI logic", "MVVM + unidirectional data flow", "One immutable state; view model testable without UI",
     "One-off events (SnackBars) need care", "**Chosen**"],
    ["", "MVI", "Strict reducer; every change is an intent", "Extra intents and reducers for two screens", "Rejected"],
    ["", "setState in widgets", "Least code", "Logic mixed with UI; hard to test", "Rejected"],
    ["Layering", "Clean Architecture (3 layers + use cases)", "Rules testable in pure Dart; storage replaceable",
     "More files", "**Chosen**"],
    ["", "Single layer", "Fast to start", "Database code inside widgets", "Rejected"],
    ["Data access", "Offline-first Repository", "Works with no network; UI never waits", "Sync and conflicts to handle",
     "**Chosen**"],
    ["", "Direct API calls", "Simple", "Fails offline; UI blocks on network", "Rejected"],
    ["Dependency injection", "Provider {provider}", "Recommended in Flutter docs; scoped to the widget tree",
     "Missing providers fail at run time", "**Chosen**"],
    ["", "get_it", "Simple service locator", "Hidden global dependencies", "Rejected"],
    ["", "Riverpod", "Compile-safe, powerful", "More concepts than a prototype needs", "Rejected"],
], [Cm(2.3), Cm(3.6), Cm(4.3), Cm(4.0), Cm(1.7)])
p("The chosen set fits a small app for three reasons. It is **testable**: the business rules and the sync "
  "logic run as plain unit tests without a device. It **works offline by design** rather than as an "
  "afterthought. And it is **not over-engineered**: with two screens I kept one feature folder, one view model "
  "per screen and no code generation. MVI and Riverpod are good tools, but here they would add concepts "
  "without adding behaviour a user could see.")

# ---------------------------------------------------------------- 3
h1("3. Applied Patterns")
p("Figure 1 shows how the patterns fit together. Arrows are source-code dependencies: the presentation and "
  "data layers both depend on the domain, and the domain depends on nothing.")
fp = doc.add_paragraph()
fp.alignment = WD_ALIGN_PARAGRAPH.CENTER
fp.paragraph_format.space_after = Pt(0)
fp.paragraph_format.keep_with_next = True
fp.add_run().add_picture(str(FIG / "figure1_layers.png"), width=Cm(15.5))
caption("Figure 1. Layers of Masroof. Dependencies point inward to the pure-Dart domain layer.")

h2("3.1 Clean Architecture")
p("The code is split into *domain*, *data* and *presentation* folders and follows the dependency rule: "
  "source-code dependencies point only inward {martin}. The domain layer is pure Dart: the Expense entity, "
  "the MonthlySummary value, the ExpenseRepository interface and six use cases (AddExpense, WatchExpenses, "
  "DeleteExpense, SyncExpenses, CountPendingChanges and GetMonthlySummary). AddExpense holds every business "
  "rule: the title is trimmed and must have 1–60 characters, the amount must be positive and at most "
  "₪1,000,000, and the date cannot be in the future. Money is stored as integer cents, never as a double, so "
  "totals cannot suffer floating-point rounding. The repository interface lives in the domain while its "
  "implementation lives in the data layer; this dependency inversion means the use cases never know whether "
  "data comes from SQLite, memory or the network. A small script (tool/check_layers.sh) fails if domain/ "
  "imports anything outside itself or if presentation/ imports data/; it passes.")

h2("3.2 MVVM with Unidirectional Data Flow")
p("Each screen has a view model (a ChangeNotifier) that exposes one immutable ExpensesUiState and accepts "
  "events, so data flows in one direction: state goes down to the view and events come up {flutter_guide}, "
  "{android_guide}, {ms_mvvm}. The events form a sealed class, so the compiler checks that the switch in "
  "onEvent handles every case:")
code([
    "sealed class ExpensesEvent { const ExpensesEvent(); }",
    "final class ExpenseDeleted extends ExpensesEvent { final String id; ... }",
    "final class SyncRequested  extends ExpensesEvent { final bool silent; ... }",
    "final class MonthChanged   extends ExpensesEvent { final int offset; ... }",
    "final class MessageShown   extends ExpensesEvent { ... }",
    "// ExpensesViewModel.onEvent: adding an event without a case is a compile error",
    "switch (event) { case ExpenseDeleted(:final id): ...  case MessageShown(): ... }",
])
p("After every await the view model builds the next state from the *current* one, so a slow sync cannot "
  "overwrite a newer month selection with a stale copy. One-off messages such as \"Synced: 2 sent, 0 "
  "received\" are part of the state: the route shows a SnackBar and immediately sends MessageShown, which "
  "clears the message so it is never shown twice. The view model receives use cases only, never the "
  "repository class.")

h2("3.3 Repository with Offline-First Data Sources")
p("OfflineFirstExpenseRepository implements the domain interface on top of two data sources: a local SQLite "
  "table (sqflite {sqflite}) and a remote API. As in Fowler's Repository pattern, it mediates between the "
  "domain and the data-mapping code {fowler_poeaa}. The local database is the single source of truth "
  "{android_offline}: the UI only reads from it through a stream, so the app behaves the same with or "
  "without a connection. Sync bookkeeping (syncState and updatedAt) is kept in a data-layer ExpenseRecord and "
  "never leaks into the domain entity. A save is written locally and marked as pending:")
code([
    "Future<void> save(Expense expense) async {",
    "  await _local.upsert(ExpenseRecord.fromEntity(expense,",
    "      updatedAtMillis: _clock().millisecondsSinceEpoch,",
    "      syncState: SyncState.pendingUpsert));  // stored on the phone first",
    "  _notifyChanged();                          // watchAll() emits the new list",
    "}",
])
p("A delete is a soft delete: the row becomes a *pendingDelete* tombstone, hidden from the UI but kept until "
  "the server confirms. sync() pushes pending changes, then pulls the server copy and resolves conflicts by "
  "last-write-wins on updatedAt. Two guards make this safe: a row is marked synced only if the user did not "
  "edit it while its upload was in flight, and a pulled record never overwrites a local change that has not "
  "been sent. If sync() is called while one is running, the same Future is returned, so two taps never upload "
  "twice. Network errors are converted into a domain SyncFailure, so the view model never sees data-layer "
  "exceptions. In the prototype the remote API is a simulated server that stores JSON strings and can be "
  "switched off from the app bar, which makes the offline behaviour visible on an emulator.")

h2("3.4 Dependency Injection and Declarative UI")
p("All objects are created in one place, main.dart, which acts as the composition root. It chooses the local "
  "data source (SQLite on Android, iOS and macOS; an in-memory map on web and Windows), creates the repository, and "
  "registers it and the use cases with Provider. This is constructor injection as described by Fowler "
  "{fowler_di}, using the package the Flutter documentation recommends for app state {flutter_simple}. No "
  "other class creates its own dependencies, so the tests replace SQLite with an in-memory data source and "
  "the server with a fake without touching production code.")
p("The UI is declarative: ExpensesScreen is a StatelessWidget whose output is a function of its state and "
  "callbacks {flutter_decl}. State is hoisted out of it: the screen never calls Provider and stores nothing, "
  "and only ExpensesRoute connects it to the view model. This is what allows the widget tests to build the "
  "screen from a hand-made ExpensesUiState.")

# ---------------------------------------------------------------- 4
h1("4. Prototype and Testing")
p("The prototype lets the user add an expense (title, amount in ₪, one of six categories, date), see the "
  "month's expenses newest first with a total and a bar per category, move between months, delete with a "
  "swipe, sync with pull-to-refresh or the sync button, and simulate losing the connection with the wifi "
  "button. Figure 2 shows three screens captured from the emulator.")
grid = doc.add_table(rows=1, cols=3)
grid.alignment = WD_TABLE_ALIGNMENT.CENTER
for cell, name in zip(grid.rows[0].cells, ("fig2a_list.png", "fig2b_validation.png", "fig2c_offline.png")):
    par = cell.paragraphs[0]
    par.alignment = WD_ALIGN_PARAGRAPH.CENTER
    par.paragraph_format.space_after = Pt(0)
    par.paragraph_format.keep_with_next = True
    par.add_run().add_picture(str(FIG / name), width=Cm(4.6))
caption("Figure 2. (a) Monthly list and summary; (b) validation error in the add sheet; "
        "(c) offline banner with a change waiting to sync.", before=2)
p("Table 2 lists the automated tests. All 58 pass with flutter test, and flutter analyze reports no issues "
  "with the lint rules prefer_final_locals, unawaited_futures and always_declare_return_types enabled.")
caption("Table 2. Automated tests (results of flutter test).")
table([
    ["Test file", "What it checks", "Tests"],
    ["domain/add_expense_test.dart", "Validation rules of AddExpense: title, amount, date, injected id", "10"],
    ["domain/get_monthly_summary_test.dart", "Month filter, per-category totals, shareOf", "5"],
    ["data/expense_record_test.dart", "Map/JSON round trip; unknown category becomes Other", "4"],
    ["data/offline_first_expense_repository_test.dart",
     "Offline save, sync push/pull, tombstones, conflicts, shared sync, edit-during-upload, stale-read & dispose guards", "11"],
    ["presentation/money_test.dart", "Amount parsing without double; ₪ and date formatting", "12"],
    ["presentation/expenses_view_model_test.dart", "Loading, month filter, delete, offline and sync messages", "6"],
    ["presentation/add_expense_view_model_test.dart", "Form errors and successful save", "4"],
    ["presentation/expenses_screen_test.dart", "Widget tests: empty state, tiles, banner, FAB, swipe", "6"],
    ["**Total**", "", "**58**"],
], [Cm(6.4), Cm(8.6), Cm(1.4)])
p("I also ran a manual scenario on the emulator. I added three expenses in different categories; went "
  "offline and added one (banner: \"Offline · 1 change waiting to sync\"); pulled to refresh (SnackBar "
  "\"Offline — 1 change(s) saved on this device\"); swiped one away (it vanished at once and the count rose "
  "to 2); went online (\"Synced: 2 sent, 0 received\", banner gone); force-closed and reopened the app (data "
  "still there, from SQLite); and tried the month arrows and invalid input. All seven steps behaved as "
  "expected, and the run revealed one visual bug, described in Section 5.")

# ---------------------------------------------------------------- 5
h1("5. Use of AI Tools and Critical Evaluation")
p("I used three AI tools, and every interaction is recorded in the project's AI_USE_LOG.md, which this "
  "section summarises. **Claude** (claude.ai chat, Anthropic) offered app ideas, compared the patterns in "
  "Table 1, wrote the domain and data layers, and wrote a step-by-step instruction file. **Claude Code** "
  "{claude_code}, an agentic coding tool that edits files and runs commands, followed that file: it created "
  "the project, wrote the presentation layer, main.dart and 55 tests, ran the analyzer and the tests, "
  "drove the emulator, checked every reference and drafted this report. Because those two were used on a "
  "paid subscription, I also used a free tool, **Gemini** (via Google Antigravity, free tier), to perform "
  "an independent critical review of the repository class, wider codebase and report. "
  "To be clear: most of the code and the first draft of this report were generated by AI; my role was to "
  "choose, review, test and correct.")
p("**What I accepted and what I changed.** I accepted the pattern set and the core design choices because "
  "each could be checked: integer cents, sync state kept out of the domain, tombstones, the "
  "edit-during-upload guard and the shared in-flight sync are all covered by tests. The analyzer found no "
  "problem in any generated file, which is itself a warning: a clean analysis shows that code is well formed, "
  "not that it is right. The real problems appeared elsewhere (Table 3).")
caption("Table 3. Problems found in AI-generated work and how they were handled.")
table([
    ["Problem", "How it was found", "Action"],
    ["A swiped tile could stay in the widget tree while the list reloaded, which Flutter's Dismissible "
     "does not allow", "Reviewing the delete flow against the widget's contract",
     "View model removes the item before awaiting the repository; covered by a widget test"],
    ["Selected category chip drew a checkmark over its icon", "Manual test on the emulator",
     "showCheckmark: false"],
    ["APK build failed: generated path of 269 characters (Windows limit 260)", "Build error",
     "Built from a short folder"],
    ["Claude Code reference URL had moved", "Opening every reference", "Current URL used"],
    ["A delete made during a running sync waits for the next sync; remote deletes are never pulled",
     "Code review", "Documented as limitations (Section 6)"],
], [Cm(6.6), Cm(4.6), Cm(5.2)])
p("**Review by a free tool.** Gemini reviewed offline_first_expense_repository.dart and the full project. "
  "I accepted four concrete fixes: guarding _notifyChanged() after dispose(), adding a generation counter "
  "and error forwarding in watchAll() to block stale out-of-order reads, re-checking pendingDelete before "
  "local removal, and adding three tests—including the edit-during-upload guard that the draft report had "
  "assumed was already tested (plus a _disposed guard in AddExpenseViewModel and a stricter layer-check "
  "regex). I rejected hard-deleting pendingUpsert rows locally, because an edited previously synced record "
  "also has state pendingUpsert and skipping the tombstone would let the server resurrect it on pull, and "
  "deferred server-side version vectors to avoid over-engineering.")
p("**Risks and how I checked the output.** Research supports this caution. Pearce et al. found that about 40% "
  "of the programs GitHub Copilot generated for security-relevant scenarios were vulnerable {pearce}, while "
  "Peng et al. measured developers with Copilot finishing a task 55.8% faster than a control group {peng}. "
  "AI therefore saves time but produces plausible code that must be verified. I checked the output with the "
  "analyzer and strict lints, 58 unit and widget tests including the sync edge cases, the layer-import "
  "script, the manual emulator scenario, and by reading every file so that I can explain it.")
p("**Lessons.** AI was fastest at boilerplate (state classes, widgets, tests), work that would have taken me "
  "days. The decisions that matter most, such as integer money, where sync state lives and what happens when "
  "two syncs overlap, were right here only because they were stated explicitly and then tested; the "
  "Dismissible problem and the chip bug were found by reviewing against the framework's rules and by running "
  "the app, not by generating more code.")

# ---------------------------------------------------------------- 6
h1("6. Limitations and Future Work")
p("The remote API is simulated in memory; the next step is a real back end, such as a small "
  "backend-for-frontend or a serverless function (pattern 8 of the brief). Last-write-wins compares device "
  "clocks, so a phone with a wrong clock can win a conflict it should lose; a server-assigned version number "
  "would fix this. Deletes made on another device are not pulled, because the pull step only adds or updates "
  "records, and a delete made while a sync is running waits for the next sync. There is no screen for "
  "editing an expense, no authentication and no encryption of the local database. As the app grows, each "
  "feature (expenses, budgets, reports) could become its own module (pattern 7).")

# ---------------------------------------------------------------- 7
h1("7. Conclusion")
p("Masroof shows that five patterns can work together in a small Flutter app without over-engineering it. "
  "Clean Architecture keeps the rules in pure Dart, MVVM with unidirectional data flow keeps the screens "
  "predictable, the offline-first repository keeps the app usable without a connection, and Provider-based "
  "injection with declarative widgets makes every part testable. AI tools generated most of the code "
  "quickly; my contribution was choosing, testing and correcting it, and 58 passing tests, a clean analysis "
  "and a manual offline scenario are the evidence that the result works.")

# ---------------------------------------------------------------- references
h1("References")
unused = [k for k in REFS if k not in order]
if unused:
    raise SystemExit(f"references never cited: {unused}")
for i, key in enumerate(order, 1):
    par = doc.add_paragraph()
    par.alignment = WD_ALIGN_PARAGRAPH.LEFT
    pf = par.paragraph_format
    pf.left_indent = Cm(0.9)
    pf.first_line_indent = Cm(-0.9)
    pf.space_after = Pt(2)
    pf.line_spacing = 1.0
    par.add_run(f"[{i}]\t").font.size = Pt(9.5)
    add_runs(par, REFS[key], size=9.5)

doc.save(OUT)
print("saved", OUT, "with", len(order), "references")
