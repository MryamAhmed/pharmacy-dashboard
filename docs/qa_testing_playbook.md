# QA + Testing Playbook (Pharmacy Dashboard)

A repeatable plan for the three things we did on this app:

1. **Senior-tester audit** → a prioritised bug report (`docs/qa_report.md`).
2. **Fix** the bugs in priority order, with a fix log.
3. **Unit + widget tests** for the whole app, written in parallel by layer.

Use it whenever a new tab / feature lands, before a release, or on a sibling Flutter app that follows the same Clean Architecture + Cubit setup.

---

## 0. Before you start (5 min)

| Check | How |
|---|---|
| Right Flutter | Use FVM: `.fvm/versions/3.41.6/bin/flutter` (the PATH one is too old). |
| Generated files exist | They are gitignored. If missing / stale: `dart run build_runner build --delete-conflicting-outputs`, then `flutter gen-l10n` (build_runner deletes the l10n output every time). |
| Clean baseline | `flutter analyze lib test` and `flutter test` both green. Note the numbers. |
| Branch | Work on a branch; **commit nothing until asked**. |
| Model (CLAUDE.md) | Audit / architecture-level work → **Opus, effort high, thinking on**. Writing tests that mirror an existing pattern → **Sonnet, effort high, thinking on**. Mechanical fixes → Sonnet low. |
| Scope sentence | Write it down: e.g. "home tabs and every screen reachable from them; not auth." |

---

## 1. Phase A — Senior-tester audit

### 1.1 Method (what the tester must actually do)

Read the code **and** the real data. Do not report guesses as facts.

1. **Map the scope**: tabs → screens → cubits → use cases → data sources → endpoints (`.wolf/anatomy.md` first, then the files).
2. **Compare code against real API responses.** Ask the user for a real response (or the Dio log) for each endpoint. Check every JSON key the model reads against the real key (we found `ownerIdNumber` vs `ownerNationalId` this way).
3. **Trace each user action end-to-end**: tap → cubit → use case → API → state → UI. For each, ask "what if it fails / is empty / is slow / is tapped twice?".
4. **Check each screen in 6 states**: loading, data, empty, error, refreshing, partial data (null fields).
5. **Check conventions** from `CLAUDE.md` (one widget per file, shared widgets, `AppColors`, no raw literals, `TestKeys`, l10n for every string).
6. **List what you could not observe** (server behaviour) under **Needs live check** — never mark those as confirmed bugs.

### 1.2 Bug-hunting checklist (every item came from a real finding here)

**Data truthfulness (Highest)**
- [ ] Hardcoded / placeholder values shown as real (avatar, address, owner, "2h ago", greeting name).
- [ ] Fake sections (e.g. "previous ratings") with no data behind them.
- [ ] Actions that report success when the server refused (`success:false`, or `data` flag not matching).
- [ ] A failed first load that looks like real "0 / empty" data.

**Wrong data / unsafe actions (High)**
- [ ] JSON keys that don't match the real API; wrong field shown ("for {reviewer}" instead of reviewee).
- [ ] Irreversible actions (delete, block, reject) with no confirm dialog.
- [ ] Malformed image / PDF / base64 crashing the screen (red error screen).
- [ ] Same stat shown twice / a stat never shown (Home "Active Jobs" ×2).

**Incorrect / confusing (Medium)**
- [ ] Date handling: negative durations, UTC vs local, raw ISO strings in UI, English-only strings.
- [ ] Null / blank names; text overflow with long names; wrong text alignment in RTL (`TextAlign.left`).
- [ ] Silent failures: pull-to-refresh error with no message.
- [ ] `debugPrint` / logs that dump personal data (they also run in release).
- [ ] Rows / buttons that can never be filled or used (always "—", always disabled).
- [ ] Out-of-range values (`rate: -1` → `RangeError`, `rate: 12`).
- [ ] Counters on different screens that disagree.
- [ ] Missing tests.

**Polish / maintainability (Low)**
- [ ] Double-tap pushes a screen twice; failed first load never retries (`_started` guard).
- [ ] No plural forms; raw enum / gender text; empty accessibility labels.
- [ ] Reused `TestKeys`; dead widgets; non-renewed `CancelToken`; raw numeric literals.

### 1.3 Priority definitions

| Priority | Meaning | Rule of thumb |
|---|---|---|
| **Highest** | Shows false data to the admin, or hides a real failure | Fix before any release |
| **High** | Wrong data, irreversible action with no safeguard, crash path | Fix this sprint |
| **Medium** | Incorrect / confusing with a workaround; security / quality hygiene | Next sprint |
| **Low** | Polish, accessibility, maintainability | Backlog |

### 1.4 Finding template (one per bug)

```md
### QA-NN — <short title>
- **Where:** [file.dart:line](../lib/path/file.dart#Lline)
- **What the admin sees / scenario:** <steps + wrong result>
- **Evidence:** <real response key, screenshot, code line>
- **Cause:** <root cause>
- **Fix:** <concrete change>
```

