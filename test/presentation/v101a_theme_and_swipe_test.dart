import 'dart:io';

import 'package:badyet/application/application.dart';
import 'package:badyet/domain/domain.dart';
import 'package:badyet/main.dart';
import 'package:badyet/persistence/persistence.dart';
import 'package:badyet/presentation/screens/badyet_shell.dart';
import 'package:badyet/presentation/state/badyet_app_state.dart';
import 'package:badyet/presentation/theme/badyet_paper_theme.dart';
import 'package:badyet/presentation/theme/badyet_theme.dart';
import 'package:badyet/presentation/widgets/paper_canvas.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

void main() {
  DateTime fixedClock() => DateTime.utc(2027, 3, 15, 8, 0, 0);

  Future<({BadyetDatabase db, BadyetAppState state})> createSeededAppState({
    String? uiPrefsPath,
    BadyetPaperStyle initialPaperStyle = BadyetPaperStyle.illustrationWhite,
  }) async {
    final db = BadyetDatabase(openBadyetInMemoryExecutor());
    final state = BadyetAppState(
      handle: ManagedDatabaseHandle(
        database: db,
        accessMode: DatabaseAccessMode.readWrite,
      ),
      uiPrefsPath: uiPrefsPath,
      initialPaperStyle: initialPaperStyle,
      clock: fixedClock,
    );
    await state.submitCommand(
      OpenAccountCommand(
        commandId: 'v101a-open-bank',
        accountId: 'bank',
        name: 'Main Bank',
        accountType: AccountType.bank,
        openingBalance: Money.parsePhp('8500.00'),
        effectiveLocalDate: LocalDate(2027, 3, 1),
        timezone: 'Asia/Manila',
      ),
    );
    return (db: db, state: state);
  }

  group('v1.0.1-A: Pen & Paper Theme Foundation', () {
    testWidgets(
      'all 7 BadyetPaperStyle presets resolve valid tokens and render in PaperCanvas',
      (WidgetTester tester) async {
        final expectedHexByStyle = <BadyetPaperStyle,
            ({
          int paper,
          int secondarySurface,
          int sectionBarColor,
          int actionButtonColor,
          int onActionButtonColor,
          int ink,
          Brightness brightness,
          bool hasMargin,
        })>{
          BadyetPaperStyle.illustrationWhite: (
            paper: 0xFFFBFBFA,
            secondarySurface: 0xFFF3F3F0,
            sectionBarColor: 0xFF343C46,
            actionButtonColor: 0xFF386A83,
            onActionButtonColor: 0xFFFFFFFF,
            ink: 0xFF1A1A1A,
            brightness: Brightness.light,
            hasMargin: false,
          ),
          BadyetPaperStyle.illustrationDark: (
            paper: 0xFF161618,
            secondarySurface: 0xFF202327,
            sectionBarColor: 0xFFE6A477,
            actionButtonColor: 0xFF9ABBA9,
            onActionButtonColor: 0xFF16181A,
            ink: 0xFFF5F6F8,
            brightness: Brightness.dark,
            hasMargin: false,
          ),
          BadyetPaperStyle.yellowPad: (
            paper: 0xFFFFF5B8,
            secondarySurface: 0xFFF7EC94,
            sectionBarColor: 0xFF1640A0,
            actionButtonColor: 0xFF76513D,
            onActionButtonColor: 0xFFFFFFFF,
            ink: 0xFF122876,
            brightness: Brightness.light,
            hasMargin: true,
          ),
          BadyetPaperStyle.graphPaper: (
            paper: 0xFFF0F8F5,
            secondarySurface: 0xFFE8F2F2,
            sectionBarColor: 0xFF276B78,
            actionButtonColor: 0xFF485F92,
            onActionButtonColor: 0xFFFFFFFF,
            ink: 0xFF1A2530,
            brightness: Brightness.light,
            hasMargin: false,
          ),
          BadyetPaperStyle.stickyPink: (
            paper: 0xFFFFD6E0,
            secondarySurface: 0xFFF7CFD9,
            sectionBarColor: 0xFFA13759,
            actionButtonColor: 0xFF66518A,
            onActionButtonColor: 0xFFFFFFFF,
            ink: 0xFF2E1528,
            brightness: Brightness.light,
            hasMargin: true,
          ),
          BadyetPaperStyle.stickyMint: (
            paper: 0xFFD2F2E2,
            secondarySurface: 0xFFCBE8DA,
            sectionBarColor: 0xFF25694F,
            actionButtonColor: 0xFF3D668E,
            onActionButtonColor: 0xFFFFFFFF,
            ink: 0xFF0C3A2F,
            brightness: Brightness.light,
            hasMargin: true,
          ),
          BadyetPaperStyle.stickyLavender: (
            paper: 0xFFE6DDF2,
            secondarySurface: 0xFFDDD2F2,
            sectionBarColor: 0xFF62439B,
            actionButtonColor: 0xFF92516E,
            onActionButtonColor: 0xFFFFFFFF,
            ink: 0xFF251648,
            brightness: Brightness.light,
            hasMargin: true,
          ),
        };

        double contrastRatio(Color fg, Color bg) {
          final l1 = fg.computeLuminance();
          final l2 = bg.computeLuminance();
          final lighter = l1 > l2 ? l1 : l2;
          final darker = l1 > l2 ? l2 : l1;
          return (lighter + 0.05) / (darker + 0.05);
        }

        expect(BadyetPaperStyle.values.length, 7);

        for (final style in BadyetPaperStyle.values) {
          final tokens = BadyetPaperTokens.fromStyle(style);
          final expected = expectedHexByStyle[style]!;

          expect(tokens.style, style);
          expect(tokens.paperColor, Color(expected.paper));
          expect(tokens.secondarySurface, Color(expected.secondarySurface));
          expect(tokens.sectionBarColor, Color(expected.sectionBarColor));
          expect(tokens.actionButtonColor, Color(expected.actionButtonColor));
          expect(
            tokens.onActionButtonColor,
            Color(expected.onActionButtonColor),
          );
          expect(tokens.primaryInk, Color(expected.ink));
          expect(tokens.brightness, expected.brightness);
          expect(tokens.marginColor != null, expected.hasMargin);

          // Solid 100% opaque button fills & WCAG AA (≥ 4.5:1) contrast on all 7 themes.
          expect(tokens.sectionBarColor.a, 1.0);
          expect(tokens.actionButtonColor.a, 1.0);
          expect(tokens.secondarySurface.a, 1.0);
          expect(
            contrastRatio(tokens.onActionButtonColor, tokens.actionButtonColor),
            greaterThanOrEqualTo(4.5),
            reason:
                '${style.displayName} Action Button contrast must be >= 4.5:1',
          );
          expect(
            contrastRatio(tokens.secondaryInk, tokens.secondarySurface),
            greaterThanOrEqualTo(4.5),
            reason:
                '${style.displayName} Secondary Surface contrast must be >= 4.5:1',
          );

          final overlay = tokens.systemUiOverlayStyle;
          expect(overlay.statusBarColor, Colors.transparent);
          expect(
            overlay.statusBarIconBrightness,
            expected.brightness == Brightness.dark
                ? Brightness.light
                : Brightness.dark,
          );

          await tester.pumpWidget(
            MaterialApp(
              theme: BadyetTheme.fromTokens(tokens),
              home: PaperCanvas(
                child: Scaffold(
                  body: Center(child: Text(style.displayName)),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            find.byKey(ValueKey<String>('paper_canvas_${style.storageKey}')),
            findsOneWidget,
          );
          expect(find.text(style.displayName), findsOneWidget);
        }
      },
    );

    testWidgets(
      'switching BadyetAppState.setPaperStyle dynamically updates Theme extension',
      (WidgetTester tester) async {
        final env = await createSeededAppState();
        addTearDown(() async {
          await env.state.disposeDatabase();
          env.state.dispose();
        });

        await tester.pumpWidget(BadyetApp(injectedState: env.state));
        await tester.pumpAndSettle();

        BuildContext shellContext() =>
            tester.element(find.byKey(const Key('badyet_navigation_bar')));

        expect(
          Theme.of(shellContext()).extension<BadyetPaperTokens>()?.style,
          BadyetPaperStyle.illustrationWhite,
        );

        await env.state.setPaperStyle(BadyetPaperStyle.yellowPad);
        await tester.pumpAndSettle();

        final yellowTokens =
            Theme.of(shellContext()).extension<BadyetPaperTokens>();
        expect(yellowTokens, isNotNull);
        expect(yellowTokens!.style, BadyetPaperStyle.yellowPad);
        expect(yellowTokens.paperColor, const Color(0xFFFFF5B8));
        expect(yellowTokens.primaryInk, const Color(0xFF122876));

        await env.state.setPaperStyle(BadyetPaperStyle.illustrationDark);
        await tester.pumpAndSettle();

        final darkTokens =
            Theme.of(shellContext()).extension<BadyetPaperTokens>();
        expect(darkTokens!.style, BadyetPaperStyle.illustrationDark);
        expect(darkTokens.brightness, Brightness.dark);
      },
    );

    test(
      'setPaperStyle persists selection to local ui_prefs.json and reloads cleanly',
      () async {
        final tempDir =
            await Directory.systemTemp.createTemp('badyet_v101a_prefs_');
        addTearDown(() async {
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });
        final prefsPath = p.join(tempDir.path, 'ui_prefs.json');

        final env1 = await createSeededAppState(uiPrefsPath: prefsPath);
        addTearDown(() async {
          await env1.state.disposeDatabase();
          env1.state.dispose();
        });

        await env1.state.setPaperStyle(BadyetPaperStyle.graphPaper);
        expect(await File(prefsPath).exists(), isTrue);

        final env2 = await createSeededAppState(uiPrefsPath: prefsPath);
        addTearDown(() async {
          await env2.state.disposeDatabase();
          env2.state.dispose();
        });

        expect(env2.state.paperStyle, BadyetPaperStyle.illustrationWhite);
        await env2.state.loadUiPreferences();
        expect(env2.state.paperStyle, BadyetPaperStyle.graphPaper);
      },
    );
  });

  group('v1.0.1-A: Bidirectional Swipe & Tab Navigation Shell', () {
    testWidgets(
      'horizontal swipe transitions Home -> Spending -> Journal and syncs Top-Accent bottom nav bar',
      (WidgetTester tester) async {
        final env = await createSeededAppState();
        addTearDown(() async {
          await env.state.disposeDatabase();
          env.state.dispose();
        });

        await tester.pumpWidget(BadyetApp(injectedState: env.state));
        await tester.pumpAndSettle();

        int currentNavIndex() => tester
            .widget<BadyetBottomNavBar>(
              find.byKey(const Key('badyet_navigation_bar')),
            )
            .selectedIndex;

        expect(currentNavIndex(), 0);
        expect(find.byKey(const Key('nav_top_accent_home')), findsOneWidget);
        expect(find.byKey(const Key('home_sts_value')), findsOneWidget);

        // Swipe left: Home (0) -> Spending (1).
        await tester.fling(
          find.byKey(const Key('badyet_page_view')),
          const Offset(-400, 0),
          1200,
        );
        await tester.pumpAndSettle();

        expect(currentNavIndex(), 1);
        expect(find.byKey(const Key('nav_top_accent_spending')), findsOneWidget);
        expect(find.byKey(const Key('nav_top_accent_home')), findsNothing);
        expect(find.byKey(const Key('spending_screen_list')), findsOneWidget);

        // Swipe left again: Spending (1) -> Journal (2).
        await tester.fling(
          find.byKey(const Key('badyet_page_view')),
          const Offset(-400, 0),
          1200,
        );
        await tester.pumpAndSettle();

        expect(currentNavIndex(), 2);
        expect(find.byKey(const Key('nav_top_accent_journal')), findsOneWidget);
        expect(
          find.byKey(const Key('journal_speed_dial_fab')),
          findsOneWidget,
        );

        // Swipe right: Journal (2) -> Spending (1).
        await tester.fling(
          find.byKey(const Key('badyet_page_view')),
          const Offset(400, 0),
          1200,
        );
        await tester.pumpAndSettle();

        expect(currentNavIndex(), 1);
        expect(find.byKey(const Key('nav_top_accent_spending')), findsOneWidget);
        expect(find.byKey(const Key('spending_screen_list')), findsOneWidget);
      },
    );

    testWidgets(
      'Top-Accent bottom nav bar matches 56dp height, flush 34x2.5 top accent, tooltips, and tab sync',
      (WidgetTester tester) async {
        final env = await createSeededAppState();
        addTearDown(() async {
          await env.state.disposeDatabase();
          env.state.dispose();
        });

        await tester.pumpWidget(BadyetApp(injectedState: env.state));
        await tester.pumpAndSettle();

        Future<void> tapTab(String keyName) async {
          await tester.tap(find.byKey(Key(keyName)));
          await tester.pumpAndSettle();
        }

        // Verify Top-Accent bar geometry and accessibility tooltips.
        expect(BadyetBottomNavBar.barHeight, 56.0);
        final homeSlotRect = tester.getRect(find.byKey(const Key('nav_dest_home')));
        final accentRect =
            tester.getRect(find.byKey(const Key('nav_top_accent_home')));
        expect(homeSlotRect.height, 56.0);
        expect(accentRect.width, 34.0);
        expect(accentRect.height, 2.5);
        expect(accentRect.top, closeTo(homeSlotRect.top, 0.5));
        expect(accentRect.center.dx, closeTo(homeSlotRect.center.dx, 0.5));

        final accentContainer = tester.widget<Container>(
          find.byKey(const Key('nav_top_accent_home')),
        );
        final accentDecor = accentContainer.decoration! as BoxDecoration;
        expect(accentDecor.borderRadius, BorderRadius.circular(1.5));

        for (final label in const <String>[
          'Home',
          'Spending',
          'Journal',
          'Goals',
          'You',
        ]) {
          expect(find.byTooltip(label), findsOneWidget);
        }

        expect(find.byType(SvgPicture), findsOneWidget);
        expect(find.text('Bádyet'), findsOneWidget);
        expect(find.textContaining('Rev #'), findsNothing);

        int currentNavIndex() => tester
            .widget<BadyetBottomNavBar>(
              find.byKey(const Key('badyet_navigation_bar')),
            )
            .selectedIndex;

        await tapTab('nav_dest_goals');
        expect(currentNavIndex(), 3);
        expect(find.byKey(const Key('nav_top_accent_goals')), findsOneWidget);
        expect(find.byKey(const Key('goals_screen_list')), findsOneWidget);

        await tapTab('nav_dest_you');
        expect(currentNavIndex(), 4);
        expect(find.byKey(const Key('nav_top_accent_you')), findsOneWidget);
        expect(find.byKey(const Key('you_screen_list')), findsOneWidget);

        await tapTab('nav_dest_home');
        expect(currentNavIndex(), 0);
        expect(find.byKey(const Key('nav_top_accent_home')), findsOneWidget);
        expect(find.byKey(const Key('home_sts_value')), findsOneWidget);
      },
    );
  });

  group('v1.0.1-A: Narrow-Screen (320x640 @ 1.5x) Across All 7 Themes', () {
    testWidgets(
      'BadyetShell + PaperCanvas render with zero overflow across all 7 themes at 320x640 @ 1.5x',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final env = await createSeededAppState();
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

          for (final style in BadyetPaperStyle.values) {
            await env.state.setPaperStyle(style);
            await tester.pumpAndSettle();

            expect(
              find.byKey(ValueKey<String>('paper_canvas_${style.storageKey}')),
              findsOneWidget,
            );
            expect(find.byType(BadyetBottomNavBar), findsOneWidget);
            expect(find.byKey(const Key('nav_top_accent_home')), findsOneWidget);
            final slotSize =
                tester.getSize(find.byKey(const Key('nav_dest_home')));
            expect(slotSize.width, closeTo(64.0, 0.5));
            expect(slotSize.height, 56.0);
          }
        } finally {
          FlutterError.onError = oldHandler;
        }

        expect(
          overflowErrors,
          isEmpty,
          reason: 'Unexpected overflow across 7 themes at 320x640 @ 1.5x: '
              '${overflowErrors.map((e) => e.exceptionAsString()).join('; ')}',
        );
      },
    );

    testWidgets(
      'You > Personal paper theme switcher switches live theme & PaperCanvas without overflow at 320x640 @ 1.5x',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final env = await createSeededAppState();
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

          // Navigate to You tab.
          await tester.tap(find.byKey(const Key('nav_dest_you')));
          await tester.pumpAndSettle();

          // Scroll Personal > Paper Theme switcher into view.
          await tester.scrollUntilVisible(
            find.byKey(const Key('paper_group_sticky_notes')),
            200,
            scrollable: find.descendant(
              of: find.byKey(const Key('you_screen_list')),
              matching: find.byType(Scrollable),
            ),
          );
          await tester.pumpAndSettle();

          // Verify vertical Column layout with grouped Sticky Notes (Pink, Lavender, Mint).
          expect(
            tester.widget(find.byKey(const Key('you_paper_theme_switcher'))),
            isA<Column>(),
          );
          expect(find.text('Sticky Notes'), findsOneWidget);
          expect(find.text('Pink'), findsOneWidget);
          expect(find.text('Lavender'), findsOneWidget);
          expect(find.text('Mint'), findsOneWidget);

          for (final style in BadyetPaperStyle.values) {
            expect(
              find.byKey(Key('paper_swatch_${style.storageKey}')),
              findsOneWidget,
            );
          }

          // Verify vertical stacking order of the 5 theme rows.
          final whiteY = tester
              .getTopLeft(find.byKey(const Key('paper_swatch_illustration_white')))
              .dy;
          final darkY = tester
              .getTopLeft(find.byKey(const Key('paper_swatch_illustration_dark')))
              .dy;
          final yellowY = tester
              .getTopLeft(find.byKey(const Key('paper_swatch_yellow_pad')))
              .dy;
          final graphY = tester
              .getTopLeft(find.byKey(const Key('paper_swatch_graph_paper')))
              .dy;
          final stickyY = tester
              .getTopLeft(find.byKey(const Key('paper_group_sticky_notes')))
              .dy;
          expect(whiteY, lessThan(darkY));
          expect(darkY, lessThan(yellowY));
          expect(yellowY, lessThan(graphY));
          expect(graphY, lessThan(stickyY));

          BuildContext navContext() =>
              tester.element(find.byKey(const Key('badyet_navigation_bar')));

          Future<void> tapSwatch(BadyetPaperStyle style) async {
            final finder = find.byKey(Key('paper_swatch_${style.storageKey}'));
            await tester.ensureVisible(finder);
            await tester.pumpAndSettle();
            await tester.tap(finder);
            await tester.pumpAndSettle();
          }

          // Tap standalone Yellow Pad and Illustration Dark rows.
          await tapSwatch(BadyetPaperStyle.yellowPad);
          expect(env.state.paperStyle, BadyetPaperStyle.yellowPad);
          expect(
            Theme.of(navContext()).extension<BadyetPaperTokens>()?.style,
            BadyetPaperStyle.yellowPad,
          );
          expect(
            find.byKey(const ValueKey<String>('paper_canvas_yellow_pad')),
            findsOneWidget,
          );

          await tapSwatch(BadyetPaperStyle.illustrationDark);
          expect(env.state.paperStyle, BadyetPaperStyle.illustrationDark);
          expect(
            Theme.of(navContext()).extension<BadyetPaperTokens>()?.brightness,
            Brightness.dark,
          );
          expect(
            find.byKey(
              const ValueKey<String>('paper_canvas_illustration_dark'),
            ),
            findsOneWidget,
          );

          // Switch across all 3 grouped Sticky Notes modes (Pink, Lavender, Mint).
          for (final stickyStyle in const <BadyetPaperStyle>[
            BadyetPaperStyle.stickyPink,
            BadyetPaperStyle.stickyLavender,
            BadyetPaperStyle.stickyMint,
          ]) {
            await tapSwatch(stickyStyle);
            expect(env.state.paperStyle, stickyStyle);
            expect(
              Theme.of(navContext()).extension<BadyetPaperTokens>()?.style,
              stickyStyle,
            );
            expect(
              find.byKey(
                ValueKey<String>('paper_canvas_${stickyStyle.storageKey}'),
              ),
              findsOneWidget,
            );
          }
        } finally {
          FlutterError.onError = oldHandler;
        }

        expect(
          overflowErrors,
          isEmpty,
          reason: 'Unexpected overflow in You > Personal switcher at 320x640 @ 1.5x: '
              '${overflowErrors.map((e) => e.exceptionAsString()).join('; ')}',
        );
      },
    );
  });
}
