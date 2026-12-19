import 'package:badyet/application/application.dart';
import 'package:badyet/domain/domain.dart';
import 'package:badyet/main.dart';
import 'package:badyet/persistence/persistence.dart';
import 'package:badyet/presentation/state/badyet_app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  DateTime fixedClock() => DateTime.utc(2027, 3, 15, 8, 0, 0);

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
        commandId: 'rc2-open-bank',
        accountId: 'bank',
        name: 'BPI Savings',
        accountType: AccountType.bank,
        openingBalance: Money.parsePhp('5000.00'),
        effectiveLocalDate: LocalDate(2027, 3, 1),
        timezone: 'Asia/Manila',
      ),
    );
    return (db: db, state: state);
  }

  group('RC-2: Spending Tab 1 & Tab 2 Isolation + Commitments Workflows', () {
    testWidgets('bill + debt in Commitments leave Daily Expenses at ₱0.00; Set aside and partial Pay work end-to-end', (
      WidgetTester tester,
    ) async {
      final env = await createSeededState();
      addTearDown(() async {
        await env.state.disposeDatabase();
        env.state.dispose();
      });

      await tester.pumpWidget(BadyetApp(injectedState: env.state));
      await tester.pumpAndSettle();

      // Programmatic jump from Home straight to Spending -> Commitments.
      env.state.navigateToSpendingCommitments();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('spending_screen_list')), findsOneWidget);
      expect(env.state.spendingTabIndex, 1);

      // Add a ₱2,400 Rent bill in Commitments.
      await tester.tap(find.byKey(const Key('commitments_add_bill_btn')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('bill_name_field')), 'Rent');
      await tester.enterText(
        find.byKey(const Key('bill_amount_field')),
        '2400.00',
      );
      await tester.tap(find.byKey(const Key('bill_save_button')));
      await tester.pumpAndSettle();

      // Add a ₱5,000 existing debt in Commitments.
      await tester.tap(find.byKey(const Key('commitments_add_debt_btn')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('debt_name_field')),
        'Bike Loan',
      );
      await tester.enterText(
        find.byKey(const Key('debt_principal_field')),
        '5000.00',
      );
      await tester.tap(find.byKey(const Key('debt_save_button')));
      await tester.pumpAndSettle();

      expect(env.state.bundle!.debt.totalOutstandingDebt.centavos, 500000);
      expect(find.text('Rent'), findsWidgets);

      // Switch to Tab 1 (Daily Expenses): unpaid bills & debt MUST NOT mix into expenditure.
      await tester.tap(find.byKey(const Key('spending_tab_daily_expenses')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const Key('spending_total_value'))).data,
        '₱0.00',
      );

      // Switch back to Tab 2 (Commitments): Set aside ₱1,000 for first Rent occurrence.
      await tester.tap(find.byKey(const Key('spending_tab_commitments')));
      await tester.pumpAndSettle();

      final firstOcc = env.state.bundle!.obligations.occurrencesById.values
          .reduce(
            (a, b) => a.dueLocalDate < b.dueLocalDate ? a : b,
          );

      final reserveBtn = find.byKey(
        Key('commitment_reserve_${firstOcc.occurrenceId}'),
      );
      await tester.ensureVisible(reserveBtn);
      await tester.pumpAndSettle();
      await tester.tap(reserveBtn);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('commitment_reserve_amount_field')),
        '1000.00',
      );
      await tester.tap(
        find.byKey(const Key('commitment_reserve_submit_button')),
      );
      await tester.pumpAndSettle();

      expect(
        env.state.bundle!.obligations
            .occurrenceOf(firstOcc.occurrenceId)
            .totalReserved
            .centavos,
        100000,
      );

      // Partially pay ₱1,000 toward Rent -> dialog shows bill name & pre-fills 2400.00.
      final payBtn = find.byKey(
        Key('commitment_pay_${firstOcc.occurrenceId}'),
      );
      await tester.ensureVisible(payBtn);
      await tester.pumpAndSettle();
      await tester.tap(payBtn);
      await tester.pumpAndSettle();

      expect(find.text('Pay Rent'), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(
              find.byKey(const Key('commitment_pay_amount_field')),
            )
            .controller!
            .text,
        '2400.00',
      );

      await tester.enterText(
        find.byKey(const Key('commitment_pay_amount_field')),
        '1000.00',
      );
      await tester.tap(find.byKey(const Key('commitment_pay_submit_button')));
      await tester.pumpAndSettle();

      final updatedOcc = env.state.bundle!.obligations
          .occurrenceOf(firstOcc.occurrenceId);
      expect(updatedOcc.unpaidAmount.centavos, 140000);
      expect(updatedOcc.totalReserved.centavos, 0);
      expect(env.state.bundle!.replay.balanceOf('bank').centavos, 400000);
    });
  });

  group('RC-2: 10 Starter Categories & Top-Right Categories Sheet', () {
    testWidgets('seedStarterCategoriesIfEmpty is idempotent (10 categories) and top-right sheet adds custom category', (
      WidgetTester tester,
    ) async {
      final env = await createSeededState();
      addTearDown(() async {
        await env.state.disposeDatabase();
        env.state.dispose();
      });

      // Seed twice -> strictly 10 deterministic categories, zero duplicates.
      await env.state.seedStarterCategoriesIfEmpty();
      await env.state.seedStarterCategoriesIfEmpty();

      final cats = env.state.bundle!.snapshot.spendingCategories;
      expect(cats.length, 10);
      expect(cats.where((c) => c.isEssential).length, 6);
      expect(cats.where((c) => !c.isEssential).length, 4);
      expect(
        cats.any((c) => c.name == 'Family Support (Padala)'),
        isTrue,
      );

      await tester.pumpWidget(BadyetApp(injectedState: env.state));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav_dest_spending')));
      await tester.pumpAndSettle();

      // Main Spending canvas no longer renders a bottom Spending Categories card.
      expect(find.text('Spending Categories'), findsNothing);

      // Open top-right Categories sheet and add a custom category.
      await tester.tap(find.byKey(const Key('spending_categories_btn')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('spending_categories_sheet')), findsOneWidget);
      expect(find.text('Food & Groceries'), findsOneWidget);
      expect(find.text('Dining Out'), findsOneWidget);

      await tester.tap(find.byKey(const Key('spending_add_category_btn')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('category_name_field')),
        'Pets',
      );
      await tester.tap(find.byKey(const Key('category_save_button')));
      await tester.pumpAndSettle();

      expect(env.state.bundle!.snapshot.spendingCategories.length, 11);
      expect(find.text('Pets'), findsOneWidget);
    });
  });

  group('RC-2: You IA Cleanup & Journal Reconcile Removal', () {
    testWidgets('You omits Commitments, guards Include in Safe-to-Spend, runs Balance check, lists Income Sources, and shows Journaling since', (
      WidgetTester tester,
    ) async {
      final env = await createSeededState();
      addTearDown(() async {
        await env.state.disposeDatabase();
        env.state.dispose();
      });

      await env.state.submitCommand(
        CreateIncomeSourceCommand(
          commandId: 'rc2-src-salary',
          name: 'Salary',
          expectedFrequency: 'monthly',
          expectedAmount: Money.parsePhp('35000.00'),
        ),
      );

      await tester.pumpWidget(BadyetApp(injectedState: env.state));
      await tester.pumpAndSettle();

      // Journal no longer shows standalone Reconcile button.
      await tester.tap(find.byKey(const Key('nav_dest_journal')));
      await tester.pumpAndSettle();
      expect(find.text('Reconcile'), findsNothing);

      // Navigate to You.
      await tester.tap(find.byKey(const Key('nav_dest_you')));
      await tester.pumpAndSettle();

      // Commitments card removed from You.
      expect(find.text('Commitments'), findsNothing);

      // Saved Income Sources listed cleanly.
      expect(find.text('Income Sources'), findsOneWidget);
      expect(find.text('Salary'), findsOneWidget);
      expect(find.text('₱35,000.00'), findsOneWidget);

      // Guarded Include in Safe-to-Spend switch requires confirmation.
      final switchFinder = find.byKey(const Key('you_eligibility_switch_bank'));
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('you_eligibility_confirm_dialog')),
        findsOneWidget,
      );
      // Cancel keeps account eligible.
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(env.state.bundle!.replay.accountsById['bank']!.isEligible, isTrue);

      // Confirm updates eligibility to excluded.
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('you_eligibility_confirm_btn')));
      await tester.pumpAndSettle();
      expect(
        env.state.bundle!.replay.accountsById['bank']!.isEligible,
        isFalse,
      );

      // Balance check is removed from You and lives on Bádyet (Home) bottom-left.
      expect(find.text('Balance check'), findsNothing);

      // Scroll to Personal -> verify Journaling since March 2027.
      await tester.scrollUntilVisible(
        find.byKey(const Key('you_journaling_since')),
        -200,
        scrollable: find.descendant(
          of: find.byKey(const Key('you_screen_list')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Journaling since March 2027'), findsOneWidget);

      // Balance check on Bádyet (Home) reconciles account cleanly via account selector.
      await tester.tap(find.byKey(const Key('nav_dest_home')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('home_balance_check_btn')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('reconcile_account_dropdown')),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const Key('reconcile_observed_field')),
        '4800.00',
      );
      await tester.tap(find.byKey(const Key('reconcile_submit_button')));
      await tester.pumpAndSettle();

      expect(env.state.bundle!.replay.balanceOf('bank').centavos, 480000);
      expect(env.state.bundle!.spending.totalExpenditure.centavos, 0);
    });
  });

  group('RC-2: Narrow-Screen Legibility (320x640 @ 1.5x, AN-08)', () {
    testWidgets('Spending (Daily Expenses & Commitments) and You render at 320x640 @ 1.5x with zero overflow', (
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
        CreateIncomeSourceCommand(
          commandId: 'an08-src',
          name: 'Freelance Retainer',
          expectedFrequency: 'monthly',
          expectedAmount: Money.parsePhp('25000.00'),
        ),
      );
      await env.state.submitCommand(
        CreateObligationCommand(
          commandId: 'an08-bill',
          name: 'Monthly Apartment Rent',
          amount: Money.parsePhp('8500.00'),
          schedule: RecurrenceSchedule(
            frequency: RecurrenceFrequency.monthly,
            anchorDate: LocalDate(2027, 3, 20),
            nominalDay1: 20,
          ),
          timezone: 'Asia/Manila',
        ),
      );
      await env.state.submitCommand(
        RecognizeOpeningDebtCommand(
          commandId: 'an08-debt',
          name: 'Laptop Installment',
          openingPrincipal: Money.parsePhp('15000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 1),
          timezone: 'Asia/Manila',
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

        // Spending -> Daily Expenses.
        await tester.tap(find.byKey(const Key('nav_dest_spending')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('spending_total_value')), findsOneWidget);

        // Spending -> Commitments (scroll through bills & debts at 320x640 @ 1.5x).
        await tester.tap(find.byKey(const Key('spending_tab_commitments')));
        await tester.pumpAndSettle();
        final spendingScroll = find.descendant(
          of: find.byKey(const Key('spending_screen_list')),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.text('Monthly Apartment Rent'),
          200,
          scrollable: spendingScroll,
        );
        expect(find.text('Monthly Apartment Rent'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Laptop Installment'),
          200,
          scrollable: spendingScroll,
        );
        expect(find.text('Laptop Installment'), findsOneWidget);

        // You.
        await tester.tap(find.byKey(const Key('nav_dest_you')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('you_screen_list')), findsOneWidget);
      } finally {
        FlutterError.onError = oldHandler;
      }

      expect(
        overflowErrors,
        isEmpty,
        reason: 'Unexpected RC-2 layout overflow at 320x640 @ 1.5x: '
            '${overflowErrors.map((e) => e.exceptionAsString()).join('; ')}',
      );
    });
  });
}
