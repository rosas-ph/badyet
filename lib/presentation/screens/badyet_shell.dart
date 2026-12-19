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
/// with bidirectional horizontal swipe navigation and a Top-Accent No-Label nav bar.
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
  int? _animatingTargetIndex;
  bool _isHorizontalScrolling = false;
  bool _hasFractionalPageOffset = false;

  bool get _isPageSwiping =>
      _isHorizontalScrolling || _hasFractionalPageOffset;

  bool _showBottomActionsFor(int index) =>
      !_isPageSwiping && _selectedIndex == index;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
    _pageController.addListener(_handlePageScroll);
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
    _pageController.removeListener(_handlePageScroll);
    _pageController.dispose();
    super.dispose();
  }

  void _handlePageScroll() {
    if (!_pageController.hasClients || !_pageController.position.haveDimensions) {
      return;
    }
    final page = _pageController.page ?? _selectedIndex.toDouble();
    final fractionalDelta = (page - page.round()).abs();
    final hasOffset = fractionalDelta > 0.01;
    if (_hasFractionalPageOffset != hasOffset) {
      setState(() => _hasFractionalPageOffset = hasOffset);
    }
  }

  bool _handlePageScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0 ||
        notification.metrics.axis != Axis.horizontal) {
      return false;
    }
    if (notification is ScrollStartNotification) {
      if (!_isHorizontalScrolling) {
        setState(() => _isHorizontalScrolling = true);
      }
    } else if (notification is ScrollEndNotification) {
      final page = _pageController.hasClients &&
              _pageController.position.haveDimensions
          ? (_pageController.page ?? _selectedIndex.toDouble())
          : _selectedIndex.toDouble();
      final hasOffset = (page - page.round()).abs() > 0.01;
      if (_isHorizontalScrolling || _hasFractionalPageOffset != hasOffset) {
        setState(() {
          _isHorizontalScrolling = false;
          _hasFractionalPageOffset = hasOffset;
        });
      }
    }
    return false;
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
        _animatingTargetIndex = index;
        _pageController
            .animateToPage(
              index,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
            )
            .whenComplete(() {
          if (_animatingTargetIndex == index) {
            _animatingTargetIndex = null;
          }
        });
      }
    }
  }

  void _handlePageChanged(int index) {
    if (_animatingTargetIndex != null && index != _animatingTargetIndex) {
      return;
    }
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
                showBottomActions: _showBottomActionsFor(0),
              ),
              SpendingScreen(
                state: widget.state,
                showBottomActions: _showBottomActionsFor(1),
              ),
              JournalScreen(
                state: widget.state,
                showBottomActions: _showBottomActionsFor(2),
              ),
              GoalsScreen(
                state: widget.state,
                showBottomActions: _showBottomActionsFor(3),
              ),
              YouScreen(state: widget.state),
            ];

            return Scaffold(
              backgroundColor: Colors.transparent,
              body: SafeArea(
                bottom: false,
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
                      child: NotificationListener<ScrollNotification>(
                        onNotification: _handlePageScrollNotification,
                        child: PageView(
                          key: const Key('badyet_page_view'),
                          controller: _pageController,
                          onPageChanged: _handlePageChanged,
                          children: destinations,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              bottomNavigationBar: BadyetBottomNavBar(
                key: const Key('badyet_navigation_bar'),
                selectedIndex: _selectedIndex,
                onDestinationSelected: _selectTab,
                tokens: tokens,
                pageController: _pageController,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Top-Accent No-Label bottom navigation bar (RC-4):
/// - `56 dp` bar height + bottom [SafeArea] inset
/// - `92%` paper surface continuity + `1.0 px` top hairline in `rulingColor`
/// - Active `34 × 2.5 dp` rounded (`1.5 dp`) top-edge accent bar in `primaryInk`
/// - Vertically centered `24 × 24 dp` icons (`primaryInk` active / `mutedInk` idle)
/// - Full-slot (`screenWidth / 5 × 56 dp`) tap target with [Semantics] + [Tooltip]
class BadyetBottomNavBar extends StatelessWidget {
  const BadyetBottomNavBar({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.tokens,
    this.pageController,
    super.key,
  });

  static const double barHeight = 56.0;
  static const double iconSize = 24.0;
  static const double topAccentWidth = 34.0;
  static const double topAccentHeight = 2.5;
  static const double topAccentRadius = 1.5;

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final BadyetPaperTokens tokens;
  final PageController? pageController;

  static const List<_NavSlotSpec> _slots = <_NavSlotSpec>[
    _NavSlotSpec(
      id: 'home',
      label: 'Home',
      isHomeSvg: true,
    ),
    _NavSlotSpec(
      id: 'spending',
      label: 'Spending',
      idleIcon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long,
    ),
    _NavSlotSpec(
      id: 'journal',
      label: 'Journal',
      idleIcon: Icons.book_outlined,
      activeIcon: Icons.book,
    ),
    _NavSlotSpec(
      id: 'goals',
      label: 'Goals',
      idleIcon: Icons.savings_outlined,
      activeIcon: Icons.savings,
    ),
    _NavSlotSpec(
      id: 'you',
      label: 'You',
      idleIcon: Icons.person_outline,
      activeIcon: Icons.person,
    ),
  ];

  double _currentPage() {
    final ctrl = pageController;
    if (ctrl != null && ctrl.hasClients && ctrl.position.haveDimensions) {
      return (ctrl.page ?? selectedIndex.toDouble())
          .clamp(0.0, (_slots.length - 1).toDouble());
    }
    return selectedIndex.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tokens.paperColor.withValues(alpha: 0.92),
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: tokens.rulingColor, width: 1.0),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: barHeight,
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final slotWidth = constraints.maxWidth / _slots.length;
                return Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        for (var i = 0; i < _slots.length; i++)
                          Expanded(
                            child: _buildSlot(i, _slots[i]),
                          ),
                      ],
                    ),
                    if (pageController != null)
                      AnimatedBuilder(
                        animation: pageController!,
                        builder: (BuildContext _, Widget? child) {
                          final left = (_currentPage() * slotWidth) +
                              (slotWidth - topAccentWidth) / 2;
                          return Positioned(
                            top: 0,
                            left: left,
                            child: child!,
                          );
                        },
                        child: _buildTopAccent(),
                      )
                    else
                      Positioned(
                        top: 0,
                        left: (selectedIndex * slotWidth) +
                            (slotWidth - topAccentWidth) / 2,
                        child: _buildTopAccent(),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopAccent() {
    return IgnorePointer(
      child: Container(
        key: Key('nav_top_accent_${_slots[selectedIndex].id}'),
        width: topAccentWidth,
        height: topAccentHeight,
        decoration: BoxDecoration(
          color: tokens.primaryInk,
          borderRadius: BorderRadius.circular(topAccentRadius),
        ),
      ),
    );
  }

  Widget _buildSlot(int index, _NavSlotSpec slot) {
    final isSelected = selectedIndex == index;
    final iconColor = isSelected ? tokens.primaryInk : tokens.mutedInk;

    final Widget iconWidget = slot.isHomeSvg
        ? SvgPicture.asset(
            'assets/icons/badyet_nav_logo.svg',
            width: iconSize,
            height: iconSize,
            colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
          )
        : Icon(
            isSelected ? slot.activeIcon : slot.idleIcon,
            size: iconSize,
            color: iconColor,
          );

    return Semantics(
      label: slot.label,
      button: true,
      selected: isSelected,
      child: Tooltip(
        message: slot.label,
        child: InkWell(
          key: Key('nav_dest_${slot.id}'),
          onTap: () => onDestinationSelected(index),
          splashColor: tokens.highlightWash,
          highlightColor: Colors.transparent,
          child: Center(child: iconWidget),
        ),
      ),
    );
  }
}

class _NavSlotSpec {
  const _NavSlotSpec({
    required this.id,
    required this.label,
    this.isHomeSvg = false,
    this.idleIcon,
    this.activeIcon,
  });

  final String id;
  final String label;
  final bool isHomeSvg;
  final IconData? idleIcon;
  final IconData? activeIcon;
}
