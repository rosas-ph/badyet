import 'package:material_ui/material_ui.dart';

import '../state/badyet_app_state.dart';
import '../widgets/status_banners.dart';
import 'first_earnings_setup_screen.dart';
import 'goals_screen.dart';
import 'home_screen.dart';
import 'journal_screen.dart';
import 'spending_screen.dart';
import 'you_screen.dart';

/// Root 5-destination shell connecting Home, Spending, Journal, Goals, and You
/// to ONE [BadyetAppState] committed revision (AN-06).
class BadyetShell extends StatefulWidget {
  const BadyetShell({
    required this.state,
    super.key,
  });

  final BadyetAppState state;

  @override
  State<BadyetShell> createState() => _BadyetShellState();
}

class _BadyetShellState extends State<BadyetShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (BuildContext context, Widget? _) {
        final bundle = widget.state.bundle;
        if (bundle == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Progressive first-earnings onboarding when no accounts exist yet (OD-01).
        if (!bundle.hasAccounts && !widget.state.isReadOnlyRecovery) {
          return FirstEarningsSetupScreen(state: widget.state);
        }

        final destinations = <Widget>[
          HomeScreen(
            state: widget.state,
            onNavigateTab: (int index) =>
                setState(() => _selectedIndex = index),
          ),
          SpendingScreen(state: widget.state),
          JournalScreen(state: widget.state),
          GoalsScreen(state: widget.state),
          YouScreen(state: widget.state),
        ];

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: <Widget>[
                if (widget.state.isReadOnlyRecovery)
                  RecoveryBanner(
                    key: const Key('shell_recovery_banner'),
                    reason: widget.state.recoveryReason,
                  ),
                if (widget.state.lastErrorMessage != null)
                  ErrorBanner(
                    key: const Key('shell_error_banner'),
                    message: widget.state.lastErrorMessage!,
                    onDismiss: widget.state.clearMessages,
                  ),
                Expanded(child: destinations[_selectedIndex]),
              ],
            ),
          ),
          bottomNavigationBar: NavigationBar(
            key: const Key('badyet_navigation_bar'),
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) =>
                setState(() => _selectedIndex = index),
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'Spending',
              ),
              NavigationDestination(
                icon: Icon(Icons.book_outlined),
                selectedIcon: Icon(Icons.book),
                label: 'Journal',
              ),
              NavigationDestination(
                icon: Icon(Icons.savings_outlined),
                selectedIcon: Icon(Icons.savings),
                label: 'Goals',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'You',
              ),
            ],
          ),
        );
      },
    );
  }
}
