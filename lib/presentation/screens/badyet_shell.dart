import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
  static const double _navIconSize = 24.0;
  static const double _navBarHeight = 56.0;

  late final PageController _pageController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
    widget.state.requestedShellTab.addListener(_handleRequestedShellTab);
  }

  @override
  void didUpdateWidget(covariant BadyetShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      oldWidget.state.requestedShellTab.removeListener(_handleRequestedShellTab);
      widget.state.requestedShellTab.addListener(_handleRequestedShellTab);
    }
  }

  @override
  void dispose() {
    widget.state.requestedShellTab.removeListener(_handleRequestedShellTab);
    _pageController.dispose();
    super.dispose();
  }

  void _handleRequestedShellTab() {
    final target = widget.state.requestedShellTab.value;
    if (target == null) return;
    widget.state.consumeRequestedShellTab();
    _selectTab(target);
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

  Widget _buildHomeSvgIcon(Color color) {
    return SvgPicture.asset(
      'assets/icons/badyet_nav_logo.svg',
      width: _navIconSize,
      height: _navIconSize,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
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
                    height: _navBarHeight,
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
                        size: _navIconSize,
                        color: states.contains(WidgetState.selected)
                            ? tokens.primaryInk
                            : tokens.mutedInk,
                      ),
                    ),
                  ),
                  child: NavigationBar(
                    key: const Key('badyet_navigation_bar'),
                    height: _navBarHeight,
                    labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: _selectTab,
                    destinations: <NavigationDestination>[
                      NavigationDestination(
                        key: const Key('nav_dest_home'),
                        icon: _buildHomeSvgIcon(tokens.mutedInk),
                        selectedIcon: _SelectedPaperNavBadge(
                          inkColor: tokens.primaryInk,
                          child: _buildHomeSvgIcon(tokens.primaryInk),
                        ),
                        label: 'Home',
                        tooltip: 'Home',
                      ),
                      NavigationDestination(
                        key: const Key('nav_dest_spending'),
                        icon: const Icon(
                          Icons.receipt_long_outlined,
                          size: _navIconSize,
                        ),
                        selectedIcon: _SelectedPaperNavBadge(
                          inkColor: tokens.primaryInk,
                          child: Icon(
                            Icons.receipt_long,
                            size: _navIconSize,
                            color: tokens.primaryInk,
                          ),
                        ),
                        label: 'Spending',
                        tooltip: 'Spending',
                      ),
                      NavigationDestination(
                        key: const Key('nav_dest_journal'),
                        icon: const Icon(
                          Icons.book_outlined,
                          size: _navIconSize,
                        ),
                        selectedIcon: _SelectedPaperNavBadge(
                          inkColor: tokens.primaryInk,
                          child: Icon(
                            Icons.book,
                            size: _navIconSize,
                            color: tokens.primaryInk,
                          ),
                        ),
                        label: 'Journal',
                        tooltip: 'Journal',
                      ),
                      NavigationDestination(
                        key: const Key('nav_dest_goals'),
                        icon: const Icon(
                          Icons.savings_outlined,
                          size: _navIconSize,
                        ),
                        selectedIcon: _SelectedPaperNavBadge(
                          inkColor: tokens.primaryInk,
                          child: Icon(
                            Icons.savings,
                            size: _navIconSize,
                            color: tokens.primaryInk,
                          ),
                        ),
                        label: 'Goals',
                        tooltip: 'Goals',
                      ),
                      NavigationDestination(
                        key: const Key('nav_dest_you'),
                        icon: const Icon(
                          Icons.person_outline,
                          size: _navIconSize,
                        ),
                        selectedIcon: _SelectedPaperNavBadge(
                          inkColor: tokens.primaryInk,
                          child: Icon(
                            Icons.person,
                            size: _navIconSize,
                            color: tokens.primaryInk,
                          ),
                        ),
                        label: 'You',
                        tooltip: 'You',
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

class _SelectedPaperNavBadge extends StatelessWidget {
  const _SelectedPaperNavBadge({
    required this.child,
    required this.inkColor,
  });

  final Widget child;
  final Color inkColor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: <Widget>[
        child,
        Positioned(
          bottom: -6,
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
