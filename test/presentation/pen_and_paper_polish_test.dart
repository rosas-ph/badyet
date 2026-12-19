import 'package:badyet/application/application.dart';
import 'package:badyet/domain/domain.dart';
import 'package:badyet/main.dart';
import 'package:badyet/persistence/persistence.dart';
import 'package:badyet/presentation/screens/how_badyet_works_screen.dart';
import 'package:badyet/presentation/state/badyet_app_state.dart';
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

        // Human formatted dates & no (R) shorthand.
        expect(find.text('Dec 1 – 31'), findsOneWidget);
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
      'headers, section accent bars, compact solid buttons, date placement, and reduced font weights match design spec',
      (WidgetTester tester) async {
        final env = await createState(
          initialPaperStyle: BadyetPaperStyle.illustrationDark,
        );
        addTearDown(() async {
          await env.state.disposeDatabase();
          env.state.dispose();
        });

        // Set a preferred display name and configure a rhythm so Payday Cycle appears.
        env.state.setDisplayName('Maria');
        await env.state.submitCommand(
          ConfigureFinancialRhythmCommand(
            commandId: 'polish-rhythm-1',
            name: 'Cycle days 15 & 30',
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

        // Home header strictly stays 'Bádyet' (no greeting even with display name set).
        expect(find.text('Bádyet'), findsOneWidget);
        expect(find.textContaining('Hello'), findsNothing);

        // Period buttons are compact & content-hugging; date range sits BELOW them.
        final thisMonthRect =
            tester.getRect(find.byKey(const Key('home_window_this_month')));
        final paydayRect =
            tester.getRect(find.byKey(const Key('home_window_payday_cycle')));
        final homeDateRect =
            tester.getRect(find.byKey(const Key('home_window_label')));
        expect(thisMonthRect.top, closeTo(paydayRect.top, 0.5));
        expect(thisMonthRect.height, lessThanOrEqualTo(40.0));
        expect(thisMonthRect.width, lessThan(200.0));
        expect(homeDateRect.top, greaterThan(thisMonthRect.bottom - 1));

        // Selected chip uses solid opaque Functional Accent (#4CC38A) with dark text (#16181A).
        final selectedChipContainer = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byKey(const Key('home_window_this_month')),
            matching: find.byType(AnimatedContainer),
          ),
        );
        final selectedChipBox =
            selectedChipContainer.decoration! as BoxDecoration;
        expect(
          selectedChipBox.color,
          BadyetPaperTokens.illustrationDark.functionalAccent,
        );
        expect(selectedChipBox.color!.a, 1.0);

        final unselectedChipContainer = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byKey(const Key('home_window_payday_cycle')),
            matching: find.byType(AnimatedContainer),
          ),
        );
        final unselectedChipBox =
            unselectedChipContainer.decoration! as BoxDecoration;
        expect(
          unselectedChipBox.color,
          BadyetPaperTokens.illustrationDark.secondarySurface,
        );
        expect(unselectedChipBox.color!.a, 1.0);

        // Focal STS value uses w600 (reduced from w700) with tabular figures.
        final stsText =
            tester.widget<Text>(find.byKey(const Key('home_sts_value')));
        expect(stsText.style?.fontWeight, FontWeight.w600);
        expect(
          stsText.style?.fontFeatures,
          contains(const FontFeature.tabularFigures()),
        );

        // Section header vertical bar uses Functional Accent (not primaryInk).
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
        final barDecor = sectionBar.decoration! as BoxDecoration;
        expect(
          barDecor.color,
          BadyetPaperTokens.illustrationDark.functionalAccent,
        );

        // Spending: tab buttons are compact & date range sits BELOW them.
        await tester.tap(find.byKey(const Key('nav_dest_spending')));
        await tester.pumpAndSettle();

        final dailyTabRect =
            tester.getRect(find.byKey(const Key('spending_tab_daily_expenses')));
        final commitmentsTabRect =
            tester.getRect(find.byKey(const Key('spending_tab_commitments')));
        final spendingDateRect =
            tester.getRect(find.byKey(const Key('spending_window_label')));
        expect(dailyTabRect.top, closeTo(commitmentsTabRect.top, 0.5));
        expect(dailyTabRect.height, lessThanOrEqualTo(40.0));
        expect(spendingDateRect.top, greaterThan(dailyTabRect.bottom - 1));

        // You: restores 'You' top page title above user identity block.
        await tester.tap(find.byKey(const Key('nav_dest_you')));
        await tester.pumpAndSettle();

        final youTitleFinder = find.byKey(const Key('you_page_title'));
        expect(youTitleFinder, findsOneWidget);
        expect(tester.widget<Text>(youTitleFinder).data, 'You');
        final youTitleY = tester.getTopLeft(youTitleFinder).dy;
        final identityY = tester
            .getTopLeft(find.byKey(const Key('you_identity_header')))
            .dy;
        final yourMoneyY = tester
            .getTopLeft(find.byKey(const Key('you_your_money_section')))
            .dy;
        expect(youTitleY, lessThan(identityY));
        expect(identityY, lessThan(yourMoneyY));
        expect(find.text('Maria'), findsOneWidget);
      },
    );
  });
}
