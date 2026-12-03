import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/repositories/playmint_repository.dart';

const double _wideLayoutBreakpoint = 640.0;

/// Responsive 5-tab shell hosting Home, Task, Refer, Wallet, and Profile.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.repository,
    required this.currentIndex,
    required this.onSelectTab,
    required this.pages,
  });

  final PlayMintRepository repository;
  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final List<Widget> pages;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final snapshot = repository.snapshot;
        final todayIso = Formatters.isoDate(DateTime.now());
        final claimableTasks = snapshot.tasks.where((t) => t.isClaimable).length;
        final checkInReady = snapshot.checkIn.canClaimToday(todayIso) ? 1 : 0;
        final taskBadgeCount = claimableTasks + checkInReady;

        final pm = context.pm;
        final theme = Theme.of(context);

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > _wideLayoutBreakpoint;

            final bodyContent = Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: IndexedStack(
                  index: currentIndex,
                  children: pages,
                ),
              ),
            );

            if (isWide) {
              return Scaffold(
                body: Row(
                  children: <Widget>[
                    NavigationRail(
                      selectedIndex: currentIndex,
                      onDestinationSelected: onSelectTab,
                      backgroundColor: pm.surface,
                      labelType: NavigationRailLabelType.all,
                      indicatorColor:
                          theme.colorScheme.primary.withValues(alpha: 0.16),
                      leading: ExcludeSemantics(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: AppColors.heroGradient,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.sports_esports_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      destinations: _railDestinations(taskBadgeCount),
                    ),
                    VerticalDivider(width: 1, color: pm.stroke),
                    Expanded(child: bodyContent),
                  ],
                ),
              );
            }

            return Scaffold(
              body: bodyContent,
              bottomNavigationBar: Container(
                decoration: BoxDecoration(
                  color: pm.surface,
                  border: Border(
                    top: BorderSide(color: pm.stroke, width: 1),
                  ),
                ),
                child: NavigationBar(
                  selectedIndex: currentIndex,
                  onDestinationSelected: onSelectTab,
                  backgroundColor: pm.surface,
                  elevation: 0,
                  indicatorColor:
                      theme.colorScheme.primary.withValues(alpha: 0.16),
                  destinations: _navDestinations(taskBadgeCount),
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<NavigationDestination> _navDestinations(int taskBadgeCount) {
    return <NavigationDestination>[
      const NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded),
        label: 'Home',
      ),
      NavigationDestination(
        icon: _TaskBadgeIcon(
          icon: Icons.task_alt_outlined,
          count: taskBadgeCount,
        ),
        selectedIcon: _TaskBadgeIcon(
          icon: Icons.task_alt_rounded,
          count: taskBadgeCount,
        ),
        label: 'Task',
      ),
      const NavigationDestination(
        icon: Icon(Icons.card_giftcard_outlined),
        selectedIcon: Icon(Icons.card_giftcard_rounded),
        label: 'Refer',
      ),
      const NavigationDestination(
        icon: Icon(Icons.account_balance_wallet_outlined),
        selectedIcon: Icon(Icons.account_balance_wallet_rounded),
        label: 'Wallet',
      ),
      const NavigationDestination(
        icon: Icon(Icons.person_outline_rounded),
        selectedIcon: Icon(Icons.person_rounded),
        label: 'Profile',
      ),
    ];
  }

  List<NavigationRailDestination> _railDestinations(int taskBadgeCount) {
    return <NavigationRailDestination>[
      const NavigationRailDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded),
        label: Text('Home'),
      ),
      NavigationRailDestination(
        icon: _TaskBadgeIcon(
          icon: Icons.task_alt_outlined,
          count: taskBadgeCount,
        ),
        selectedIcon: _TaskBadgeIcon(
          icon: Icons.task_alt_rounded,
          count: taskBadgeCount,
        ),
        label: const Text('Task'),
      ),
      const NavigationRailDestination(
        icon: Icon(Icons.card_giftcard_outlined),
        selectedIcon: Icon(Icons.card_giftcard_rounded),
        label: Text('Refer'),
      ),
      const NavigationRailDestination(
        icon: Icon(Icons.account_balance_wallet_outlined),
        selectedIcon: Icon(Icons.account_balance_wallet_rounded),
        label: Text('Wallet'),
      ),
      const NavigationRailDestination(
        icon: Icon(Icons.person_outline_rounded),
        selectedIcon: Icon(Icons.person_rounded),
        label: Text('Profile'),
      ),
    ];
  }
}

class _TaskBadgeIcon extends StatelessWidget {
  const _TaskBadgeIcon({required this.icon, required this.count});

  final IconData icon;
  final int count;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return Icon(icon);
    return Semantics(
      label: '$count claimable tasks available',
      child: Badge(
        label: ExcludeSemantics(child: Text('$count')),
        backgroundColor: AppColors.dangerDark,
        textColor: Colors.white,
        child: Icon(icon),
      ),
    );
  }
}
