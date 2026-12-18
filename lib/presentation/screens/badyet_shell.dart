import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../state/badyet_app_state.dart';
import '../theme/badyet_paper_theme.dart';
import '../widgets/paper_canvas.dart';
import '../widgets/status_banners.dart';
import 'first_earnings_setup_screen.dart';
import 'goals_screen.dart';
import 'home_screen.dart';
import 'journal_screen.dart';
import 'spending_screen.dart';
import 'you_screen.dart';

/// Root 5-destination shell connecting Home, Spending, Journal, Goals, and You
/// to ONE [BadyetAppState] committed revision (AN-06) on a continuous [PaperCanvas]
/// with bidirectional horizontal swipe navigation.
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
  static const int _destinationCount = 5;

  late final PageController _pageController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index < 0 || index >= _destinationCount) return;
    if (_selectedIndex != index) {
      setState(() => _selectedIndex = index);
    }
    if (_pageController.hasClients) {
      final currentPage = _pageController.page?.round();
      if (currentPage != index) {
        _pageController.jumpToPage(index);
      }
    }
  }

  void _handlePageChanged(int index) {
    if (_selectedIndex != index) {
      setState(() => _selectedIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = BadyetPaperTokens.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: tokens.systemUiOverlayStyle,
      child: PaperCanvas(
        tokens: tokens,
        child: ListenableBuilder(
          listenable: widget.state,
          builder: (BuildContext context, Widget? _) {
            final bundle = widget.state.bundle;
            if (bundle == null) {
              return const Scaffold(
                backgroundColor: Colors.transparent,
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
                onNavigateTab: _selectTab,
              ),
              SpendingScreen(state: widget.state),
              JournalScreen(state: widget.state),
              GoalsScreen(state: widget.state),
              YouScreen(state: widget.state),
            ];

            final baseLabelStyle =
                Theme.of(context).textTheme.labelMedium ?? const TextStyle(fontSize: 12);

            return Scaffold(
              backgroundColor: Colors.transparent,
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
                    Expanded(
                      child: PageView(
                        key: const Key('badyet_page_view'),
                        controller: _pageController,
                        onPageChanged: _handlePageChanged,
                        children: destinations,
                      ),
                    ),
                  ],
                ),
              ),
              bottomNavigationBar: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: tokens.rulingColor, width: 1),
                  ),
                ),
                child: NavigationBarTheme(
                  data: NavigationBarThemeData(
                    backgroundColor: tokens.paperColor.withValues(alpha: 0.92),
                    surfaceTintColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    elevation: 0,
                    indicatorColor: Colors.transparent,
                    overlayColor: WidgetStatePropertyAll<Color>(
                      tokens.highlightWash,
                    ),
                    iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
                      (Set<WidgetState> states) => IconThemeData(
                        color: states.contains(WidgetState.selected)
                            ? tokens.primaryInk
                            : tokens.mutedInk,
                      ),
                    ),
                    labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
                      (Set<WidgetState> states) {
                        final selected = states.contains(WidgetState.selected);
                        return baseLabelStyle.copyWith(
                          color: selected ? tokens.primaryInk : tokens.mutedInk,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w400,
                        );
                      },
                    ),
                  ),
                  child: NavigationBar(
                    key: const Key('badyet_navigation_bar'),
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: _selectTab,
                    destinations: <NavigationDestination>[
                      NavigationDestination(
                        icon: const Icon(Icons.home_outlined),
                        selectedIcon: _SelectedPaperNavIcon(
                          icon: Icons.home,
                          inkColor: tokens.primaryInk,
                        ),
                        label: 'Home',
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.receipt_long_outlined),
                        selectedIcon: _SelectedPaperNavIcon(
                          icon: Icons.receipt_long,
                          inkColor: tokens.primaryInk,
                        ),
                        label: 'Spending',
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.book_outlined),
                        selectedIcon: _SelectedPaperNavIcon(
                          icon: Icons.book,
                          inkColor: tokens.primaryInk,
                        ),
                        label: 'Journal',
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.savings_outlined),
                        selectedIcon: _SelectedPaperNavIcon(
                          icon: Icons.savings,
                          inkColor: tokens.primaryInk,
                        ),
                        label: 'Goals',
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.person_outline),
                        selectedIcon: _SelectedPaperNavIcon(
                          icon: Icons.person,
                          inkColor: tokens.primaryInk,
                        ),
                        label: 'You',
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SelectedPaperNavIcon extends StatelessWidget {
  const _SelectedPaperNavIcon({
    required this.icon,
    required this.inkColor,
  });

  final IconData icon;
  final Color inkColor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: <Widget>[
        Icon(icon, color: inkColor),
        Positioned(
          bottom: -4,
          child: Container(
            width: 18,
            height: 2,
            decoration: BoxDecoration(
              color: inkColor,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ),
      ],
    );
  }
}
