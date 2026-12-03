import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/task_item.dart';
import '../../core/widgets/coin_badge.dart';
import 'task_view_model.dart';

/// Page 2: Daily 7-day check-in streak, repeatable daily missions, and milestones.
class TaskScreen extends StatelessWidget {
  const TaskScreen({
    super.key,
    required this.viewModel,
    required this.onGoHome,
    required this.onGoRefer,
    required this.onGoWallet,
    required this.onGoProfile,
  });

  final TaskViewModel viewModel;
  final VoidCallback onGoHome;
  final VoidCallback onGoRefer;
  final VoidCallback onGoWallet;
  final VoidCallback onGoProfile;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final snapshot = viewModel.snapshot;
        final haptics = snapshot.profile.hapticsEnabled;
        final daily = viewModel.dailyTasks;
        final milestones = viewModel.milestoneTasks;
        final pm = context.pm;

        return SafeArea(
          child: CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Tasks & Rewards',
                                style: Theme.of(context).textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Complete missions while playing to multiply coins',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        CoinPill(
                          coins: snapshot.coinBalance,
                          onTap: onGoWallet,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _DailyStreakCard(
                      streakDay: snapshot.checkIn.streakDay,
                      canClaimToday: viewModel.canClaimCheckInToday,
                      nextReward: viewModel.nextCheckInReward,
                      onClaim: () async {
                        Haptics.medium(haptics);
                        final res = await viewModel.claimDailyCheckIn();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(res.message)),
                        );
                      },
                    ),
                    const SizedBox(height: 22),
                    SectionHeader(
                      title: 'Daily Missions',
                      subtitle: 'Resets automatically every calendar day',
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: pm.mintText.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          '${daily.where((t) => t.isClaimed).length}/${daily.length} Done',
                          style: TextStyle(
                            color: pm.mintText,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...daily.map(
                      (task) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _TaskCard(
                          task: task,
                          onClaim: () => _handleClaim(context, task, haptics),
                          onAction: () => _routeForTask(task.actionTarget),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const SectionHeader(
                      title: 'Milestone Bonuses',
                      subtitle: 'High-value lifetime achievements',
                    ),
                    const SizedBox(height: 12),
                    ...milestones.map(
                      (task) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _TaskCard(
                          task: task,
                          onClaim: () => _handleClaim(context, task, haptics),
                          onAction: () => _routeForTask(task.actionTarget),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleClaim(
    BuildContext context,
    TaskItem task,
    bool haptics,
  ) async {
    Haptics.medium(haptics);
    final result = await viewModel.claimTask(task.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
  }

  void _routeForTask(TaskActionTarget target) {
    switch (target) {
      case TaskActionTarget.referFriend:
        onGoRefer();
      case TaskActionTarget.completeProfile:
        onGoProfile();
      case TaskActionTarget.anyGame:
      case TaskActionTarget.arcadeScore:
      case TaskActionTarget.puzzleWin:
      case TaskActionTarget.luckPlay:
      case TaskActionTarget.playAllSeven:
      case TaskActionTarget.earn500:
        onGoHome();
    }
  }
}

class _DailyStreakCard extends StatelessWidget {
  const _DailyStreakCard({
    required this.streakDay,
    required this.canClaimToday,
    required this.nextReward,
    required this.onClaim,
  });

  final int streakDay;
  final bool canClaimToday;
  final int nextReward;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final pm = context.pm;
    final activeIndex = streakDay % 7;

    return MintSurfaceCard(
      borderColor: pm.goldText.withValues(alpha: 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              ExcludeSemantics(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.local_fire_department_rounded,
                    color: Color(0xFF3E2200),
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '7-Day Check-In Streak',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      streakDay == 0
                          ? 'Start your streak today for +$nextReward Coins'
                          : '$streakDay day streak active • Keep it going!',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List<Widget>.generate(7, (index) {
                final reward = AppConstants.dailyCheckInRewards[index];
                final isClaimed = index < streakDay;
                final isNext = canClaimToday && index == activeIndex;
                final stateLabel = isClaimed
                    ? 'Claimed'
                    : isNext
                        ? 'Ready to claim'
                        : 'Locked';

                return Semantics(
                  label: 'Day ${index + 1}, +$reward coins, $stateLabel',
                  child: ExcludeSemantics(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 68),
                      child: Container(
                        margin: EdgeInsets.only(right: index == 6 ? 0 : 8),
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isClaimed
                              ? pm.mintText.withValues(alpha: 0.14)
                              : isNext
                                  ? pm.goldText.withValues(alpha: 0.14)
                                  : pm.elevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isClaimed
                                ? pm.mintText
                                : isNext
                                    ? pm.goldText
                                    : pm.stroke,
                            width: isNext ? 1.6 : 1,
                          ),
                        ),
                        child: Column(
                          children: <Widget>[
                            Text(
                              'Day ${index + 1}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: pm.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Icon(
                              isClaimed
                                  ? Icons.check_circle_rounded
                                  : index == 6
                                      ? Icons.card_giftcard_rounded
                                      : Icons.monetization_on_rounded,
                              size: 20,
                              color: isClaimed ? pm.mintText : pm.goldText,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '+$reward',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: isClaimed ? pm.mintText : pm.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: canClaimToday ? onClaim : null,
              icon: Icon(
                canClaimToday
                    ? Icons.bolt_rounded
                    : Icons.check_circle_outline_rounded,
              ),
              label: Text(
                canClaimToday
                    ? 'Claim Day ${activeIndex + 1} Bonus (+$nextReward Coins)'
                    : 'Today\'s Bonus Claimed ✓',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.onClaim,
    required this.onAction,
  });

  final TaskItem task;
  final VoidCallback onClaim;
  final VoidCallback onAction;

  IconData _iconFor(TaskActionTarget target) {
    switch (target) {
      case TaskActionTarget.anyGame:
        return Icons.sports_esports_rounded;
      case TaskActionTarget.arcadeScore:
        return Icons.speed_rounded;
      case TaskActionTarget.puzzleWin:
        return Icons.psychology_rounded;
      case TaskActionTarget.luckPlay:
        return Icons.casino_rounded;
      case TaskActionTarget.referFriend:
        return Icons.group_add_rounded;
      case TaskActionTarget.completeProfile:
        return Icons.verified_user_rounded;
      case TaskActionTarget.playAllSeven:
        return Icons.explore_rounded;
      case TaskActionTarget.earn500:
        return Icons.workspace_premium_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pm = context.pm;
    final theme = Theme.of(context);
    final accent = task.isClaimed
        ? pm.mintText
        : task.isClaimable
            ? pm.goldText
            : theme.colorScheme.primary;

    return MintSurfaceCard(
      borderColor:
          task.isClaimable ? pm.goldText.withValues(alpha: 0.7) : pm.stroke,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              ExcludeSemantics(
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(_iconFor(task.actionTarget), color: accent),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(task.title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(task.description, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                label: 'Reward ${task.rewardCoins} coins',
                child: ExcludeSemantics(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.coinGold
                          .withValues(alpha: pm.isDark ? 0.16 : 0.22),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '+${task.rewardCoins} 🪙',
                      style: TextStyle(
                        color: pm.goldText,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: task.progressRatio,
                        minHeight: 7,
                        semanticsLabel: '${task.title} progress',
                        semanticsValue: '${task.progress} of ${task.target}',
                        backgroundColor: pm.elevated,
                        valueColor: AlwaysStoppedAnimation<Color>(accent),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Progress: ${task.progress} / ${task.target}',
                      style: theme.textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (task.isClaimed)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: pm.mintText.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Claimed ✓',
                    style: TextStyle(
                      color: pm.mintText,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                )
              else if (task.isClaimable)
                Semantics(
                  button: true,
                  label: 'Claim ${task.rewardCoins} coins for ${task.title}',
                  child: FilledButton(
                    onPressed: onClaim,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.coinGold,
                      foregroundColor: const Color(0xFF281900),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                    child: const Text('Claim'),
                  ),
                )
              else
                Semantics(
                  button: true,
                  label: 'Go to ${task.title}',
                  child: OutlinedButton(
                    onPressed: onAction,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Go'),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
