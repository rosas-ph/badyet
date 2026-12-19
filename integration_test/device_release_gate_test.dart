import 'dart:io';

import 'package:badyet/application/application.dart';
import 'package:badyet/domain/domain.dart';
import 'package:badyet/main.dart';
import 'package:badyet/persistence/persistence.dart';
import 'package:badyet/presentation/state/badyet_app_state.dart';
import 'package:badyet/presentation/widgets/status_banners.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<void> _dismissKeyboardAndTap(
  WidgetTester tester,
  Finder finder,
) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Bádyet v1.0.1-rc On-Device Release Gate (AT-01, AT-08, AT-13, AN-06, AN-08, Restart Durability)',
    (WidgetTester tester) async {
      final docsDir = await getApplicationDocumentsDirectory();
      final runStamp = DateTime.now().toUtc().microsecondsSinceEpoch;
      final testDir = Directory(
        p.join(docsDir.path, 'badyet_release_gate_$runStamp'),
      );
      await testDir.create(recursive: true);

      final dbPath = p.join(testDir.path, 'badyet_device_gate.sqlite');
      final backupPath = p.join(testDir.path, 'badyet_device_backup.enc.json');
      const passphrase = 'badyet-device-gate-passphrase-2026';

      BadyetAppState? activeState;

      try {
        // 1. Open fresh file-backed DB via MigrationRecoveryManager (schemaVersion = 3).
        final manager = MigrationRecoveryManager();
        final handle = await manager.openWithRecovery(
          dbPath: dbPath,
          targetSchemaVersion: BadyetDatabase.currentSchemaVersion,
        );
        expect(handle.accessMode, DatabaseAccessMode.readWrite);
        expect(handle.database.schemaVersion, 3);

        final fkRow =
            await handle.database.customSelect('PRAGMA foreign_keys;').getSingle();
        expect(fkRow.read<int>('foreign_keys'), 1);

        final walRow =
            await handle.database.customSelect('PRAGMA journal_mode;').getSingle();
        expect(
          walRow.data.values.first.toString().toLowerCase(),
          'wal',
        );

        activeState = BadyetAppState(
          handle: handle,
          liveDbPath: dbPath,
        );
        await activeState.refresh();

        final layoutErrors = <FlutterErrorDetails>[];
        final prevErrorHandler = FlutterError.onError;
        FlutterError.onError = (FlutterErrorDetails details) {
          layoutErrors.add(details);
        };

        try {
          await tester.pumpWidget(BadyetApp(injectedState: activeState));
          await tester.pumpAndSettle();

          // 2. Progressive First-Earnings Setup (OD-01, AT-01):
          // Bank account with ₱5,000.00 ("Money I already have").
          expect(find.text('Start Your Bádyet'), findsOneWidget);

          await tester.enterText(
            find.byKey(const Key('setup_account_name')),
            'Main Bank',
          );
          await _dismissKeyboardAndTap(tester, find.text('Bank'));
          await tester.enterText(
            find.byKey(const Key('setup_amount_field')),
            '5000.00',
          );
          await _dismissKeyboardAndTap(
            tester,
            find.byKey(const Key('setup_choice_existing')),
          );
          await _dismissKeyboardAndTap(
            tester,
            find.byKey(const Key('setup_submit_button')),
          );

          expect(
            tester.widget<Text>(find.byKey(const Key('home_sts_value'))).data,
            '₱5,000.00',
          );
          expect(
            activeState.bundle!.safeToSpend.eligibleLiquidity.centavos,
            500000,
          );
          expect(
            activeState.bundle!.income.totalReceivedIncome.centavos,
            0,
          );

          final bankAccountId = activeState.bundle!.snapshot.accounts.single.id;

          // 3. Release-first backing enforcement (AT-08) & single-revision check (AN-06).
          final fundRes = await activeState.submitCommand(
            CreateFundCommand(
              commandId: 'dev-gate-fund',
              fundId: 'dev-ef',
              name: 'Emergency Fund',
            ),
          );
          expect(fundRes, isNotNull);

          final allocRes = await activeState.submitCommand(
            AllocateFundingCommand(
              commandId: 'dev-gate-alloc',
              fundId: 'dev-ef',
              accountId: bankAccountId,
              amount: Money.parsePhp('4000.00'),
              effectiveLocalDate: activeState.evaluationDate,
              timezone: activeState.timezone,
            ),
          );
          expect(allocRes, isNotNull);
          await tester.pumpAndSettle();

          // Attempt ₱2,000 expense -> MUST reject with claimBackingViolation.
          await tester.tap(find.byKey(const Key('nav_dest_journal')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('journal_add_expense_btn')));
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byKey(const Key('expense_amount_field')),
            '2000.00',
          );
          await _dismissKeyboardAndTap(
            tester,
            find.byKey(const Key('expense_submit_button')),
          );

          expect(activeState.lastErrorCode, DomainErrorCode.claimBackingViolation);
          expect(find.byKey(const Key('shell_error_banner')), findsOneWidget);
          expect(
            activeState.bundle!.replay.balanceOf(bankAccountId).centavos,
            500000,
          );

          // Explicitly release ₱1,000 in Goals.
          await tester.tap(find.byKey(const Key('nav_dest_goals')));
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.byKey(const Key('goals_release_dev-ef')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('goals_release_dev-ef')));
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byKey(const Key('release_amount_field')),
            '1000.00',
          );
          await _dismissKeyboardAndTap(
            tester,
            find.byKey(const Key('release_submit_button')),
          );

          // Retry ₱2,000 expense in Journal -> MUST succeed cleanly.
          await tester.tap(find.byKey(const Key('nav_dest_journal')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('journal_add_expense_btn')));
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byKey(const Key('expense_amount_field')),
            '2000.00',
          );
          await _dismissKeyboardAndTap(
            tester,
            find.byKey(const Key('expense_submit_button')),
          );

          final revAfterExpense = activeState.bundle!.committedRevision;
          expect(
            activeState.bundle!.replay.balanceOf(bankAccountId).centavos,
            300000,
          );
          expect(
            activeState.bundle!.funding.fundOf('dev-ef').totalAllocated.centavos,
            300000,
          );

          // Verify AN-06 single committed revision across Journal, Home, and Goals.
          expect(find.textContaining('Rev #'), findsNothing);
          expect(
            tester
                .widget<CommittedRevisionTag>(
                  find.byKey(const Key('journal_revision_tag')),
                )
                .committedRevision,
            revAfterExpense,
          );

          await tester.tap(find.byKey(const Key('nav_dest_home')));
          await tester.pumpAndSettle();
          expect(find.text('Bádyet'), findsOneWidget);
          expect(find.text('Available cash'), findsOneWidget);
          expect(find.text('Saved for goals'), findsOneWidget);
          expect(find.text('Set aside for bills'), findsOneWidget);
          expect(find.text('Still needed for bills'), findsOneWidget);
          expect(find.byKey(const Key('nav_top_accent_home')), findsOneWidget);
          expect(find.textContaining('Rev #'), findsNothing);
          expect(
            tester
                .widget<CommittedRevisionTag>(
                  find.byKey(const Key('home_revision_tag')),
                )
                .committedRevision,
            revAfterExpense,
          );
          expect(
            tester.widget<Text>(find.byKey(const Key('home_sts_value'))).data,
            '₱0.00',
          );

          // Verify RC-2/RC-3 Due this cycle -> Spending -> Commitments jump on device.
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
          await tester.tap(dueCard);
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('spending_screen_list')), findsOneWidget);
          expect(activeState.spendingTabIndex, 1);
          expect(find.text('Commitments Overview'), findsOneWidget);

          // Verify "Journaling since [Month Year]" on You before backup.
          await tester.tap(find.byKey(const Key('nav_dest_you')));
          await tester.pumpAndSettle();
          final preBackupJournalingSince = activeState.journalingSinceLabel;
          expect(preBackupJournalingSince, isNotNull);
          expect(preBackupJournalingSince, isNotEmpty);
          await tester.scrollUntilVisible(
            find.byKey(const Key('you_journaling_since')),
            200,
            scrollable: find.descendant(
              of: find.byKey(const Key('you_screen_list')),
              matching: find.byType(Scrollable),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.text('Journaling since $preBackupJournalingSince'),
            findsOneWidget,
          );

          await tester.tap(find.byKey(const Key('nav_dest_goals')));
          await tester.pumpAndSettle();
          expect(find.textContaining('Rev #'), findsNothing);
          expect(
            tester
                .widget<CommittedRevisionTag>(
                  find.byKey(const Key('goals_revision_tag')),
                )
                .committedRevision,
            revAfterExpense,
          );
          expect(find.text('₱3,000.00'), findsWidgets);

          // 4. Export consistent encrypted backup (AT-13).
          final manifest = await activeState.exportEncryptedBackup(
            outputPath: backupPath,
            passphrase: passphrase,
          );
          expect(manifest, isNotNull);
          expect(manifest!.schemaVersion, 3);
          expect(manifest.committedRevision, revAfterExpense);
          expect(await File(backupPath).exists(), isTrue);

          final preCloseSnap = activeState.bundle!.snapshot;
          final preCloseReceiptCount =
              (await activeState.database.select(activeState.database.commandReceipts).get())
                  .length;

          // 5. Restart Durability: close DB, reopen fresh from Android disk.
          await activeState.disposeDatabase();
          activeState.dispose();
          activeState = null;

          final reopenedHandle = await manager.openWithRecovery(
            dbPath: dbPath,
            targetSchemaVersion: BadyetDatabase.currentSchemaVersion,
          );
          expect(reopenedHandle.accessMode, DatabaseAccessMode.readWrite);

          activeState = BadyetAppState(
            handle: reopenedHandle,
            liveDbPath: dbPath,
          );
          await activeState.refresh();

          final reopenedSnap = activeState.bundle!.snapshot;
          final reopenedReceiptCount = (await activeState.database
                  .select(activeState.database.commandReceipts)
                  .get())
              .length;

          expect(reopenedSnap.committedRevision, revAfterExpense);
          expect(reopenedSnap.accounts.length, preCloseSnap.accounts.length);
          expect(reopenedSnap.events.length, preCloseSnap.events.length);
          expect(
            reopenedSnap.cashEffects.length,
            preCloseSnap.cashEffects.length,
          );
          expect(
            reopenedSnap.fundingMovements.length,
            preCloseSnap.fundingMovements.length,
          );
          expect(reopenedReceiptCount, preCloseReceiptCount);
          expect(
            activeState.bundle!.replay.balanceOf(bankAccountId).centavos,
            300000,
          );
          expect(
            activeState.bundle!.funding.fundOf('dev-ef').totalAllocated.centavos,
            300000,
          );

          // 6. Mutate DB with extra income + expense, then restore encrypted backup (AT-13).
          final extraInc = await activeState.submitCommand(
            RecordIncomeCommand(
              commandId: 'dev-gate-post-backup-inc',
              accountId: bankAccountId,
              amount: Money.parsePhp('750.00'),
              effectiveLocalDate: activeState.evaluationDate,
              timezone: activeState.timezone,
            ),
          );
          expect(extraInc, isNotNull);
          final extraExp = await activeState.submitCommand(
            RecordExpenseCommand(
              commandId: 'dev-gate-post-backup-exp',
              accountId: bankAccountId,
              amount: Money.parsePhp('250.00'),
              effectiveLocalDate: activeState.evaluationDate,
              timezone: activeState.timezone,
            ),
          );
          expect(extraExp, isNotNull);
          expect(
            activeState.bundle!.committedRevision,
            revAfterExpense + 2,
          );

          final restoredOk = await activeState.restoreEncryptedBackup(
            archivePath: backupPath,
            passphrase: passphrase,
          );
          expect(restoredOk, isTrue);
          expect(activeState.bundle!.committedRevision, revAfterExpense);
          expect(
            activeState.bundle!.replay.balanceOf(bankAccountId).centavos,
            300000,
          );
          expect(
            activeState.bundle!.funding.fundOf('dev-ef').totalAllocated.centavos,
            300000,
          );
          expect(
            activeState.bundle!.snapshot.events.length,
            preCloseSnap.events.length,
          );
          expect(
            activeState.journalingSinceLabel,
            preBackupJournalingSince,
          );

          debugPrint(
            'BADYET_DEVICE_GATE_OK '
            'schemaVersion=${activeState.database.schemaVersion} '
            'committedRevision=${activeState.bundle!.committedRevision} '
            'accounts=${activeState.bundle!.snapshot.accounts.length} '
            'events=${activeState.bundle!.snapshot.events.length} '
            'cashEffects=${activeState.bundle!.snapshot.cashEffects.length} '
            'fundingMovements=${activeState.bundle!.snapshot.fundingMovements.length} '
            'bankCentavos=${activeState.bundle!.replay.balanceOf(bankAccountId).centavos} '
            'fundCentavos=${activeState.bundle!.funding.fundOf('dev-ef').totalAllocated.centavos} '
            'journalingSince=${activeState.journalingSinceLabel}',
          );
        } finally {
          FlutterError.onError = prevErrorHandler;
        }

        expect(
          layoutErrors,
          isEmpty,
          reason: 'Device layout/overflow errors: '
              '${layoutErrors.map((e) => e.exceptionAsString()).join('; ')}',
        );
      } finally {
        if (activeState != null) {
          await activeState.disposeDatabase();
          activeState.dispose();
        }
        if (await testDir.exists()) {
          await testDir.delete(recursive: true);
        }
      }
    },
  );
}
