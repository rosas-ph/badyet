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
        expect(
          find.descendant(
            of: find.byKey(const Key('onboarding_adaptive_logo')),
            matching: find.byType(SvgPicture),
          ),
          findsOneWidget,
        );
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
  });
}