Low items can be one table row: `| QA-NN | problem | where | fix |`.

### 1.5 Report structure (`docs/qa_report.md`)

1. Scope · 2. Method · 3. Summary table (count per priority) · 4. Highest · 5. High · 6. Medium · 7. Low · 8. **Needs live check** (L-1, L-2 … questions for backend) · 9. Suggested fix order · 10. **Fix log** (added as items are fixed).

Mark status in the heading: `✅ FIXED`, `✅ CLOSED (by design — product owner)`, `⏸ OPEN (needs backend answer)`.

### 1.6 Paste-ready prompt — audit

```text
Act as a senior tester. Audit <SCOPE: e.g. the home tabs and every screen
related to them>. Test logic, data, UI and everything else. Compare the code
with the real API responses I will paste. Report every bug with priority
Highest / High / Medium / Low in docs/qa_report.md using the finding template
in docs/qa_testing_playbook.md. Do not change code. List anything that depends
on server behaviour under "Needs live check".
```

---

## 2. Phase B — Fix by priority

Order: **Highest → High → Medium → Low**, one commit-sized batch per priority. After each batch:

1. `flutter analyze lib` clean.
2. Regenerate if you touched freezed states / ARB: `build_runner` then `gen-l10n`.
3. Add or update a test for the fix (a bug fix without a test is not done).
4. Update `docs/qa_report.md` (✅ + fix log) and `lib/features/home/docs/home.md`.
5. Revert stray formatter changes (`git checkout -- <file>`); only run `dart format` on files you changed.

**Decisions that belong to the product owner** (labels, wording, "hide vs show"): list them, ask, and record the answer in the report as `CLOSED (by design)`. Do not guess.

**Done-criteria per item:** the scenario in the report no longer reproduces, a test covers it, docs are updated.

### Paste-ready prompt — fixes

```text
Fix the <Highest|High|Medium|Low> bugs from docs/qa_report.md. Follow CLAUDE.md
(one widget per file, AppSpace/AppColors, shared widgets, doc comments, l10n).
Add tests, run analyze + tests, update the report fix log and home.md. Do not
commit.
```

---

## 3. Phase C — Unit + widget tests for the whole app

### 3.1 Folder layout (mirrors `lib/`)

```text
test/
├── helpers/
│   ├── test_host.dart                  # testHost(child): l10n + ScreenUtil
│   ├── mocks/                          # mocktail mocks, one file per area
│   │   ├── mock_cubits.dart            # MockGeneralCubit
│   │   ├── mock_use_cases.dart         # MockGetRatesUseCase, MockGoRouter
│   │   ├── core_shared_mocks.dart · auth_mocks.dart
│   │   ├── home_data_mocks.dart        # Dio, data sources, repositories
│   │   └── home_presentation_mocks.dart# cubit mocks, router, loadTestFonts()
│   └── fixtures/                       # raw JSON + built entities
│       ├── auth_fixtures.dart · home_fixtures.dart
│       └── home_presentation_fixtures.dart
├── core/            enums · extensions · utils · router · themes
├── shared/          data/models · data/network · domain · presentation/{cubit,widgets}
└── features/
    ├── auth/        data · domain · presentation
    ├── splash/      presentation
    └── home/        data · domain · presentation
```

### 3.2 What to test per layer

| Layer | Test | Pass condition |
|---|---|---|
| **Model** | `fromJson` every field; missing / null keys; wrong types; `toDomain`; `toJson` (request models) | Fields match the `ApiParamConstant` keys |
| **Data source** | Mock `DioClientService`: endpoint + method + params; success → `Right`; non-2xx, `success:false`, `DioException`, unexpected exception → `Left(AppError)` | Verify uses `expectedData: true`, unverify `false` |
| **Repository** | Mock data source: `Right` mapped to entity, `Left` propagated | — |
| **Use case** | Mock repository: success, failure, business rule (e.g. blocked doctors hidden) | — |
| **Cubit** (`blocTest`) | initial state · `load` success · `load` failure · `load` idempotent · retry after failed first load · `refresh` (isRefreshing true→false, `refreshError` / `actionError` with old data kept) · filter / search · actions (verify / reject / block / delete success + failure) · double-tap guard | Exact emitted state sequence |
| **Screen** (widget) | Mock cubit via `BlocProvider.value`: loading skeleton, `AppErrorView` + Retry, data, empty, filter tap calls cubit, search input, confirm dialog before irreversible action, disabled while busy, SnackBar on refresh error | Finds widgets by `TestKeys` |
| **Shared widget** | Render, interaction, edge input (`AppRatingStars` null / -1 / 12, `AppCachedImage` bad data URI) | — |
| **Core** | Enums (filters, status normalisation), extensions, validators, date helpers (`timeAgo`), storage util with a fake platform channel | — |

### 3.3 Rules (from `CLAUDE.md`)

