# Bádyet Documentation

## Authoritative v1 Specifications (`docs/specs/`)

The four baseline specification documents define Bádyet's core product, domain, engineering, and QA acceptance contracts:

- `specs/Badyet_Domain_Architecture.docx` — Frozen decisions (`D1–D6`, `OD-01–OD-08`), invariants (`I-01–I-14`), `Safe-to-Spend` formula (`L - F - R - U`), persistence, backup/restore, and recovery rules.
- `specs/Badyet_Engineering_Handoff.docx` — Implementation slices (`Slice 0` through `Slice 4B`), layer boundaries, and delivery evidence gate.
- `specs/Badyet_Product_and_Journeys.docx` — Progressive first-earnings onboarding, five destinations, and calm consumer design principles.
- `specs/Badyet_QA_Acceptance_Matrix.docx` — Acceptance tests (`AT-01–AT-14`), edge-case queries (`Q-01–Q-08`), and architecture/UI non-negotiables (`AN-01–AN-08`).

## v1.0.1-rc Product & Engine Amendments

The baseline `.docx` specifications remain archived unmodified under `docs/specs/`. The following approved refinements were applied in `v1.0.1` / `v1.0.1-rc` (keeping Drift `schemaVersion = 3` and all financial invariants intact):

1. **Overdue Unpaid Obligations in `U` (RC-1)**: `SafeToSpendEngine.uncoveredDueObligations` includes all unpaid obligations with `dueLocalDate <= context.window.end` so missed prior-cycle bills never artificially inflate `Safe-to-Spend` on cycle rollover.
2. **Atomic First-Earnings Initial Income (RC-1)**: Opening a new account with newly received income uses `OpenAccountWithInitialIncomeCommand` so the `₱0` opening checkpoint and `RecordIncome` event commit inside a single SQLite transaction.
3. **Spending Tab Split & `You` Cleanup (RC-2)**: Commitments (bills, debts, bill set-asides, payments, debt repayments) moved from `You` into `Spending → Commitments`, while `Spending → Daily Expenses` remains strictly isolated for actual consumption and Padala. `ReconcileBalance` moved out of `Journal` into `You → Your Money` as `Balance check`. Ten deterministic starter categories seed idempotently on consumer bootstrap.
4. **Pen & Paper Visual System & Navigation (v1.0.1-A / RC-4)**: 7 paper presets (`Illustration White`, `Illustration Dark`, `Yellow Pad`, `Graph Paper`, and grouped `Sticky Notes: Pink · Lavender · Mint`), continuous `PaperCanvas`, borderless transparent `PaperCard` groups, horizontal swipe navigation, and a `56 dp` Top-Accent No-Label bottom navigation bar with adaptive SVG Home icon.
5. **Copy, Onboarding & `You` Hierarchy Polish (RC-3 / CR-1..CR-5)**:
   - Plain-English `Home` labels (`Available cash`, `Saved for goals`, `Set aside for bills`, `Still needed for bills`) and human date formatting; `Due this cycle` jumps directly to `Spending → Commitments`.
   - Day-grouped `Journal` (`Today`, `Yesterday`, `Thu, Dec 17`), visible notes, and collapsed `Edited` corrections with an audit history sheet.
   - First-launch account prompt updated to `Where is this money kept?` (pre-filled `Cash Wallet`, helper `e.g., Cash Wallet, GCash, BPI`).
   - `You` ordered top-to-bottom: `Identity Header` (inline edit icon + `Journaling since [Month Year]`) → `Your Money` (Accounts, Income Sources, `Budget Cycle` replacing `Payday Schedule`) → `Paper Theme` → `Backup & Recovery` → `App` (static 1-page `How Bádyet Works` guide + themed `About Bádyet` dialog with clipboard link `rosas.ph/badyet`).
