# Changelog

All notable changes to **Bádyet** are documented in this file.

## [Unreleased] — Post-`v1.0.1-rc` Polish (`main`)

### Changed (`CR-1` through `CR-5` + Borderless Card Groups — `a033328`)
- **Borderless Card Groups**: Updated `PaperCard` to be transparent and borderless (no opaque box fill, 4-sided border, or shadow) so `PaperCanvas` ruling/grid flows cleanly behind all screen groups.
- **CR-1 (First-Launch Account Naming)**: Updated account field label in `FirstEarningsSetupScreen` to `Where is this money kept?`, pre-filled editable `Cash Wallet`, and set helper text to `e.g., Cash Wallet, GCash, BPI` (keeping Display Name strictly on `You`).
- **CR-2 (`You` Layout Hierarchy)**: Reordered `You` top-to-bottom into `Identity Header` (Display Name with inline edit icon + `Journaling since [Month Year]`, removing the full-width `Edit Name` button) → `Your Money` (Accounts with single `Include in Safe-to-Spend` toggle + `Balance check` and duplicate subtitle removed, Income Sources, Budget Cycle) → `Paper Theme` → `Backup & Recovery` → `App`.
- **CR-3 (`Budget Cycle`)**: Replaced `Payday Schedule` with `Budget Cycle` inside `Your Money`, showing default copy `Monthly (1st to end of month)` and `Set Cycle` action mapped directly to `ConfigureFinancialRhythmCommand`.
- **CR-4 (`How Bádyet Works` Guide)**: Replaced the summary bottom sheet with a pushed, scrollable 1-page `HowBadyetWorksScreen` wrapped in `PaperCanvas` containing the approved plain-English guide across all 6 sections.
- **CR-5 (`About Bádyet` Dialog)**: Updated `About Bádyet` to match the active Paper Theme with privacy summary, `Version 1.0.1`, and tappable `rosas.ph/badyet` that copies `https://rosas.ph/badyet` to the clipboard with SnackBar confirmation.

---

## [1.0.1-rc] — `a2d03f6` (`version: 1.0.1+2`, `schemaVersion = 3`)

### Added
- **Pen & Paper Theme Foundation (`v1.0.1-A`)**: Added `BadyetPaperStyle`, `BadyetPaperTokens` (7 presets: `Illustration White`, `Illustration Dark`, `Yellow Pad`, `Graph Paper`, `Sticky Pink`, `Sticky Mint`, `Sticky Lavender`), `PaperCanvas`, `ui_prefs.json` local persistence, and vertical 5-item switcher with grouped **Sticky Notes** (`Pink`, `Lavender`, `Mint`).
- **App Branding & Fast Startup**: Set display name to `Bádyet`, added status-bar-only fullscreen mode, generated Android/iOS launcher icons (`badyet_appicon.png`), configured Android 12+ adaptive light/dark native splash screens (`splash_light.png`, `splash_dark.png`), and made `lib/main.dart` startup non-blocking.
- **Navigation Shell (`v1.0.1-A`, `RC-4`)**: Added bidirectional horizontal swipe navigation (`PageView`) synchronized with a `56 dp` Top-Accent No-Label bottom navigation bar (`34 × 2.5 dp` flush top ink accent, `24 dp` icons, adaptive `badyet_nav_logo.svg` Home icon).
- **Atomic First-Earnings Command (`RC-1`)**: Added `OpenAccountWithInitialIncomeCommand` so opening an account with newly received income commits in one atomic SQLite transaction.
- **Starter Categories (`RC-2`)**: Added idempotent bootstrap seeding for 10 deterministic starter categories (6 Essential including `Family Support (Padala)`, 4 Non-Essential) and top-right Categories management sheet.
- **Consumer Copy & Polish (`RC-3`)**: Added human date formatting (`BadyetDateFormatting`), day-grouped Journal headers (`Today`, `Yesterday`, `Thu, Dec 17`), visible notes, collapsed `Edited` corrections with audit history sheet, `Goals` balance/allocated dialog helper and top-right overflow menu (`Move Purpose`, `Reassign Account`), and Restore confirmation dialog.

### Changed
- **Overdue Bills in `U` (`RC-1`)**: Updated `SafeToSpendEngine` so `uncoveredDueObligations` includes unpaid obligations with `dueLocalDate <= context.window.end`.
- **Information Architecture (`RC-2`)**: Split `Spending` into **Daily Expenses** and **Commitments** tabs; moved bills, debts, set-asides, and payments from `You` to `Spending → Commitments`; moved `Balance check` (`ReconcileBalance`) from `Journal` into `You → Your Money`; guarded `Include in Safe-to-Spend` toggles with confirmation; derived `Journaling since [Month Year]` from earliest DB timestamp.
- **Clean Consumer Surfaces**: Renamed Home title to `Bádyet`, replaced visible `Rev #N` badges with non-visual `CommittedRevisionTag` markers for `AN-06`, replaced `(L)/(F)/(R)/(U)` labels with plain English, and hid healthy `Read-Write` / `v3` technical status on `You`.

### Fixed
- **Dialog Error Recovery (`RC-1`)**: Fixed Goals and Pay Obligation dialogs to stay open on rejection with inputs preserved, regenerate `commandId` after post-failure edits (preventing `idempotencyConflict`), handle zero-eligible-account taps gracefully, and pre-fill/validate `PayObligation` amounts against remaining unpaid balance.

### Verified
- Host suite: `flutter analyze` (`0` issues), `flutter test --reporter expanded` (`79/79` passing).
- Physical Android 15 (API 35, Redmi Note 13) on-device release gate (`integration_test/device_release_gate_test.dart`): `PASS` (`AT-01`, `AT-08`, `AT-13`, `AN-06`, `AN-08`, restart durability, and backup/restore preservation of `Journaling since`).

---

## [1.0.0] — `f78d815` (`schemaVersion = 3`)

### Added
- **Slice 1A (Foundation Ledger)**: Pure PHP `int64` centavo `Money`, `LocalDate`, IANA timezone validation, Drift `schemaVersion = 1` with `PRAGMA foreign_keys = ON`, `WAL` mode, append-only immutability triggers, SHA-256 command idempotency, Accounts, Opening Checkpoints, Income, Expense, Atomic Transfers, Corrections, Reconciliation, and pure replay/income/spending projections.
- **Slice 1B (Backup & Recovery)**: `VACUUM INTO` consistent snapshots, authenticated `AES-256-GCM` + `PBKDF2-HMAC-SHA256` encrypted export, isolated staged validation restore (`AT-13`), pre-migration snapshots, and Read-Only Recovery Mode (`AN-05`).
- **Slice 2 (Debt, Obligations & Financial Rhythm)**: Non-destructive Drift `1 → 2` migration, liabilities (`RecognizeOpeningDebt`, `BorrowMoney`, `RepayDebt`), recurring/one-time obligations with partial settlement and payment reversal, and versioned local-date `FinancialRhythm` windows.
- **Slice 3 (Goals, Protection & Safe-to-Spend)**: Non-destructive Drift `2 → 3` migration, savings funds & targets, exclusive account-backed claims, release-first enforcement, account eligibility toggling with restricted claim preservation, underbacking diagnostics, and `SafeToSpendEngine`.
- **Slice 4A & 4B (Consumer UI & On-Device Gate)**: Progressive first-earnings setup, 5-destination consumer UI wired to single-revision `BadyetAppState`, `320×640 @ 1.5x` narrow-screen legibility (`AN-08`), and physical Android 15 on-device release gate verification (`54/54` host tests + on-device gate `PASS`).
