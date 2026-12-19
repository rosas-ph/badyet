import '../../application/application.dart';
import '../../domain/domain.dart';
import 'badyet_app_state.dart';

/// Isolated debug-only demo seeder invoked strictly when
/// `kDebugMode && const bool.fromEnvironment('SEED_DEMO_DATA')` is enabled
/// and the local ledger has no accounts yet.
///
/// Every record is written through real [BadyetAppState.submitCommand] calls
/// (`LedgerCommandService`) so all balances, Safe-to-Spend math, obligations,
/// debt, and savings allocations reconcile honestly with zero fake UI state.
class DebugDemoSeeder {
  const DebugDemoSeeder._();

  static const bool isEnabledFromEnvironment = bool.fromEnvironment(
    'SEED_DEMO_DATA',
  );

  /// Seeds realistic Philippine Peso (`₱`) demo data across all 5 destinations
  /// when the ledger has no accounts yet. Returns `true` if seeding ran.
  static Future<bool> seedIfEmpty(BadyetAppState state) async {
    if (state.isReadOnlyRecovery) return false;
    final existing = await state.database.readSnapshot();
    if (existing.accounts.isNotEmpty) return false;

    final evalDate = state.evaluationDate;
    final tz = state.timezone;
    final lastDay = LocalDate.daysInMonth(evalDate.year, evalDate.month);

    LocalDate dayInMonth(int day) =>
        LocalDate(evalDate.year, evalDate.month, day.clamp(1, lastDay));

    LocalDate daysAgoInMonth(int daysAgo) => LocalDate(
          evalDate.year,
          evalDate.month,
          (evalDate.day - daysAgo).clamp(1, evalDate.day),
        );

    Future<void> run(LedgerCommand command) async {
      final result = await state.submitCommand(command);
      if (result == null) {
        throw StateError(
          'DebugDemoSeeder command ${command.commandId} '
          '(${command.commandType}) failed: ${state.lastErrorMessage}',
        );
      }
    }

    // 1. Starter spending categories (Food & Groceries, Transport, Utilities,
    //    Family Support (Padala), Dining Out, etc.).
    await state.seedStarterCategoriesIfEmpty();

    // 2. Profile & Financial Rhythm (You: John, Twice monthly on days 15 & 30).
    state.setDisplayName('John');
    await run(
      ConfigureFinancialRhythmCommand(
        commandId: 'demo-rhythm-15-30',
        rhythmId: 'demo_rhythm_primary',
        name: 'Cycle days 15 & 30',
        schedule: RecurrenceSchedule(
          frequency: RecurrenceFrequency.twiceMonthly,
          anchorDate: dayInMonth(15),
          nominalDay1: 15,
          nominalDay2: 30,
        ),
        timezone: tz,
      ),
    );

    // 3. Accounts (BPI Savings, GCash, Cash Wallet — all eligible for STS).
    final openingDate = dayInMonth(1);
    await run(
      OpenAccountCommand(
        commandId: 'demo-open-bpi',
        accountId: 'demo_acc_bpi',
        name: 'BPI Savings',
        accountType: AccountType.bank,
        openingBalance: Money.parsePhp('8500.00'),
        effectiveLocalDate: openingDate,
        timezone: tz,
      ),
    );
    await run(
      OpenAccountCommand(
        commandId: 'demo-open-gcash',
        accountId: 'demo_acc_gcash',
        name: 'GCash',
        accountType: AccountType.eWallet,
        openingBalance: Money.parsePhp('1500.00'),
        effectiveLocalDate: openingDate,
        timezone: tz,
      ),
    );
    await run(
      OpenAccountCommand(
        commandId: 'demo-open-cash',
        accountId: 'demo_acc_cash',
        name: 'Cash Wallet',
        accountType: AccountType.cash,
        openingBalance: Money.parsePhp('2200.00'),
        effectiveLocalDate: openingDate,
        timezone: tz,
      ),
    );

    // 4. Income Sources (Salary + Freelance).
    await run(
      CreateIncomeSourceCommand(
        commandId: 'demo-src-salary',
        sourceId: 'demo_src_salary',
        name: 'Salary',
        expectedFrequency: 'Twice monthly • BPI Savings',
        expectedAmount: Money.parsePhp('22500.00'),
      ),
    );
    await run(
      CreateIncomeSourceCommand(
        commandId: 'demo-src-freelance',
        sourceId: 'demo_src_freelance',
        name: 'Freelance',
        expectedFrequency: 'Irregular • GCash',
        expectedAmount: Money.parsePhp('4500.00'),
      ),
    );

    // 5. Actual Income Receipts.
    await run(
      RecordIncomeCommand(
        commandId: 'demo-inc-salary',
        accountId: 'demo_acc_bpi',
        amount: Money.parsePhp('22500.00'),
        effectiveLocalDate: daysAgoInMonth(4),
        timezone: tz,
        incomeSourceId: 'demo_src_salary',
        note: 'Mid-month payroll',
      ),
    );
    await run(
      RecordIncomeCommand(
        commandId: 'demo-inc-freelance',
        accountId: 'demo_acc_gcash',
        amount: Money.parsePhp('4500.00'),
        effectiveLocalDate: daysAgoInMonth(3),
        timezone: tz,
        incomeSourceId: 'demo_src_freelance',
        note: 'Freelance UI consultation bonus',
      ),
    );

    // 6. Account Transfer (BPI Savings -> GCash ₱2,000.00).
    await run(
      TransferCashCommand(
        commandId: 'demo-transfer-bpi-gcash',
        fromAccountId: 'demo_acc_bpi',
        toAccountId: 'demo_acc_gcash',
        amount: Money.parsePhp('2000.00'),
        effectiveLocalDate: daysAgoInMonth(3),
        timezone: tz,
        note: 'Top up GCash wallet',
      ),
    );

    // 7. Daily Expenses (Essential, Non-Essential, Padala, and Corrected Entry).
    await run(
      RecordExpenseCommand(
        commandId: 'demo-exp-groceries',
        accountId: 'demo_acc_bpi',
        amount: Money.parsePhp('2850.00'),
        effectiveLocalDate: daysAgoInMonth(2),
        timezone: tz,
        categoryId: 'cat_starter_food_groceries',
        note: 'Groceries — weekly pantry run',
      ),
    );
    await run(
      RecordExpenseCommand(
        commandId: 'demo-exp-commute',
        accountId: 'demo_acc_cash',
        amount: Money.parsePhp('450.00'),
        effectiveLocalDate: daysAgoInMonth(2),
        timezone: tz,
        categoryId: 'cat_starter_transport',
        note: 'Commute & Fare',
      ),
    );
    await run(
      RecordExpenseCommand(
        commandId: 'demo-exp-padala',
        accountId: 'demo_acc_bpi',
        amount: Money.parsePhp('3000.00'),
        effectiveLocalDate: daysAgoInMonth(1),
        timezone: tz,
        categoryId: 'cat_starter_family_support_padala',
        note: 'Padala to Parents',
      ),
    );
    await run(
      RecordExpenseCommand(
        commandId: 'demo-exp-dining',
        accountId: 'demo_acc_gcash',
        amount: Money.parsePhp('780.00'),
        effectiveLocalDate: daysAgoInMonth(1),
        timezone: tz,
        categoryId: 'cat_starter_dining_out',
        note: 'Dining Out — dinner with friends',
      ),
    );
    await run(
      RecordExpenseCommand(
        commandId: 'demo-exp-coffee',
        accountId: 'demo_acc_cash',
        amount: Money.parsePhp('320.00'),
        effectiveLocalDate: daysAgoInMonth(0),
        timezone: tz,
        categoryId: 'cat_starter_dining_out',
        note: 'Coffee & Snacks',
      ),
    );
    // Corrected Entry (Audit Trail): ₱800.00 typo corrected to ₱80.00.
    await run(
      RecordExpenseCommand(
        commandId: 'demo-exp-typo-orig',
        eventId: 'demo_ev_typo_800',
        accountId: 'demo_acc_cash',
        amount: Money.parsePhp('800.00'),
        effectiveLocalDate: daysAgoInMonth(0),
        timezone: tz,
        categoryId: 'cat_starter_transport',
        note: 'Tricycle fare (typo)',
      ),
    );
    await run(
      CorrectEventCommand(
        commandId: 'demo-exp-typo-fix',
        targetEventId: 'demo_ev_typo_800',
        replacementEventId: 'demo_ev_typo_80',
        replacement: EventReplacement(
          amount: Money.parsePhp('80.00'),
          note: 'Tricycle fare',
        ),
      ),
    );

    // 8. Commitments: Bills (Rent unpaid w/ ₱6,000 reserved; Meralco partially
    //    paid ₱1,000; Internet settled ₱1,699 via GCash) + Debt (Laptop Installment).
    final rentDue = dayInMonth(28);
    final meralcoDue = dayInMonth(25);
    final internetDue = dayInMonth(12);

    await run(
      CreateObligationCommand(
        commandId: 'demo-bill-rent',
        templateId: 'demo_tpl_rent',
        name: 'Rent',
        kind: ObligationKind.rent,
        amount: Money.parsePhp('10000.00'),
        schedule: RecurrenceSchedule(
          frequency: RecurrenceFrequency.monthly,
          anchorDate: rentDue,
          nominalDay1: rentDue.day,
        ),
        timezone: tz,
        categoryId: 'cat_starter_housing_rent',
        occurrenceIds: const <String>['demo_occ_rent'],
      ),
    );
    await run(
      ReserveForObligationCommand(
        commandId: 'demo-reserve-rent',
        occurrenceId: 'demo_occ_rent',
        accountId: 'demo_acc_bpi',
        amount: Money.parsePhp('6000.00'),
        effectiveLocalDate: daysAgoInMonth(1),
        timezone: tz,
        note: 'Set aside for Rent',
      ),
    );

    await run(
      CreateObligationCommand(
        commandId: 'demo-bill-meralco',
        templateId: 'demo_tpl_meralco',
        name: 'Meralco',
        kind: ObligationKind.bill,
        amount: Money.parsePhp('2800.00'),
        schedule: RecurrenceSchedule(
          frequency: RecurrenceFrequency.monthly,
          anchorDate: meralcoDue,
          nominalDay1: meralcoDue.day,
        ),
        timezone: tz,
        categoryId: 'cat_starter_utilities',
        occurrenceIds: const <String>['demo_occ_meralco'],
      ),
    );
    await run(
      PayObligationCommand(
        commandId: 'demo-pay-meralco-partial',
        occurrenceId: 'demo_occ_meralco',
        accountId: 'demo_acc_bpi',
        paidAmount: Money.parsePhp('1000.00'),
        effectiveLocalDate: daysAgoInMonth(1),
        timezone: tz,
        note: 'Partial Meralco payment',
      ),
    );

    await run(
      CreateObligationCommand(
        commandId: 'demo-bill-internet',
        templateId: 'demo_tpl_internet',
        name: 'Internet',
        kind: ObligationKind.bill,
        amount: Money.parsePhp('1699.00'),
        schedule: RecurrenceSchedule(
          frequency: RecurrenceFrequency.monthly,
          anchorDate: internetDue,
          nominalDay1: internetDue.day,
        ),
        timezone: tz,
        categoryId: 'cat_starter_utilities',
        occurrenceIds: const <String>['demo_occ_internet'],
      ),
    );
    await run(
      PayObligationCommand(
        commandId: 'demo-pay-internet-full',
        occurrenceId: 'demo_occ_internet',
        accountId: 'demo_acc_gcash',
        paidAmount: Money.parsePhp('1699.00'),
        effectiveLocalDate: daysAgoInMonth(2),
        timezone: tz,
        note: 'Monthly fiber internet settled',
      ),
    );

    // Debt / Loan: Laptop Installment ₱8,000 borrowed, repaid ₱1,000 principal + ₱100 interest.
    await run(
      BorrowMoneyCommand(
        commandId: 'demo-debt-laptop',
        liabilityId: 'demo_loan_laptop',
        name: 'Laptop Installment',
        lenderName: 'Installment Plan',
        principal: Money.parsePhp('8000.00'),
        effectiveLocalDate: openingDate,
        timezone: tz,
        note: 'Work laptop installment',
      ),
    );
    await run(
      RepayDebtCommand(
        commandId: 'demo-repay-laptop-1',
        liabilityId: 'demo_loan_laptop',
        accountId: 'demo_acc_bpi',
        totalCashPaid: Money.parsePhp('1100.00'),
        principalAmount: Money.parsePhp('1000.00'),
        interestAmount: Money.parsePhp('100.00'),
        effectiveLocalDate: daysAgoInMonth(0),
        timezone: tz,
        note: 'Monthly laptop installment + financing fee',
      ),
    );

    // 9. Savings Funds (Emergency Fund, Travel Fund, Medical Fund).
    await run(
      CreateFundCommand(
        commandId: 'demo-fund-emergency',
        fundId: 'demo_fund_emergency',
        name: 'Emergency Fund',
      ),
    );
    await run(
      SetTargetCommand(
        commandId: 'demo-target-emergency',
        fundId: 'demo_fund_emergency',
        targetAmount: Money.parsePhp('20000.00'),
      ),
    );
    await run(
      AllocateFundingCommand(
        commandId: 'demo-alloc-emergency-bpi',
        fundId: 'demo_fund_emergency',
        accountId: 'demo_acc_bpi',
        amount: Money.parsePhp('5000.00'),
        effectiveLocalDate: daysAgoInMonth(3),
        timezone: tz,
      ),
    );
    await run(
      AllocateFundingCommand(
        commandId: 'demo-alloc-emergency-gcash',
        fundId: 'demo_fund_emergency',
        accountId: 'demo_acc_gcash',
        amount: Money.parsePhp('2000.00'),
        effectiveLocalDate: daysAgoInMonth(2),
        timezone: tz,
      ),
    );

    await run(
      CreateFundCommand(
        commandId: 'demo-fund-travel',
        fundId: 'demo_fund_travel',
        name: 'Travel Fund',
      ),
    );
    await run(
      SetTargetCommand(
        commandId: 'demo-target-travel',
        fundId: 'demo_fund_travel',
        targetAmount: Money.parsePhp('15000.00'),
      ),
    );
    await run(
      AllocateFundingCommand(
        commandId: 'demo-alloc-travel-bpi',
        fundId: 'demo_fund_travel',
        accountId: 'demo_acc_bpi',
        amount: Money.parsePhp('2500.00'),
        effectiveLocalDate: daysAgoInMonth(1),
        timezone: tz,
      ),
    );

    await run(
      CreateFundCommand(
        commandId: 'demo-fund-medical',
        fundId: 'demo_fund_medical',
        name: 'Medical Fund',
      ),
    );
    await run(
      SetTargetCommand(
        commandId: 'demo-target-medical',
        fundId: 'demo_fund_medical',
        targetAmount: Money.parsePhp('10000.00'),
      ),
    );

    await state.refresh();
    return true;
  }
}