- Tests first for new features (TDD); update the matching test whenever code changes.
- **Never call `getIt`** — inject through constructors.
- **No real network** — mock `DioClientService` / data source / use case.
- Find widgets with **`TestKeys`** constants, not by label text. If a key is missing or reused, fix it in `lib/` (we found `homeTabPage` on 4 scaffolds).
- Mocks live in `test/helpers/mocks/`; fixtures in `test/helpers/fixtures/`.
- Short `///` doc comment at the top of each test file; `group(...)` per unit.

### 3.4 Gotchas we hit (save yourself the time)

| Problem | Fix |
|---|---|
| `flutter` on PATH too old | Use `.fvm/versions/3.41.6/bin/flutter`. |
| `dart format test/` reformats unrelated files | Format only the files you created; `git checkout --` strays. |
| `pumpAndSettle` hangs | Skeletonizer / loaders animate forever → `pump(const Duration(milliseconds: 100))`. |
| False overflow errors in widget tests | Call `loadTestFonts()` (registers DM Sans) and set a phone-sized view: `tester.view.physicalSize` + `devicePixelRatio`, reset in `addTearDown`. |
| `any()` on a non-primitive arg fails | `registerFallbackValue(...)`. |
| Platform plugins (secure storage, url launcher) | Replace the method channel with an in-memory fake handler. |
| `appRouter` calls `getIt` | Test `appPage` / route constants, or build a real `GoRouter` in the test. |
| Splash 2 s timer | Drive with `tester.pump(const Duration(seconds: 2))`. |
| Test fails because of a **real app bug** | Mark `skip: 'BUG: …'`, list it in the report; don't weaken the assertion. |

### 3.5 Parallel work split (what worked: 3 agents, no file conflicts)

Give each agent **disjoint folders and its own helper files**; forbid edits to `lib/` (bugs are reported, not fixed).

| Agent | Owns | Helper files it creates |
|---|---|---|
| 1 | `test/core`, `test/shared`, `test/features/auth`, `test/features/splash` | `core_shared_mocks.dart`, `auth_mocks.dart`, `auth_fixtures.dart` |
| 2 | `test/features/home/{data,domain}` | `home_data_mocks.dart`, `home_fixtures.dart` |
| 3 | `test/features/home/presentation` | `home_presentation_mocks.dart`, `home_presentation_fixtures.dart` |

For a new feature `X`: add an agent that owns `test/features/X/**` and `x_mocks.dart` / `x_fixtures.dart`.

### 3.6 Paste-ready prompt — tests

```text
Write unit and widget tests for <SCOPE>. Follow docs/qa_testing_playbook.md
section 3 (layout, per-layer rules, gotchas) and CLAUDE.md. Use mocktail +
bloc_test, TestKeys, testHost, no getIt, no network. Do not edit lib/; report
real bugs with file:line. Finish with: flutter analyze lib test clean and
flutter test green. Split into parallel agents by layer with disjoint folders.
```

---

## 4. Verification before "done"

Run and paste the real output — do not claim success without it.

```bash
.fvm/versions/3.41.6/bin/flutter analyze lib test     # must say: No issues found
.fvm/versions/3.41.6/bin/flutter test                 # must say: All tests passed
git status --short                                    # only intended files changed
```

Checklist:
- [ ] Every Highest / High item ✅ FIXED with a test
- [ ] Skipped tests each have a `BUG:` reason and appear in the report
- [ ] `docs/qa_report.md` summary counts match the headings
- [ ] Feature doc (`lib/features/<feature>/docs/<feature>.md`) updated
- [ ] No stray `dart format` changes, no `debugPrint` with personal data
- [ ] Smoke-tested on an emulator (unit / widget tests do not replace this)
- [ ] `/flutter-pr-review` run (CLAUDE.md requires it), 🔴 findings fixed
- [ ] `.wolf` logs updated (memory, buglog, cerebrum)
- [ ] Commit only when the owner asks

---

## 5. Re-run schedule

| When | What |
|---|---|
| Every PR | Phase C tests for touched code + analyze |
| New tab / feature | Phase A on the new scope → B → C |
| Before release | Full Phase A re-audit of changed areas; check **Needs live check** answers; full test run + emulator smoke test |
| Backend change | Re-compare real responses with the models; update fixtures + model tests |

## 6. Current state of this app (reference)

- Audit: 34 findings, all fixed or closed except **QA-10 (b)** (are API timestamps UTC?) and **QA-18** (what does `totalDoctors` count?) — waiting for backend answers.
- Tests: ~100 test files, 849 passing, 2 skipped for known bugs.
- Known open bugs from the test run: duplicate `searchHint` with a stray Arabic diacritic in `app_en.arb`; `AppSearchWidget` recreates its controller on rebuild; `SplashCubit.checkToken` has no try/catch; Home / Doctors / Rate `_load` have no try/catch; Home dashboard card can overflow at large text scale; PDF viewer raises an uncaught error for non-`data:` links; shared `ValueKey`s on pharmacy cards and `InformationWidget`.
