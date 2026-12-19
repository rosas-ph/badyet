import 'package:badyet/application/application.dart';
import 'package:badyet/domain/domain.dart';
import 'package:badyet/main.dart';
import 'package:badyet/persistence/persistence.dart';
import 'package:badyet/presentation/screens/how_badyet_works_screen.dart';
import 'package:badyet/presentation/state/badyet_app_state.dart';
import 'package:badyet/presentation/state/debug_demo_seeder.dart';
import 'package:badyet/presentation/theme/badyet_paper_theme.dart';
import 'package:badyet/presentation/widgets/paper_canvas.dart';
import 'package:badyet/presentation/widgets/paper_components.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  DateTime fixedClock() => DateTime.utc(2026, 12, 19, 2, 0, 0);

  Future<({BadyetDatabase db, BadyetAppState state})> createState({
    bool seedAccount = true,
    BadyetPaperStyle initialPaperStyle = BadyetPaperStyle.yellowPad,
  }) async {
    final db = BadyetDatabase(openBadyetInMemoryExecutor());
    final state = BadyetAppState(
      handle: ManagedDatabaseHandle(
        database: db,
        accessMode: DatabaseAccessMode.readWrite,
      ),
      initialPaperStyle: initialPaperStyle,
      clock: fixedClock,
    );
    if (seedAccount) {
      await state.submitCommand(
        OpenAccountCommand(
          commandId: 'polish-open-bank',
          accountId: 'bank',
          name: 'BPI Savings',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('10000.00'),
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: 'Asia/Manila',
        ),
      );
    } else {
      await state.refresh();
    }
    return (db: db, state: state);
  }

  group('Pen & Paper Polish: Adaptive Logo Lockups', () {
    testWidgets(
      'adaptive logo renders on Onboarding (Start Your Bádyet) wrapped in PaperCanvas',
      (WidgetTester tester) async {
        final env = await createState(
          seedAccount: false,
          initialPaperStyle: BadyetPaperStyle.yellowPad,
        );
        addTearDown(() async {
          await env.state.disposeDatabase();
          env.state.dispose();
        });

        await tester.pumpWidget(BadyetApp(injectedState: env.state));
        await tester.pumpAndSettle();

        expect(find.byType(PaperCanvas), findsWidgets);
        expect(find.byKey(const Key('onboarding_adaptive_logo')), findsOneWidget);
        expect(find.text('Start Your Bádyet'), findsOneWidget);
        final onboardingSvg = tester.widget<SvgPicture>(
          find.descendant(
            of: find.byKey(const Key('onboarding_adaptive_logo')),
            matching: find.byType(SvgPicture),
          ),
        );
        expect(
          (onboardingSvg.bytesLoader as SvgAssetLoader).assetName,
          'assets/icons/badyet_in_app_logo.svg',
        );

        // Account type selector (Cash, Bank, E-Wallet) sits horizontally on one row, compact & opaque.
        final cashRect =
            tester.getRect(find.byKey(const Key('setup_account_type_cash')));
        final bankRect =
            tester.getRect(find.byKey(const Key('setup_account_type_bank')));
        final ewalletRect =
            tester.getRect(find.byKey(const Key('setup_account_type_ewallet')));
        expect(cashRect.top, closeTo(bankRect.top, 0.5));
        expect(bankRect.top, closeTo(ewalletRect.top, 0.5));
        expect(cashRect.left, lessThan(bankRect.left));
        expect(bankRect.left, lessThan(ewalletRect.left));
        expect(cashRect.height, lessThanOrEqualTo(40.0));
      },
    );

    testWidgets(
      'adaptive logo renders on About dialog (tinted & paper-colored) and NOT on Home header',
      (WidgetTester tester) async {
        final env = await createState(
          initialPaperStyle: BadyetPaperStyle.illustrationDark,
        );
        addTearDown(() async {
          await env.state.disposeDatabase();
          env.state.dispose();
        });

        await tester.pumpWidget(BadyetApp(injectedState: env.state));
        await tester.pumpAndSettle();

        // Home header has no logo; the only SvgPicture on Home is the bottom nav Home icon.
        expect(find.text('Bádyet'), findsOneWidget);
        expect(find.byType(SvgPicture), findsOneWidget);
        final navSvg = tester.widget<SvgPicture>(find.byType(SvgPicture));
        expect(
          (navSvg.bytesLoader as SvgAssetLoader).assetName,
          'assets/icons/badyet_nav_logo.svg',
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('home_screen_list')),
            matching: find.byType(BadyetAdaptiveLogo),
          ),
          findsNothing,
        );

        // Navigate to You -> About Bádyet dialog.
        await tester.tap(find.byKey(const Key('nav_dest_you')));
        await tester.pumpAndSettle();

        final youScroll = find.descendant(
          of: find.byKey(const Key('you_screen_list')),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.byKey(const Key('you_about_badyet_btn')),
          200,
          scrollable: youScroll,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('you_about_badyet_btn')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('about_badyet_dialog')), findsOneWidget);
        expect(find.byKey(const Key('about_adaptive_logo')), findsOneWidget);
        final aboutSvg = tester.widget<SvgPicture>(
          find.descendant(
            of: find.byKey(const Key('about_adaptive_logo')),
            matching: find.byType(SvgPicture),
          ),
        );
        expect(
          (aboutSvg.bytesLoader as SvgAssetLoader).assetName,
          'assets/icons/badyet_in_app_logo.svg',
        );

        final dialog = tester.widget<AlertDialog>(
          find.byKey(const Key('about_badyet_dialog')),
        );
        expect(
          dialog.backgroundColor,
          BadyetPaperTokens.illustrationDark.paperColor,
        );
      },
    );
  });

  group('Pen & Paper Polish: Theme-Aware Modals, Helper Wrapping & Clean Copy', () {
    testWidgets(
      'Add Bill dialog inherits paperColor, wraps helper text (helperMaxLines == 2), and Commitments omits (R) and raw ISO dates',
      (WidgetTester tester) async {
        final env = await createState(
          initialPaperStyle: BadyetPaperStyle.yellowPad,
        );
        addTearDown(() async {
          await env.state.disposeDatabase();
          env.state.dispose();
        });

        await env.state.submitCommand(
          CreateObligationCommand(
            commandId: 'polish-bill',
            name: 'Internet',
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

        env.state.navigateToSpendingCommitments();
        await tester.pumpAndSettle();

        // Commitments omits date range text, (R) shorthand, and raw ISO dates.
        expect(find.text('Dec 1 – 31'), findsNothing);
        expect(find.textContaining('2026-12-19'), findsNothing);
        expect(find.textContaining('(R)'), findsNothing);
        expect(find.text('Set aside for bills'), findsOneWidget);
        expect(find.textContaining('Due Dec 19'), findsOneWidget);

        // Open Add Bill / Commitment dialog and verify theme & helperMaxLines.
        await tester.tap(find.byKey(const Key('commitments_add_bill_btn')));
        await tester.pumpAndSettle();

        final billDialogFinder = find.byKey(const Key('add_bill_dialog'));
        expect(billDialogFinder, findsOneWidget);

        final dialogCtx = tester.element(billDialogFinder);
        expect(
          Theme.of(dialogCtx).dialogTheme.backgroundColor,
          BadyetPaperTokens.yellowPad.paperColor,
        );
        expect(
          find.text('Creates a commitment only; zero cash effect.'),
          findsOneWidget,
        );
        final amountField = tester.widget<TextField>(
          find.descendant(
            of: find.byKey(const Key('bill_amount_field')),
            matching: find.byType(TextField),
          ),
        );
        expect(amountField.decoration?.helperMaxLines, 2);
      },
    );
  });

  group('Pen & Paper Polish: Zero In-Page Dividers, Goals Progress Rule & Single Theme Checkmark', () {
    testWidgets(
      'screens omit in-page Divider widgets, Goals renders PaperProgressRule, and active theme row shows single checkmark',
      (WidgetTester tester) async {
        final env = await createState(
          initialPaperStyle: BadyetPaperStyle.graphPaper,
        );
        addTearDown(() async {
          await env.state.disposeDatabase();
          env.state.dispose();
        });

        await env.state.submitCommand(
          CreateFundCommand(
            commandId: 'polish-fund',
            fundId: 'ef',
            name: 'Emergency Fund',
          ),
        );
        await env.state.submitCommand(
          SetTargetCommand(
            commandId: 'polish-target',
            fundId: 'ef',
            targetAmount: Money.parsePhp('10000.00'),
          ),
        );
        await env.state.submitCommand(
          AllocateFundingCommand(
            commandId: 'polish-alloc',
            fundId: 'ef',
            accountId: 'bank',
            amount: Money.parsePhp('4000.00'),
            effectiveLocalDate: LocalDate(2026, 12, 2),
            timezone: 'Asia/Manila',
          ),
        );

        await tester.pumpWidget(BadyetApp(injectedState: env.state));
        await tester.pumpAndSettle();

        // Home: zero Dividers.
        expect(find.byType(Divider), findsNothing);

        // Spending: zero Dividers.
        await tester.tap(find.byKey(const Key('nav_dest_spending')));
        await tester.pumpAndSettle();
        expect(find.byType(Divider), findsNothing);

        // Goals: zero Dividers + PaperProgressRule rendered for targeted fund.
        await tester.tap(find.byKey(const Key('nav_dest_goals')));
        await tester.pumpAndSettle();
        expect(find.byType(Divider), findsNothing);
        expect(find.byKey(const Key('goals_progress_rule_ef')), findsOneWidget);

        // You: zero Dividers + single checkmark on active Graph Paper row.
        await tester.tap(find.byKey(const Key('nav_dest_you')));
        await tester.pumpAndSettle();
        expect(find.byType(Divider), findsNothing);

        final youScroll = find.descendant(
          of: find.byKey(const Key('you_screen_list')),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.byKey(const Key('paper_swatch_graph_paper')),
          200,
          scrollable: youScroll,
        );
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byKey(const Key('paper_swatch_graph_paper')),
            matching: find.byIcon(Icons.check),
          ),
          findsOneWidget,
        );

        // How Bádyet Works: zero Dividers + wrapped in PaperCanvas.
        await tester.scrollUntilVisible(
          find.byKey(const Key('you_how_it_works_btn')),
          200,
          scrollable: youScroll,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('you_how_it_works_btn')));
        await tester.pumpAndSettle();

        expect(find.byType(HowBadyetWorksScreen), findsOneWidget);
        expect(find.byType(Divider), findsNothing);
      },
    );
  });

  group('Pen & Paper Polish: Smooth Sliding Nav Accent & Narrow-Screen Safety (320x640 @ 1.5x)', () {
    testWidgets(
      'nav top accent glides smoothly across tabs on tap and swipe, and all 7 themes pass 320x640 @ 1.5x with zero overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final env = await createState(
          initialPaperStyle: BadyetPaperStyle.yellowPad,
        );
        addTearDown(() async {
          await env.state.disposeDatabase();
          env.state.dispose();
        });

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

          // Tap Journal (index 2) and verify intermediate smooth glide before settling.
          final startCenter = tester
              .getCenter(find.byKey(const Key('nav_top_accent_home')))
              .dx;
          await tester.tap(find.byKey(const Key('nav_dest_journal')));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 110));
          final midCenter = tester
              .getCenter(find.byKey(const Key('nav_top_accent_journal')))
              .dx;
          await tester.pumpAndSettle();
          final endCenter = tester
              .getCenter(find.byKey(const Key('nav_top_accent_journal')))
              .dx;

          expect(midCenter, greaterThan(startCenter));
          expect(midCenter, lessThan(endCenter));
          expect(
            endCenter,
            closeTo(
              tester.getCenter(find.byKey(const Key('nav_dest_journal'))).dx,
              0.5,
            ),
          );

          // Swipe right back to Spending (index 1) and verify accent aligns cleanly.
          await tester.fling(
            find.byKey(const Key('badyet_page_view')),
            const Offset(300, 0),
            1200,
          );
          await tester.pumpAndSettle();
          expect(
            tester
                .getCenter(find.byKey(const Key('nav_top_accent_spending')))
                .dx,
            closeTo(
              tester.getCenter(find.byKey(const Key('nav_dest_spending'))).dx,
              0.5,
            ),
          );

          // Cycle all 7 paper themes at 320x640 @ 1.5x with zero overflow.
          for (final style in BadyetPaperStyle.values) {
            await env.state.setPaperStyle(style);
            await tester.pumpAndSettle();
          }
        } finally {
          FlutterError.onError = oldHandler;
        }

        expect(
          overflowErrors,
          isEmpty,
          reason: 'Unexpected Pen & Paper layout overflow at 320x640 @ 1.5x: '
              '${overflowErrors.map((e) => e.exceptionAsString()).join('; ')}',
        );
      },
    );

    testWidgets(
      'bottom-left actions, accent bars, underline tabs, speed-dial FAB, and You refinements match design spec',
      (WidgetTester tester) async {
        final env = await createState(
          initialPaperStyle: BadyetPaperStyle.illustrationDark,
        );
        addTearDown(() async {
          await env.state.disposeDatabase();
          env.state.dispose();
        });

        env.state.setDisplayName('Maria');
        await env.state.submitCommand(
          OpenAccountCommand(
            commandId: 'polish-open-cash',
            accountId: 'cash',
            name: 'Cash Wallet',
            accountType: AccountType.cash,
            openingBalance: Money.parsePhp('2500.00'),
            effectiveLocalDate: LocalDate(2026, 12, 1),
            timezone: 'Asia/Manila',
          ),
        );

        await tester.pumpWidget(BadyetApp(injectedState: env.state));
        await tester.pumpAndSettle();

        // --- A. Bádyet (Home) ---
        expect(find.text('Bádyet'), findsOneWidget);
        expect(find.textContaining('Hello'), findsNothing);
        // Period filter buttons removed from Home.
        expect(find.text('This Month'), findsNothing);
        expect(find.text('Payday Cycle'), findsNothing);

        // Date range sits horizontally aligned to the right of 'Safe to Spend'.
        final stsLabelRect =
            tester.getRect(find.byKey(const Key('home_sts_label')));
        final homeDateRect =
            tester.getRect(find.byKey(const Key('home_window_label')));
        expect(homeDateRect.left, greaterThan(stsLabelRect.left));
        expect(
          (homeDateRect.center.dy - stsLabelRect.center.dy).abs(),
          lessThanOrEqualTo(6.0),
        );

        // Breakdown rows align flush left directly with the ₱ focal amount.
        final stsValueRect =
            tester.getRect(find.byKey(const Key('home_sts_value')));
        final liquidityLabelRect =
            tester.getRect(find.text('Available cash'));
        expect(liquidityLabelRect.left, closeTo(stsValueRect.left, 0.5));

        // Focal STS value uses w600 with tabular figures.
        final stsText =
            tester.widget<Text>(find.byKey(const Key('home_sts_value')));
        expect(stsText.style?.fontWeight, FontWeight.w600);
        expect(
          stsText.style?.fontFeatures,
          contains(const FontFeature.tabularFigures()),
        );

        // Section header vertical bar uses dedicated sectionBarColor (#E6A477),
        // distinct from actionButtonColor (#9ABBA9).
        final accountsHeader = find.ancestor(
          of: find.text('Accounts'),
          matching: find.byType(PaperSectionHeader),
        );
        final sectionBar = tester.widget<Container>(
          find
              .descendant(
                of: accountsHeader,
                matching: find.byType(Container),
              )
              .first,
        );
        expect(
          (sectionBar.decoration! as BoxDecoration).color,
          BadyetPaperTokens.illustrationDark.sectionBarColor,
        );
        expect(
          BadyetPaperTokens.illustrationDark.sectionBarColor,
          isNot(BadyetPaperTokens.illustrationDark.actionButtonColor),
        );

        // Bottom-left text-only 'Balance check' sits 24-28dp above bottom nav
        // and uses actionButtonColor (#9ABBA9).
        final navRect =
            tester.getRect(find.byKey(const Key('badyet_navigation_bar')));
        final balanceCheckFinder =
            find.byKey(const Key('home_balance_check_btn'));
        expect(balanceCheckFinder, findsOneWidget);
        expect(
          find.descendant(of: balanceCheckFinder, matching: find.byType(Icon)),
          findsNothing,
        );
        final balanceCheckInk = tester.widget<Ink>(
          find.descendant(of: balanceCheckFinder, matching: find.byType(Ink)),
        );
        expect(
          (balanceCheckInk.decoration! as BoxDecoration).color,
          BadyetPaperTokens.illustrationDark.actionButtonColor,
        );
        final balanceCheckRect = tester.getRect(balanceCheckFinder);
        expect(balanceCheckRect.left, closeTo(16.0, 1.0));
        expect(navRect.top - balanceCheckRect.bottom, inInclusiveRange(24, 28));

        // Tapping Balance check opens dialog with account selector defaulting to first account.
        await tester.tap(balanceCheckFinder);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('home_balance_check_dialog')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('reconcile_account_dropdown')),
          findsOneWidget,
        );
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        // --- B. Spending ---
        await tester.tap(find.byKey(const Key('nav_dest_spending')));
        await tester.pumpAndSettle();

        // Spending header category button uses vertical kebab icon (Icons.more_vert)
        // colored with tokens.actionButtonColor and 44x44 hit target.
        final categoriesBtnFinder =
            find.byKey(const Key('spending_categories_btn'));
        expect(categoriesBtnFinder, findsOneWidget);
        final kebabIcon = tester.widget<Icon>(
          find.descendant(of: categoriesBtnFinder, matching: find.byType(Icon)),
        );
        expect(kebabIcon.icon, Icons.more_vert);
        expect(
          kebabIcon.color,
          BadyetPaperTokens.illustrationDark.actionButtonColor,
        );
        final kebabSize = tester.getSize(categoriesBtnFinder);
        expect(kebabSize.width, greaterThanOrEqualTo(44.0));
        expect(kebabSize.height, greaterThanOrEqualTo(44.0));

        // Minimal underline-only tab bar (no PaperFilterChip boxes).
        expect(
          find.descendant(
            of: find.byKey(const Key('spending_tab_switcher')),
            matching: find.byType(PaperFilterChip),
          ),
          findsNothing,
        );
        final underline = tester.widget<Container>(
          find.byKey(const Key('spending_tab_underline')),
        );
        expect(
          underline.color,
          BadyetPaperTokens.illustrationDark.functionalAccent,
        );

        // Daily Expenses: date range right-aligned on 'Actual Expenditure', bottom-left text-only 'Log Spending'.
        final actualExpRect = tester.getRect(
          find.byKey(const Key('spending_actual_expenditure_label')),
        );
        final spendingDateRect =
            tester.getRect(find.byKey(const Key('spending_window_label')));
        expect(spendingDateRect.left, greaterThan(actualExpRect.left));
        expect(
          (spendingDateRect.center.dy - actualExpRect.center.dy).abs(),
          lessThanOrEqualTo(6.0),
        );
        final logSpendingFinder =
            find.byKey(const Key('spending_log_spending_btn'));
        expect(logSpendingFinder, findsOneWidget);
        expect(find.text('Log Spending'), findsOneWidget);
        expect(
          find.descendant(of: logSpendingFinder, matching: find.byType(Icon)),
          findsNothing,
        );
        expect(tester.getRect(logSpendingFinder).left, closeTo(16.0, 1.0));

        // Commitments: no date range text, exact bottom-left button order: Pay Bill, Add Bill, Add Debt (text-only).
        await tester.tap(find.byKey(const Key('spending_tab_commitments')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('spending_window_label')), findsNothing);
        expect(find.text('Dec 1 – 31'), findsNothing);

        final payBillFinder = find.byKey(const Key('commitments_pay_bill_btn'));
        final addBillFinder = find.byKey(const Key('commitments_add_bill_btn'));
        final addDebtFinder = find.byKey(const Key('commitments_add_debt_btn'));
        expect(payBillFinder, findsOneWidget);
        expect(addBillFinder, findsOneWidget);
        expect(addDebtFinder, findsOneWidget);
        for (final f in <Finder>[payBillFinder, addBillFinder, addDebtFinder]) {
          expect(
            find.descendant(of: f, matching: find.byType(Icon)),
            findsNothing,
          );
          final btnInk = tester.widget<Ink>(
            find.descendant(of: f, matching: find.byType(Ink)),
          );
          expect(
            (btnInk.decoration! as BoxDecoration).color,
            BadyetPaperTokens.illustrationDark.actionButtonColor,
          );
        }
        final payBillRect = tester.getRect(payBillFinder);
        final addBillRect = tester.getRect(addBillFinder);
        final addDebtRect = tester.getRect(addDebtFinder);
        expect(payBillRect.left, lessThan(addBillRect.left));
        expect(addBillRect.left, lessThan(addDebtRect.left));

        // --- C. Journal ---
        await tester.tap(find.byKey(const Key('nav_dest_journal')));
        await tester.pumpAndSettle();

        // Speed-dial starts collapsed (no top action buttons).
        expect(find.byKey(const Key('journal_speed_dial_fab')), findsOneWidget);
        expect(find.byKey(const Key('journal_add_expense_btn')), findsNothing);
        expect(find.byKey(const Key('journal_add_income_btn')), findsNothing);

        // Tap FAB -> expands upward revealing Expense, Income, Transfer, Borrow.
        final fabFinder = find.byKey(const Key('journal_speed_dial_fab'));
        final fabRect = tester.getRect(fabFinder);
        expect(fabRect.left, closeTo(16.0, 1.0));
        expect(fabRect.width, closeTo(48.0, 1.0));
        expect(fabRect.height, closeTo(48.0, 1.0));

        await tester.tap(fabFinder);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('journal_add_expense_btn')), findsOneWidget);
        expect(find.byKey(const Key('journal_add_income_btn')), findsOneWidget);
        expect(
          find.byKey(const Key('journal_add_transfer_btn')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('journal_add_borrow_btn')), findsOneWidget);
        expect(
          tester.getRect(find.byKey(const Key('journal_add_borrow_btn'))).bottom,
          lessThan(fabRect.top),
        );

        // Tap outside scrim dismisses speed-dial menu.
        await tester.tapAt(const Offset(300, 100));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('journal_add_expense_btn')), findsNothing);

        // --- D. Goals ---
        await tester.tap(find.byKey(const Key('nav_dest_goals')));
        await tester.pumpAndSettle();

        // 'Saved in eligible accounts' aligns flush left with 'Total saved'.
        expect(
          tester.getRect(find.text('Saved in eligible accounts')).left,
          closeTo(tester.getRect(find.text('Total saved')).left, 0.5),
        );
        // 'New Fund' sits at bottom left without leading '+' icon.
        final newFundFinder = find.byKey(const Key('goals_new_fund_btn'));
        expect(newFundFinder, findsOneWidget);
        expect(
          find.descendant(of: newFundFinder, matching: find.byType(Icon)),
          findsNothing,
        );
        expect(tester.getRect(newFundFinder).left, closeTo(16.0, 1.0));

        // --- E. You ---
        await tester.tap(find.byKey(const Key('nav_dest_you')));
        await tester.pumpAndSettle();

        final youTitleFinder = find.byKey(const Key('you_page_title'));
        expect(youTitleFinder, findsOneWidget);
        expect(tester.widget<Text>(youTitleFinder).data, 'You');
        expect(find.byKey(const Key('you_edit_name_btn')), findsNothing);
        expect(find.text('Balance check'), findsNothing);

        // Account balance sits below account name, with single right-aligned STS header.
        final accNameRect =
            tester.getRect(find.byKey(const Key('you_account_name_bank')));
        final accBalRect =
            tester.getRect(find.byKey(const Key('you_account_balance_bank')));
        final switchRect = tester
            .getRect(find.byKey(const Key('you_eligibility_switch_bank')));
        final stsHeaderRect =
            tester.getRect(find.byKey(const Key('you_sts_column_header')));
        expect(accBalRect.top, greaterThan(accNameRect.top));
        expect(find.text('Include in Safe-to-Spend'), findsOneWidget);
        expect(switchRect.right, closeTo(stsHeaderRect.right, 12.0));

        // Paper Theme rows have no outer border.
        final youScroll = find.descendant(
          of: find.byKey(const Key('you_screen_list')),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.byKey(const Key('paper_swatch_illustration_dark')),
          200,
          scrollable: youScroll,
        );
        await tester.pumpAndSettle();
        final themeRowContainer = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byKey(const Key('paper_swatch_illustration_dark')),
            matching: find.byType(AnimatedContainer),
          ),
        );
        expect(
          (themeRowContainer.decoration! as BoxDecoration).border,
          isNull,
        );
      },
    );

    testWidgets(
      'bottom-left actions hide immediately during horizontal swipes, reveal smoothly once settled, and auto-collapse Journal speed-dial',
      (WidgetTester tester) async {
        final env = await createState(
          initialPaperStyle: BadyetPaperStyle.illustrationWhite,
        );
        addTearDown(() async {
          await env.state.disposeDatabase();
          env.state.dispose();
        });

        await tester.pumpWidget(BadyetApp(injectedState: env.state));
        await tester.pumpAndSettle();

        // Initially settled on Home: bottom-left action overlay is visible.
        expect(
          tester
              .widget<PaperBottomActionOverlay>(
                find.byKey(const Key('home_bottom_actions_overlay')),
              )
              .visible,
          isTrue,
        );

        // Begin a horizontal drag from Home toward Spending without releasing yet.
        final pageViewRect =
            tester.getRect(find.byKey(const Key('badyet_page_view')));
        final drag = await tester.startGesture(
          Offset(pageViewRect.right - 40, pageViewRect.center.dy),
        );
        // Exceed touch slop, then drag partway (~220px) into the transition.
        await drag.moveBy(const Offset(-40, 0));
        await tester.pump();
        await drag.moveBy(const Offset(-220, 0));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        // While swiping, bottom-left overlays sink down (Offset(0, 0.35), 170ms,
        // easeInOutCubic) & fade out with IgnorePointer active.
        final homeOverlayMidSwipe = tester.widget<PaperBottomActionOverlay>(
          find.byKey(const Key('home_bottom_actions_overlay')),
        );
        expect(homeOverlayMidSwipe.visible, isFalse);
        final homeSlideMidSwipe = tester.widget<AnimatedSlide>(
          find.descendant(
            of: find.byKey(const Key('home_bottom_actions_overlay')),
            matching: find.byType(AnimatedSlide),
          ),
        );
        expect(homeSlideMidSwipe.offset, const Offset(0, 0.35));
        expect(homeSlideMidSwipe.duration, const Duration(milliseconds: 170));
        expect(homeSlideMidSwipe.curve, Curves.easeInOutCubic);
        final homeOpacityMidSwipe = tester.widget<AnimatedOpacity>(
          find.descendant(
            of: find.byKey(const Key('home_bottom_actions_overlay')),
            matching: find.byType(AnimatedOpacity),
          ),
        );
        expect(homeOpacityMidSwipe.opacity, 0.0);
        final homeIgnoreMidSwipe = tester.widget<IgnorePointer>(
          find
              .descendant(
                of: find.byKey(const Key('home_bottom_actions_overlay')),
                matching: find.byType(IgnorePointer),
              )
              .first,
        );
        expect(homeIgnoreMidSwipe.ignoring, isTrue);

        if (find
            .byKey(const Key('spending_bottom_actions_overlay'))
            .evaluate()
            .isNotEmpty) {
          expect(
            tester
                .widget<PaperBottomActionOverlay>(
                  find.byKey(const Key('spending_bottom_actions_overlay')),
                )
                .visible,
            isFalse,
          );
        }

        // Complete the swipe past 50% (> 400px) to Spending and settle.
        await drag.moveBy(const Offset(-320, 0));
        await tester.pump();
        await drag.up();
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('spending_screen_list')), findsOneWidget);
        expect(
          tester
              .widget<PaperBottomActionOverlay>(
                find.byKey(const Key('spending_bottom_actions_overlay')),
              )
              .visible,
          isTrue,
        );

        // Navigate to Journal and open speed-dial menu.
        await tester.tap(find.byKey(const Key('nav_dest_journal')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('journal_speed_dial_fab')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('journal_add_expense_btn')), findsOneWidget);

        // Swipe away from Journal to Goals -> speed-dial auto-collapses and Goals reveals.
        await tester.fling(
          find.byKey(const Key('badyet_page_view')),
          const Offset(-400, 0),
          1200,
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('goals_screen_list')), findsOneWidget);
        expect(
          tester
              .widget<PaperBottomActionOverlay>(
                find.byKey(const Key('goals_bottom_actions_overlay')),
              )
              .visible,
          isTrue,
        );

        // Swipe back to Journal -> speed-dial remains collapsed while FAB is visible.
        await tester.fling(
          find.byKey(const Key('badyet_page_view')),
          const Offset(400, 0),
          1200,
        );
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<PaperBottomActionOverlay>(
                find.byKey(const Key('journal_bottom_actions_overlay')),
              )
              .visible,
          isTrue,
        );
        expect(find.byKey(const Key('journal_add_expense_btn')), findsNothing);
      },
    );

    testWidgets(
      'DebugDemoSeeder stays off by default, seeds reconciled realistic PHP data when invoked, and renders all 5 screens overflow-free at 320x640 @ 1.5x',
      (WidgetTester tester) async {
        // Guardrail: never enabled by default during automated tests.
        expect(DebugDemoSeeder.isEnabledFromEnvironment, isFalse);

        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final env = await createState(
          seedAccount: false,
          initialPaperStyle: BadyetPaperStyle.illustrationWhite,
        );
        addTearDown(() async {
          await env.state.disposeDatabase();
          env.state.dispose();
        });

        // First call seeds empty DB through real LedgerCommandService commands.
        expect(await DebugDemoSeeder.seedIfEmpty(env.state), isTrue);
        // Second call is a strict no-op when accounts already exist.
        expect(await DebugDemoSeeder.seedIfEmpty(env.state), isFalse);

        final bundle = env.state.bundle!;
        expect(env.state.displayName, 'John');
        expect(bundle.replay.balanceOf('demo_acc_bpi').centavos, 2105000);
        expect(bundle.replay.balanceOf('demo_acc_gcash').centavos, 552100);
        expect(bundle.replay.balanceOf('demo_acc_cash').centavos, 135000);
        expect(bundle.safeToSpend.eligibleLiquidity.centavos, 2792100);
        expect(bundle.safeToSpend.eligibleFundClaims.centavos, 950000);
        expect(
          bundle.safeToSpend.eligibleObligationReservations.centavos,
          600000,
        );
        expect(bundle.safeToSpend.uncoveredDueObligations.centavos, 580000);
        expect(bundle.safeToSpend.safeToSpend.centavos, 662100);
        expect(bundle.debt.totalOutstandingDebt.centavos, 700000);
        expect(
          bundle.obligations.occurrenceOf('demo_occ_rent').status,
          ObligationStatus.unpaid,
        );
        expect(
          bundle.obligations.occurrenceOf('demo_occ_rent').totalReserved.centavos,
          600000,
        );
        expect(
          bundle.obligations.occurrenceOf('demo_occ_meralco').status,
          ObligationStatus.partial,
        );
        expect(
          bundle.obligations.occurrenceOf('demo_occ_internet').status,
          ObligationStatus.settled,
        );
        expect(
          bundle.funding.fundOf('demo_fund_emergency').totalAllocated.centavos,
          700000,
        );
        expect(
          bundle.funding.fundOf('demo_fund_travel').totalAllocated.centavos,
          250000,
        );
        expect(
          bundle.funding.fundOf('demo_fund_medical').totalAllocated.centavos,
          0,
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

          // Home renders populated Safe to Spend.
          expect(find.text('₱6,621.00'), findsOneWidget);

          // Spending -> Daily Expenses & Commitments.
          await tester.tap(find.byKey(const Key('nav_dest_spending')));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('spending_total_value')), findsOneWidget);
          await tester.tap(find.byKey(const Key('spending_tab_commitments')));
          await tester.pumpAndSettle();
          expect(find.text('Commitments Overview'), findsOneWidget);

          // Journal renders populated feed + Edited tag from corrected entry.
          await tester.tap(find.byKey(const Key('nav_dest_journal')));
          await tester.pumpAndSettle();
          expect(find.text('Edited'), findsOneWidget);

          // Goals renders populated funds.
          await tester.tap(find.byKey(const Key('nav_dest_goals')));
          await tester.pumpAndSettle();
          await tester.scrollUntilVisible(
            find.text('Emergency Fund'),
            200,
            scrollable: find.descendant(
              of: find.byKey(const Key('goals_screen_list')),
              matching: find.byType(Scrollable),
            ),
          );
          expect(find.text('Emergency Fund'), findsOneWidget);

          // You renders 'John' & accounts.
          await tester.tap(find.byKey(const Key('nav_dest_you')));
          await tester.pumpAndSettle();
          expect(find.text('John'), findsOneWidget);
          expect(find.text('BPI Savings'), findsOneWidget);
        } finally {
          FlutterError.onError = oldHandler;
        }

        expect(
          overflowErrors,
          isEmpty,
          reason: 'Unexpected overflow with seeded demo data at 320x640 @ 1.5x: '
              '${overflowErrors.map((e) => e.exceptionAsString()).join('; ')}',
        );
      },
    );
  });
}
