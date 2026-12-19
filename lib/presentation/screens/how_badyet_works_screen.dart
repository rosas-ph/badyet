import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/badyet_paper_theme.dart';
import '../widgets/paper_canvas.dart';

/// Static 1-page consumer guide explaining Bádyet in plain English (CR-4).
class HowBadyetWorksScreen extends StatelessWidget {
  const HowBadyetWorksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = BadyetPaperTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: tokens.systemUiOverlayStyle,
      child: PaperCanvas(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            title: const Text('How Bádyet Works'),
          ),
          body: SafeArea(
            top: false,
            child: ListView(
              key: const Key('how_badyet_works_list'),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: <Widget>[
                Text(
                  'Bádyet is a calm, private money journal built to answer one '
                  'everyday question: How much is actually safe to spend right now?',
                  style: textTheme.bodyLarge?.copyWith(
                    color: tokens.primaryInk,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                Divider(color: tokens.rulingColor),
                const SizedBox(height: 20),
                const _GuideSection(
                  heading: 'Safe to Spend',
                  paragraphsBeforeBullets: <String>[
                    'Your Bádyet screen looks at the cash you have available today, then subtracts:',
                  ],
                  bullets: <String>[
                    'Money you’ve saved for goals',
                    'Money you’ve set aside for upcoming bills',
                    'Bills that are due this cycle and still unpaid',
                  ],
                  paragraphsAfterBullets: <String>[
                    'What’s left is your Safe to Spend. If that number ever goes negative, '
                        'Bádyet won’t hide it—it’s an honest heads-up that your upcoming bills '
                        'and goals currently need more than what’s in your wallet.',
                  ],
                ),
                const SizedBox(height: 20),
                Divider(color: tokens.rulingColor),
                const SizedBox(height: 20),
                const _GuideSection(
                  heading: 'Daily Expenses & Commitments',
                  paragraphsBeforeBullets: <String>[
                    'In Spending, your money is split into two simple views:',
                  ],
                  bullets: <String>[
                    'Daily Expenses: Everyday spending like food, transport, and treats.',
                    'Commitments: Bills and debts you owe.',
                  ],
                  paragraphsAfterBullets: <String>[
                    'If a big bill is due later in your cycle, you can Set aside part of it '
                        'ahead of time so it’s protected—then tap Pay when you actually settle '
                        'it (in full or in part).',
                  ],
                ),
                const SizedBox(height: 20),
                Divider(color: tokens.rulingColor),
                const SizedBox(height: 20),
                const _GuideSection(
                  heading: 'Your Journal',
                  paragraphsBeforeBullets: <String>[
                    'Journal is your day-by-day record of real money moving in and out. '
                        'Add a short note to any entry so you remember what it was for. '
                        'If you ever make a typo, editing an entry updates your balance cleanly '
                        'while keeping an honest record of the change.',
                  ],
                ),
                const SizedBox(height: 20),
                Divider(color: tokens.rulingColor),
                const SizedBox(height: 20),
                const _GuideSection(
                  heading: 'Goals',
                  paragraphsBeforeBullets: <String>[
                    'Goals lets you protect money you already have for a specific purpose—like '
                        'an emergency fund or tuition. Setting money aside for a goal doesn’t '
                        'move cash between your bank accounts or wallets; it simply marks that '
                        'portion as protected so you don’t accidentally spend it.',
                  ],
                ),
                const SizedBox(height: 20),
                Divider(color: tokens.rulingColor),
                const SizedBox(height: 20),
                const _GuideSection(
                  heading: 'Your Money & Budget Cycle',
                  paragraphsBeforeBullets: <String>[
                    'In You, manage your wallets and accounts, run a quick Balance check '
                        'if your cash count is off, and customize your Budget Cycle (monthly '
                        'by default, or matched to your paydays and cash flow).',
                  ],
                ),
                const SizedBox(height: 20),
                Divider(color: tokens.rulingColor),
                const SizedBox(height: 20),
                const _GuideSection(
                  heading: 'Private & Offline',
                  paragraphsBeforeBullets: <String>[
                    'Everything in Bádyet lives privately on your phone—no bank logins, '
                        'no cloud tracking, and no internet required. Before switching phones, '
                        'use Export Backup in You to save a copy of your journal.',
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GuideSection extends StatelessWidget {
  const _GuideSection({
    required this.heading,
    this.paragraphsBeforeBullets = const <String>[],
    this.bullets = const <String>[],
    this.paragraphsAfterBullets = const <String>[],
  });

  final String heading;
  final List<String> paragraphsBeforeBullets;
  final List<String> bullets;
  final List<String> paragraphsAfterBullets;

  @override
  Widget build(BuildContext context) {
    final tokens = BadyetPaperTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final bodyStyle = textTheme.bodyMedium?.copyWith(
      color: tokens.secondaryInk,
      height: 1.5,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          heading,
          style: textTheme.titleMedium?.copyWith(
            color: tokens.primaryInk,
            fontWeight: FontWeight.w700,
          ),
        ),
        for (final p in paragraphsBeforeBullets) ...<Widget>[
          const SizedBox(height: 8),
          Text(p, style: bodyStyle),
        ],
        if (bullets.isNotEmpty) ...<Widget>[
          const SizedBox(height: 8),
          for (final b in bullets)
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('•  ', style: bodyStyle),
                  Expanded(
                    child: Text(b, style: bodyStyle),
                  ),
                ],
              ),
            ),
        ],
        for (final p in paragraphsAfterBullets) ...<Widget>[
          const SizedBox(height: 8),
          Text(p, style: bodyStyle),
        ],
      ],
    );
  }
}
