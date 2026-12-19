# Bádyet

Offline-first, privacy-first personal finance journal for Philippine Peso (PHP) cash flow, bills, debt, purposeful savings, and Safe-to-Spend—built with Flutter, Dart, and Drift/SQLite (`schemaVersion = 3`).

- **Version**: `1.0.1+2` (`v1.0.1-rc` + CR-1..CR-5)
- **Website**: [rosas.ph/badyet](https://rosas.ph/badyet)
- **Privacy**: 100% local on-device ledger — no accounts, no bank logins, no cloud sync, no tracking.

## Core Architecture & Financial Invariants

Bádyet separates domain rules, pure projections, command orchestration, SQLite persistence, and presentation:

- **Exact Money & Dates (`lib/domain/`)**: PHP amounts are represented strictly as signed checked `int64` centavos (`Money`) with exact 2-decimal parsing (`Money.parsePhp`). Dates use explicit `LocalDate` (`YYYY-MM-DD`) and validated IANA timezones (`Asia/Manila` default). Zero floating-point (`double`/`num`) money arithmetic.
- **Append-Only Ledger & Single-Revision Projections (`lib/engines/`, `lib/application/`)**:
  - Account balances are derived exclusively from opening checkpoints plus signed cash effects—never stored in a mutable authoritative column.
  - Every mutating command carries a durable `commandId` and canonical SHA-256 payload fingerprint (`Q-07`, `AN-07`).
  - All 8 pure projection engines (`LedgerReplayEngine`, `IncomeProjectionEngine`, `SpendingProjectionEngine`, `DebtProjectionEngine`, `ObligationProjectionEngine`, `FundingProjectionEngine`, `ProtectionDiagnosticsEngine`, `SafeToSpendEngine`) compute from ONE committed revision snapshot (`AN-06`).
  - **Safe-to-Spend**: `STS = L - F - R - U`, where `L` is eligible liquid cash, `F` is goal funding on eligible accounts, `R` is bill set-asides on eligible accounts, and `U` is uncovered unpaid obligations due in or overdue prior to the active window (`dueLocalDate <= window.end`). Negative `STS` is displayed honestly without clamping.
  - **Release-First Protection**: Ordinary outflows cannot consume protected goal allocations or bill set-asides (`claimBackingViolation`); users release funds explicitly first.
  - **Atomic First-Earnings Setup**: Recording initial balance as newly received income executes inside one atomic SQLite transaction (`OpenAccountWithInitialIncomeCommand`).
- **Persistence, Encrypted Backup & Recovery (`lib/persistence/`)**:
  - Drift/SQLite at `schemaVersion = 3` (`PRAGMA foreign_keys = ON`, `WAL` mode, append-only immutability triggers, non-destructive `1 → 2` and `2 → 3` migrations).
  - Consistent encrypted backups (`VACUUM INTO` snapshot + authenticated manifest + `AES-256-GCM` with `PBKDF2-HMAC-SHA256`) with isolated staged validation (`PRAGMA integrity_check`, `foreign_key_check`, replay verification) before atomic swap (`AT-13`).
  - Failed migrations preserve a pre-migration snapshot and enter explicit **Read-Only Recovery Mode** (`AN-05`).

## Consumer Experience & Information Architecture

- **Progressive First-Earnings Setup** (`FirstEarningsSetupScreen`): Prompts `Where is this money kept?` (pre-filled editable `Cash Wallet`, helper `e.g., Cash Wallet, GCash, BPI`), account type, PHP amount, and an explicit choice between **"Money I already have"** (opening checkpoint; received income `₱0.00`) or **"Newly received income"** (atomic `₱0` checkpoint + income event).
- **Navigation Shell** (`BadyetShell`):
  - Fullscreen mode hides the Android bottom system navigation bar while keeping the top status bar visible with theme-adaptive icon contrast.
  - Continuous `PaperCanvas` across 5 destinations with bidirectional horizontal swipe (`PageView`) and a `56 dp` Top-Accent No-Label bottom navigation bar (`34 × 2.5 dp` flush top ink accent, `24 dp` icons, adaptive SVG home icon, screen-reader labels & tooltips).
- **Five Destinations**:
  1. **Bádyet (Home)**: Plain-English Safe-to-Spend summary (`Available cash`, `Saved for goals`, `Set aside for bills`, `Still needed for bills`), human-formatted cycle windows (`Dec 1 – 31`), `Due this cycle` direct jump to `Spending → Commitments`, eligible accounts, protection diagnostics, and contextual income summary (hidden when unconfigured and `₱0.00`).
  2. **Spending**: Inline two-tab split:
     - **Daily Expenses**: Net actual expenditure by category, essential vs non-essential, and **Padala** tracked separately (strictly isolated from unpaid bills and debt principal), plus a top-right Categories sheet seeded idempotently with 10 starter categories.
     - **Commitments**: Add/manage bills and debts, set aside/release bill reservations, pay obligations (full or partial with UI pre-fill & remaining-unpaid cap), and repay debt with explicit principal/interest/fees breakdown.
  3. **Journal**: Day-grouped immutable feed (`Today`, `Yesterday`, `Thu, Dec 17`), visible entry notes, forms for income/expense/transfer/borrowing/repayment/payment, and collapsed `Edited` corrections with a tappable audit history sheet.
  4. **Goals**: Purpose-based savings funds with per-account breakdowns, targets, balance/allocated helper text inside Allocate/Release dialogs, `+ New Fund` on canvas, and `Move Purpose` / `Reassign Account` in the top-right overflow menu.
  5. **You** (borderless top-to-bottom layout):
     - **Identity Header**: Display Name with inline edit icon and derived `Journaling since [Month Year]`.
     - **Your Money**: Accounts (guarded `Include in Safe-to-Spend` confirmation switch + `Balance check`), Income Sources, and **Budget Cycle** (defaults to `Monthly (1st to end of month)` with `Set Cycle` mapped to `ConfigureFinancialRhythmCommand`).
     - **Paper Theme**: Vertical 5-item selector with grouped **Sticky Notes** (`Pink`, `Lavender`, `Mint`).
     - **Backup & Recovery**: Clean healthy state (technical DB status shown only in recovery mode), encrypted Export, and confirmation-guarded Restore.
     - **App**: Pushes the static 1-page `How Bádyet Works` guide screen (`HowBadyetWorksScreen`) and opens the themed `About Bádyet` dialog with tappable clipboard link (`rosas.ph/badyet`).

## Pen & Paper Theme System & Startup

- **7 Paper Presets** (`lib/presentation/theme/badyet_paper_theme.dart`): `Illustration White`, `Illustration Dark`, `Yellow Pad`, `Graph Paper`, `Sticky Notes — Pink`, `Sticky Notes — Lavender`, and `Sticky Notes — Mint`, persisted locally in `ui_prefs.json`.
- **Borderless Card Groups**: `PaperCard` renders transparent and borderless so `PaperCanvas` ruling/grid flows behind every screen group, using light `tokens.rulingColor` horizontal dividers only where internal section separation is needed.
- **Fast Non-Blocking Cold Start**: Android 12+ / legacy Android / iOS adaptive native splash (`#FBFBFA` light / `#161618` dark with `splash_light.png` / `splash_dark.png`) transitions seamlessly into a non-blocking `runApp()` bootstrap while DB, timezone, and UI preferences initialize asynchronously.

## Repository Layout

```text
badyet/
├── README.md                           # Project overview, architecture, IA, and commands
├── CHANGELOG.md                        # Versioned history from v1.0.0 through v1.0.1-rc + CR-1..CR-5
├── pubspec.yaml                        # App version (1.0.1+2), dependencies, assets, icon & splash config
├── docs/
│   ├── README.md                       # Specification index & v1.0.1-rc amendment summary
│   └── specs/                          # Approved v1 architecture, product, handoff, and QA specs
│       ├── Badyet_Domain_Architecture.docx
│       ├── Badyet_Engineering_Handoff.docx
│       ├── Badyet_Product_and_Journeys.docx
│       └── Badyet_QA_Acceptance_Matrix.docx
├── assets/
│   ├── README.md                       # Asset conventions, registered files, and regeneration commands
│   ├── branding/                       # splash_light.png, splash_dark.png
│   ├── fonts/                          # Reserved for bundled typography (.ttf / .otf)
│   ├── icons/                          # badyet_appicon.png, badyet_nav_logo.svg
│   └── themes/                         # Reserved for optional paper textures
├── lib/
│   ├── main.dart                       # Non-blocking bootstrap, fullscreen status-bar mode, adaptive splash
│   ├── domain/                         # Pure PHP int64 Money, LocalDate, recurrence, records & failures
│   ├── engines/                        # 8 pure revision-tagged projection engines
│   ├── application/                    # Typed commands, SHA-256 idempotency, transactional command service
│   ├── persistence/                    # Drift schema v3, migrations, append-only triggers, encrypted backup/restore, recovery
│   └── presentation/
│       ├── state/                      # Single-revision BadyetAppState, starter categories, ui_prefs.json
│       ├── theme/                      # BadyetPaperTokens (7 presets) & BadyetTheme Material 3 builder
│       ├── widgets/                    # PaperCanvas, borderless PaperCard, MoneyInputField, date formatting, dialogs, banners
│       └── screens/                    # FirstEarningsSetup, BadyetShell, Home, Spending, Journal, Goals, You, HowBadyetWorks
├── test/
│   ├── domain/                         # Money, LocalDate, and financial rhythm unit tests
│   ├── acceptance/                     # Slice 1A–3 DB acceptance, migrations, backup/recovery, RC-1 gates
│   ├── presentation/                   # Slice 4A, v1.0.1-A theme/swipe, RC-2 IA, RC-3 & CR-1..CR-5, AN-08
│   └── widget_test.dart                # Bootstrap smoke test
└── integration_test/
    └── device_release_gate_test.dart   # Physical Android SQLite v3 end-to-end release gate
```

## Verification & Build Commands

```bash
# Static analysis (must exit 0 with zero issues)
flutter analyze

# Full host test suite (79 tests across domain, acceptance, migrations, backup/restore, and presentation)
flutter test --reporter expanded

# Physical Android device end-to-end release gate
flutter test integration_test/device_release_gate_test.dart -d <device_id> --reporter expanded

# Fast AOT Android profile APK for device testing
flutter build apk --profile

# Regenerate platform launcher icons & native splash screens after updating assets
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```
