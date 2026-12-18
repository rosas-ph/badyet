# Bádyet

Offline-first, privacy-first personal finance journal for Philippine Peso (PHP) cash flow, bills, debt, purposeful savings, and Safe-to-Spend—built with Flutter, Dart, and Drift/SQLite (`schemaVersion = 3`).

## Repository Layout

```text
badyet/
├── docs/
│   └── specs/                          # Approved v1 architecture, product, handoff, and QA specs
│       ├── Badyet_Domain_Architecture.docx
│       ├── Badyet_Engineering_Handoff.docx
│       ├── Badyet_Product_and_Journeys.docx
│       └── Badyet_QA_Acceptance_Matrix.docx
├── assets/                             # Scalable asset folders (register in pubspec.yaml once populated)
│   ├── README.md                       # Asset naming & pubspec.yaml registration conventions
│   ├── branding/                       # App logos, wordmarks, light/dark seals
│   ├── fonts/                          # Bundled typography families (.ttf / .otf)
│   ├── icons/                          # Custom UI icons and launcher source artwork
│   └── themes/                         # Optional paper textures and Pen & Paper theme assets
├── lib/
│   ├── main.dart                       # App entrypoint (MigrationRecoveryManager startup)
│   ├── domain/                         # Pure PHP int64 Money, LocalDate, recurrence, immutable records & errors
│   ├── engines/                        # 8 pure revision-tagged projection engines (replay, income, spending, debt, obligations, funding, diagnostics, Safe-to-Spend)
│   ├── application/                    # Typed commands, canonical SHA-256 idempotency, transactional orchestrator
│   ├── persistence/                    # Drift schema v3, additive migrations, append-only triggers, AES-256-GCM backup/restore, read-only recovery
│   └── presentation/
│       ├── state/                      # Single-revision BadyetAppState coordinator
│       ├── theme/                      # Plain-paper light/dark themes (extensible for future Pen & Paper themes)
│       ├── widgets/                    # Strict MoneyInputField, recovery/error banners, narrow-screen-safe primitives
│       └── screens/                    # Progressive first-earnings setup + 5 destinations (Home, Spending, Journal, Goals, You)
├── test/                               # Unit, DB acceptance, migration (1->2, 2->3), and widget integration suites
└── integration_test/                   # On-device Android release gate suite
```

## Theme & Asset Conventions

- **Specifications**: Authoritative product, domain, engineering, and QA acceptance contracts live in `docs/specs/`.
- **Assets**: Place branding, fonts, icons, and theme textures into their corresponding folders under `assets/` (see `assets/README.md`) and declare them in `pubspec.yaml` only when actual files are committed.
- **Themes**: Define visual tokens and `ThemeData` builders under `lib/presentation/theme/` (currently `badyet_theme.dart`) so future Pen & Paper variants can plug into `MaterialApp` cleanly without coupling to domain or engine code.

## Verification

```bash
flutter analyze
flutter test --reporter expanded
```
