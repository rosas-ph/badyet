import 'package:badyet/application/application.dart';
import 'package:badyet/domain/domain.dart';
import 'package:badyet/main.dart';
import 'package:badyet/persistence/persistence.dart';
import 'package:badyet/presentation/state/badyet_app_state.dart';
import 'package:badyet/presentation/widgets/date_formatting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // Saturday, Dec 19, 2026 in Asia/Manila (UTC+8).
  DateTime fixedClock() => DateTime.utc(2026, 12, 19, 2, 0, 0);

  Future<({BadyetDatabase db, BadyetAppState state})> createSeededState() async {
    final db = BadyetDatabase(openBadyetInMemoryExecutor());
    final state = BadyetAppState(
      handle: ManagedDatabaseHandle(
        database: db,
        accessMode: DatabaseAccessMode.readWrite,
      ),
      clock: fixedClock,
    );
    await state.submitCommand(
      OpenAccountCommand(
        commandId: 'rc3-open-bank',
        accountId: 'bank',
        name: 'BPI Savings',
        accountType: AccountType.bank,
        openingBalance: Money.parsePhp('10000.00'),
        effectiveLocalDate: LocalDate(2026, 12, 1),
        timezone: 'Asia/Manila',
      ),
    );
    return (db: db, state: state);
  }

  group('RC-3: Human Date Formatting', () {
    test('formats same-month, cross-month, due dates, and journal day headers cleanly', () {
      expect(
        BadyetDateFormatting.formatWindow(
          LocalDateWindow(
            startInclusive: LocalDate(2026, 12, 1),
            endInclusive: LocalDate(2026, 12, 31),
          ),
        ),
        'Dec 1 – 31',
      );
      expect(
        BadyetDateFormatting.formatWindow(
          LocalDateWindow(
            startInclusive: LocalDate(2026, 11, 15),
            endInclusive: LocalDate(2026, 12, 14),
          ),
        ),
        'Nov 15 – Dec 14',
      );
      expect(
        BadyetDateFormatting.formatDueDate(
          LocalDate(2026, 12, 19),
          referenceYear: 2026,
        ),
        'Due Dec 19',
      );

      final evalDate = LocalDate(2026, 12, 19);
      expect(
        BadyetDateFormatting.formatJournalDayHeader(
          LocalDate(2026, 12, 19),
          evalDate,
        ),
        'Today',
      );
      expect(
        BadyetDateFormatting.formatJournalDayHeader(
          LocalDate(2026, 12, 18),
          evalDate,
        ),
        'Yesterday',
      );
      expect(
        BadyetDateFormatting.formatJournalDayHeader(
          LocalDate(2026, 12, 17),
          evalDate,
        ),
        'Thu, Dec 17',
      );
      expect(
        BadyetDateFormatting.formatJournalDayHeader(
          LocalDate(2025, 12, 17),
          evalDate,
        ),
        'Wed, Dec 17, 2025',
      );
    });
  });

  group('RC-3: Bádyet (Home) Plain Copy, Human Dates & Due this cycle Jump', () {
    testWidgets('shows plain labels with zero (L)/(F)/(R)/(U), hides unconfigured Income, and jumps Due this cycle -> Spending Commitments', (
      WidgetTester tester,
    ) async {
      final env = await createSeededState();
      addTearDown(() async {
        await env.state.disposeDatabase();
        env.state.dispose();
      });

      await env.state.submitCommand(
        CreateObligationCommand(
          commandId: 'rc3-bill-internet',
          templateId: 'internet',
          name: 'Fiber Internet',
          amount: Money.parsePhp('1500.00'),
          schedule: RecurrenceSchedule(
            frequency: RecurrenceFrequency.oneTime,
            anchorDate: LocalDate(2026, 12, 19),
          ),
          timezone: 'Asia/Manila',
        ),
      );

      await tester.pumpWidget(BadyetApp(injectedState: env.state));
      await tester.pumpAndSettle();

      // Plain labels & human window date; zero spec codes.
      expect(find.text('Bádyet'), findsOneWidget);
      expect(find.text('Dec 1 – 31'), findsOneWidget);
      expect(find.text('Available cash'), findsOneWidget);
      expect(find.text('Saved for goals'), findsOneWidget);
      expect(find.text('Set aside for bills'), findsOneWidget);
      expect(find.text('Still needed for bills'), findsOneWidget);

      expect(find.textContaining('(L)'), findsNothing);
      expect(find.textContaining('(F)'), findsNothing);
      expect(find.textContaining('(R)'), findsNothing);
      expect(find.textContaining('(U)'), findsNothing);

      // Income section hidden when no sources exist and received income is ₱0.00.
      expect(find.byKey(const Key('home_income_card')), findsNothing);

      // Scroll to Due this cycle card -> verify human due date and tap jump.
      final dueCard = find.byKey(const Key('home_due_this_cycle_tap'));
      await tester.scrollUntilVisible(
        dueCard,
        200,
        scrollable: find.descendant(
          of: find.byKey(const Key('home_screen_list')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Due this cycle'), findsOneWidget);
      expect(find.textContaining('Due Dec 19'), findsOneWidget);

      await tester.tap(dueCard);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('spending_screen_list')), findsOneWidget);
      expect(env.state.spendingTabIndex, 1);
      expect(find.text('Commitments Overview'), findsOneWidget);
    });
  });

  group('RC-3: Journal Day Groups, Visible Notes & Clean Edited Audit Sheet', () {
    testWidgets('groups entries under Today/Yesterday/Thu, Dec 17, shows notes, collapses corrections to Edited, and opens original history on tap', (
      WidgetTester tester,
    ) async {
      final env = await createSeededState();
      addTearDown(() async {
        await env.state.disposeDatabase();
        env.state.dispose();
      });

      // Today (Dec 19): expense of ₱800 corrected to ₱80.
      final origRes = await env.state.submitCommand(
        RecordExpenseCommand(
          commandId: 'rc3-j-exp-today',
          eventId: 'ev-orig-800',
          accountId: 'bank',
          amount: Money.parsePhp('800.00'),
          effectiveLocalDate: LocalDate(2026, 12, 19),
          timezone: 'Asia/Manila',
          note: 'Coffee typo',
        ),
      );
      expect(origRes, isNotNull);

      final corrRes = await env.state.submitCommand(
        CorrectEventCommand(
          commandId: 'rc3-j-correct',
          targetEventId: 'ev-orig-800',
          replacementEventId: 'ev-repl-80',
          replacement: EventReplacement(
            amount: Money.parsePhp('80.00'),
            note: 'Coffee fixed',
          ),
        ),
      );
      expect(corrRes, isNotNull);

      // Yesterday (Dec 18).
      await env.state.submitCommand(
        RecordExpenseCommand(
          commandId: 'rc3-j-exp-yday',
          accountId: 'bank',
          amount: Money.parsePhp('250.00'),
          effectiveLocalDate: LocalDate(2026, 12, 18),
          timezone: 'Asia/Manila',
          note: 'Jeepney & snacks',
        ),
      );

      // Thu, Dec 17.
      await env.state.submitCommand(
        RecordIncomeCommand(
          commandId: 'rc3-j-inc-dec17',
          accountId: 'bank',
          amount: Money.parsePhp('1500.00'),
          effectiveLocalDate: LocalDate(2026, 12, 17),
          timezone: 'Asia/Manila',
          note: 'Side gig payout',
        ),
      );

      await tester.pumpWidget(BadyetApp(injectedState: env.state));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav_dest_journal')));
      await tester.pumpAndSettle();

      // Day headers present.
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Yesterday'), findsOneWidget);

      final journalScroll = find.descendant(
        of: find.byKey(const Key('journal_screen_list')),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Side gig payout'),
        200,
        scrollable: journalScroll,
      );
      expect(find.text('Thu, Dec 17'), findsOneWidget);
      expect(find.text('Side gig payout'), findsOneWidget);

      // Scroll back to top and verify Edited entry & collapsed original.
      await tester.scrollUntilVisible(
        find.byKey(const Key('journal_edited_tag_ev-repl-80')),
        -250,
        scrollable: journalScroll,
      );
      await tester.pumpAndSettle();

      expect(find.text('Edited'), findsOneWidget);
      expect(find.text('Coffee fixed'), findsOneWidget);
      expect(find.text('-₱80.00'), findsOneWidget);
      // Reversed original (-₱800.00) is collapsed off the main feed.
      expect(find.text('-₱800.00'), findsNothing);

      // Tap the Edited entry -> opens audit history sheet showing original -₱800.00 entry.
      await tester.tap(find.byKey(const Key('journal_entry_ev-repl-80')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('journal_audit_sheet')), findsOneWidget);
      expect(find.text('Entry History'), findsOneWidget);
      expect(find.text('-₱800.00'), findsOneWidget);
      expect(find.text('Coffee typo'), findsOneWidget);
    });
  });

  group('RC-3: Goals Plain Language, Account Helper & Overflow Menu', () {
    testWidgets('strips spec jargon, shows balance/allocated helper in Allocate, and houses Move Purpose & Reassign Account in overflow menu', (
      WidgetTester tester,
    ) async {
      final env = await createSeededState();
      addTearDown(() async {
        await env.state.disposeDatabase();
        env.state.dispose();
      });

      await env.state.submitCommand(
        OpenAccountCommand(
          commandId: 'rc3-open-cash',
          accountId: 'cash',
          name: 'Cash Wallet',
          accountType: AccountType.cash,
          openingBalance: Money.parsePhp('2000.00'),
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: 'Asia/Manila',
        ),
      );
      await env.state.submitCommand(
        CreateFundCommand(
          commandId: 'rc3-f1',
          fundId: 'ef',
          name: 'Emergency Fund',
        ),
      );
      await env.state.submitCommand(
        CreateFundCommand(
          commandId: 'rc3-f2',
          fundId: 'travel',
          name: 'Travel',
        ),
      );
      await env.state.submitCommand(
        AllocateFundingCommand(
          commandId: 'rc3-alloc-ef',
          fundId: 'ef',
          accountId: 'bank',
          amount: Money.parsePhp('2500.00'),
          effectiveLocalDate: LocalDate(2026, 12, 2),
          timezone: 'Asia/Manila',
        ),
      );

      await tester.pumpWidget(BadyetApp(injectedState: env.state));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav_dest_goals')));
      await tester.pumpAndSettle();

      // Zero spec jargon.
      expect(find.text('Saved in eligible accounts'), findsOneWidget);
      expect(find.textContaining('(F)'), findsNothing);
      expect(find.textContaining('Zero cash effect'), findsNothing);

      // + New Fund stays on canvas; Move Purpose & Reassign Account are inside overflow menu.
      expect(find.byKey(const Key('goals_new_fund_btn')), findsOneWidget);
      expect(find.text('Move Purpose'), findsNothing);
      expect(find.text('Reassign Account'), findsNothing);

      await tester.tap(find.byKey(const Key('goals_overflow_menu')));
      await tester.pumpAndSettle();
      expect(find.text('Move Purpose'), findsOneWidget);
      expect(find.text('Reassign Account'), findsOneWidget);

      // Dismiss popup menu.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // Open Allocate dialog and verify account balance & allocated helper line.
      await tester.ensureVisible(find.byKey(const Key('goals_allocate_ef')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('goals_allocate_ef')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('goals_account_balance_helper')),
        findsOneWidget,
      );
      expect(
        find.textContaining('Balance: ₱10,000.00 • In this goal: ₱2,500.00'),
        findsOneWidget,
      );
      expect(find.textContaining('Zero cash effect'), findsNothing);
    });
  });

  group('RC-3: You Polish, Restore Confirmation, How Bádyet works & About Bádyet', () {
    testWidgets('hides Read-Write/v3 when healthy, confirms Restore, opens How Bádyet works, and shows strict About Bádyet with zero taglines', (
      WidgetTester tester,
    ) async {
      final env = await createSeededState();
      addTearDown(() async {
        await env.state.disposeDatabase();
        env.state.dispose();
      });

      await env.state.submitCommand(
        ConfigureFinancialRhythmCommand(
          commandId: 'rc3-rhythm',
          name: 'Paydays 15 & 30',
          schedule: RecurrenceSchedule(
            frequency: RecurrenceFrequency.twiceMonthly,
            anchorDate: LocalDate(2026, 12, 15),
            nominalDay1: 15,
            nominalDay2: 30,
          ),
          timezone: 'Asia/Manila',
        ),
      );

      await tester.pumpWidget(BadyetApp(injectedState: env.state));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav_dest_you')));
      await tester.pumpAndSettle();

      final youScroll = find.descendant(
        of: find.byKey(const Key('you_screen_list')),
        matching: find.byType(Scrollable),
      );

      // Humanized Payday Schedule (no raw enum or "(rev N)").
      await tester.scrollUntilVisible(
        find.byKey(const Key('you_payday_schedule_summary')),
        200,
        scrollable: youScroll,
      );
      expect(find.text('Payday Schedule'), findsOneWidget);
      expect(
        find.text('Twice a month on days 15 and 30'),
        findsOneWidget,
      );

      // Scroll to Backup & Recovery + App section.
      await tester.scrollUntilVisible(
        find.byKey(const Key('you_about_badyet_btn')),
        200,
        scrollable: youScroll,
      );
      await tester.pumpAndSettle();

      // Healthy DB hides Read-Write and v3.
      expect(find.text('Read-Write'), findsNothing);
      expect(find.text('v3'), findsNothing);

      // Restore prompts confirmation before running.
      await tester.ensureVisible(find.byKey(const Key('you_restore_backup_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('you_restore_backup_btn')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('backup_path_field')),
        '/tmp/sample.enc.json',
      );
      await tester.enterText(
        find.byKey(const Key('backup_passphrase_field')),
        'secret',
      );
      await tester.tap(find.byKey(const Key('backup_restore_submit_btn')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('you_restore_confirm_dialog')),
        findsOneWidget,
      );
      expect(find.text('Replace local records?'), findsOneWidget);

      // Dismiss confirmation & restore dialog.
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('you_restore_confirm_dialog')),
          matching: find.text('Cancel'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // How Bádyet works sheet opens cleanly.
      await tester.ensureVisible(find.byKey(const Key('you_how_it_works_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('you_how_it_works_btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('how_badyet_works_sheet')), findsOneWidget);
      expect(find.text('Safe to Spend'), findsOneWidget);

      // Dismiss bottom sheet.
      Navigator.of(tester.element(find.byKey(const Key('how_badyet_works_sheet'))))
          .pop();
      await tester.pumpAndSettle();

      // About Bádyet displays strictly Bádyet, 1.0.1, rosas.ph/badyet, Close (zero taglines).
      await tester.ensureVisible(find.byKey(const Key('you_about_badyet_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('you_about_badyet_btn')));
      await tester.pumpAndSettle();

      final aboutDialog = find.byKey(const Key('about_badyet_dialog'));
      expect(aboutDialog, findsOneWidget);
      final dialogTexts = tester
          .widgetList<Text>(
            find.descendant(of: aboutDialog, matching: find.byType(Text)),
          )
          .map((t) => t.data)
          .toList();
      expect(dialogTexts, <String?>['Bádyet', '1.0.1', 'rosas.ph/badyet', 'Close']);
    });
  });

  group('RC-3: Narrow-Screen Legibility Across All 5 Polished Screens (320x640 @ 1.5x, AN-08)', () {
    testWidgets('all 5 screens render cleanly at 320x640 @ 1.5x with zero RenderFlex overflow', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final env = await createSeededState();
      addTearDown(() async {
        await env.state.disposeDatabase();
        env.state.dispose();
      });

      await env.state.seedStarterCategoriesIfEmpty();
      await env.state.submitCommand(
        RecordExpenseCommand(
          commandId: 'an08-rc3-exp',
          eventId: 'ev-an08-orig',
          accountId: 'bank',
          amount: Money.parsePhp('420.00'),
          effectiveLocalDate: LocalDate(2026, 12, 19),
          timezone: 'Asia/Manila',
          categoryId: 'cat_starter_food_groceries',
          note: 'Market vegetables',
        ),
      );
      await env.state.submitCommand(
        CorrectEventCommand(
          commandId: 'an08-rc3-corr',
          targetEventId: 'ev-an08-orig',
          replacement: EventReplacement(
            amount: Money.parsePhp('380.00'),
            note: 'Market vegetables (corrected)',
          ),
        ),
      );
      await env.state.submitCommand(
        CreateFundCommand(
          commandId: 'an08-rc3-f1',
          fundId: 'ef',
          name: 'Emergency Fund',
        ),
      );
      await env.state.submitCommand(
        CreateFundCommand(
          commandId: 'an08-rc3-f2',
          fundId: 'tr',
          name: 'Travel Fund',
        ),
      );

      final overflowErrors = <FlutterErrorDetails>[];
      final oldHandler = FlutterError.onError;
      FlutterError.onError = (FlutterErrorDetails details) {
        overflowErrors.add(details);
      };

      try {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(1.5),
            ),
            child: BadyetApp(injectedState: env.state),
          ),
        );
        await tester.pumpAndSettle();

        for (final keyName in const <String>[
          'nav_dest_home',
          'nav_dest_spending',
          'nav_dest_journal',
          'nav_dest_goals',
          'nav_dest_you',
        ]) {
          await tester.tap(find.byKey(Key(keyName)));
          await tester.pumpAndSettle();
        }
      } finally {
        FlutterError.onError = oldHandler;
      }

      expect(
        overflowErrors,
        isEmpty,
        reason: 'Unexpected RC-3 layout overflow at 320x640 @ 1.5x: '
            '${overflowErrors.map((e) => e.exceptionAsString()).join('; ')}',
      );
    });
  });
}
