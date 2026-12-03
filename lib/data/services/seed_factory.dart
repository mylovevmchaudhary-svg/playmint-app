import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/app_state_snapshot.dart';
import '../../domain/models/game_info.dart';
import '../../domain/models/referral_entry.dart';
import '../../domain/models/task_item.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/models/wallet_transaction.dart';

/// Builds fresh starter state, default daily tasks, and milestone definitions.
class SeedFactory {
  const SeedFactory._();

  static List<TaskItem> buildDailyTasks() {
    return const <TaskItem>[
      TaskItem(
        id: 'daily_first_play',
        title: 'First Match Bonus',
        description: 'Play any 1 mini-game today',
        rewardCoins: 30,
        progress: 0,
        target: 1,
        isClaimed: false,
        kind: TaskKind.daily,
        actionTarget: TaskActionTarget.anyGame,
      ),
      TaskItem(
        id: 'daily_arcade_grinder',
        title: 'Game Marathon',
        description: 'Complete 3 mini-games today',
        rewardCoins: 75,
        progress: 0,
        target: 3,
        isClaimed: false,
        kind: TaskKind.daily,
        actionTarget: TaskActionTarget.anyGame,
      ),
      TaskItem(
        id: 'daily_high_scorer',
        title: 'Arcade Sharpshooter',
        description: 'Score 60+ in Sky Catcher or Tap Blitz',
        rewardCoins: 90,
        progress: 0,
        target: 1,
        isClaimed: false,
        kind: TaskKind.daily,
        actionTarget: TaskActionTarget.arcadeScore,
      ),
      TaskItem(
        id: 'daily_brain_win',
        title: 'Brainiac Streak',
        description: 'Win a round of Mind Match or Math Blitz',
        rewardCoins: 65,
        progress: 0,
        target: 1,
        isClaimed: false,
        kind: TaskKind.daily,
        actionTarget: TaskActionTarget.puzzleWin,
      ),
      TaskItem(
        id: 'daily_luck_spinner',
        title: 'Lucky Roller',
        description: 'Play Spin & Win or Scratch Gold twice',
        rewardCoins: 50,
        progress: 0,
        target: 2,
        isClaimed: false,
        kind: TaskKind.daily,
        actionTarget: TaskActionTarget.luckPlay,
      ),
    ];
  }

  static List<TaskItem> buildMilestoneTasks() {
    return const <TaskItem>[
      TaskItem(
        id: 'milestone_profile',
        title: 'Verify Payout Profile',
        description: 'Save your display name & UPI ID in Profile',
        rewardCoins: 50,
        progress: 0,
        target: 1,
        isClaimed: false,
        kind: TaskKind.milestone,
        actionTarget: TaskActionTarget.completeProfile,
      ),
      TaskItem(
        id: 'milestone_refer_one',
        title: 'Invite Your First Friend',
        description: 'Refer a friend or apply a referral code',
        rewardCoins: 100,
        progress: 0,
        target: 1,
        isClaimed: false,
        kind: TaskKind.milestone,
        actionTarget: TaskActionTarget.referFriend,
      ),
      TaskItem(
        id: 'milestone_all_7',
        title: 'PlayMint Explorer',
        description: 'Try all 7 mini-games at least once',
        rewardCoins: 200,
        progress: 0,
        target: 7,
        isClaimed: false,
        kind: TaskKind.milestone,
        actionTarget: TaskActionTarget.playAllSeven,
      ),
      TaskItem(
        id: 'milestone_500_coins',
        title: 'Silver Club Achiever',
        description: 'Reach 500 lifetime earned coins',
        rewardCoins: 120,
        progress: 150,
        target: 500,
        isClaimed: false,
        kind: TaskKind.milestone,
        actionTarget: TaskActionTarget.earn500,
      ),
    ];
  }

  static AppStateSnapshot createInitialSnapshot({DateTime? now}) {
    final current = now ?? DateTime.now();
    final todayIso = Formatters.isoDate(current);
    final initialStats = <String, GameStat>{
      for (final game in GameCatalog.all) game.id.key: GameStat.empty,
    };

    return AppStateSnapshot(
      profile: UserProfile(
        displayName: 'Aarav Player',
        handle: '@aarav_mint',
        avatarEmoji: '🦊',
        upiId: '',
        referralCode: 'MINT4829',
        appliedReferralCode: null,
        hapticsEnabled: true,
        soundEffectsEnabled: true,
        notificationsEnabled: true,
        isDarkMode: true,
        joinedAt: current,
      ),
      coinBalance: 150,
      lifetimeEarnedCoins: 150,
      totalWithdrawnCoins: 0,
      todayEarnedCoins: 150,
      lastActiveDateIso: todayIso,
      spinTickets: AppConstants.defaultDailySpins,
      scratchTickets: AppConstants.defaultDailyScratches,
      checkIn: const DailyCheckInState(
        streakDay: 0,
        lastClaimDateIso: '',
      ),
      gameStats: initialStats,
      tasks: <TaskItem>[
        ...buildDailyTasks(),
        ...buildMilestoneTasks(),
      ],
      transactions: <WalletTransaction>[
        WalletTransaction(
          id: 'tx_welcome_bonus',
          title: 'Welcome Joining Bonus',
          subtitle: 'PlayMint starter reward',
          amountCoins: 150,
          type: TransactionType.taskReward,
          status: TransactionStatus.completed,
          createdAt: current,
        ),
      ],
      referrals: const <ReferralFriend>[],
      claimedReferralMilestones: const <String>[],
    );
  }
}
