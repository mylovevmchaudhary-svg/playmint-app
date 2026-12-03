import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/app_state_snapshot.dart';
import '../../domain/models/game_info.dart';
import '../../domain/models/referral_entry.dart';
import '../../domain/models/task_item.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/models/wallet_transaction.dart';
import '../services/local_storage_service.dart';
import '../services/seed_factory.dart';

/// Generic action response with success state, message, and optional payload.
class ActionResult<T> {
  const ActionResult.success(this.message, {this.data}) : ok = true;
  const ActionResult.failure(this.message)
      : ok = false,
        data = null;

  final bool ok;
  final String message;
  final T? data;
}

/// Summary returned to a game screen after recording a completed round.
class GameOutcomeSummary {
  const GameOutcomeSummary({
    required this.coinsEarned,
    required this.isNewHighScore,
    required this.newlyCompletedTaskTitles,
    required this.bonusTicketEarned,
  });

  final int coinsEarned;
  final bool isNewHighScore;
  final List<String> newlyCompletedTaskTitles;
  final bool bonusTicketEarned;
}

/// Single source of truth managing coins, 7-game stats, tasks, referrals, and wallet ledger.
class PlayMintRepository extends ChangeNotifier {
  PlayMintRepository({
    required StorageService storageService,
    DateTime Function()? clock,
  })  : _storage = storageService,
        _clock = clock ?? DateTime.now;

  final StorageService _storage;
  final DateTime Function() _clock;

  late AppStateSnapshot _snapshot;
  bool _initialized = false;
  int _nonLuckGamesSinceBonusTicket = 0;

  AppStateSnapshot get snapshot => _snapshot;
  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    final stored = await _storage.readJson(AppConstants.storageKey);
    if (stored != null) {
      _snapshot = AppStateSnapshot.fromJson(stored);
      if (_snapshot.tasks.isEmpty) {
        _snapshot = _snapshot.copyWith(
          tasks: <TaskItem>[
            ...SeedFactory.buildDailyTasks(),
            ...SeedFactory.buildMilestoneTasks(),
          ],
        );
      }
    } else {
      _snapshot = SeedFactory.createInitialSnapshot(now: _clock());
      await _persist();
    }

    await _rolloverIfNewDay(_clock());
    _initialized = true;
    notifyListeners();
  }

  Future<void> _rolloverIfNewDay(DateTime now) async {
    final todayIso = Formatters.isoDate(now);
    if (_snapshot.lastActiveDateIso == todayIso) return;

    final milestones = _snapshot.tasks
        .where((t) => t.kind == TaskKind.milestone)
        .toList();
    final freshDaily = SeedFactory.buildDailyTasks();

    // Reset streak if user missed more than 1 day since last claim.
    var updatedCheckIn = _snapshot.checkIn;
    if (updatedCheckIn.lastClaimDateIso.isNotEmpty) {
      final lastDate = DateTime.tryParse(updatedCheckIn.lastClaimDateIso);
      if (lastDate != null) {
        final todayDate = DateTime(now.year, now.month, now.day);
        final lastDay = DateTime(lastDate.year, lastDate.month, lastDate.day);
        if (todayDate.difference(lastDay).inDays > 1) {
          updatedCheckIn = updatedCheckIn.copyWith(streakDay: 0);
        }
      }
    }

    _snapshot = _snapshot.copyWith(
      todayEarnedCoins: 0,
      lastActiveDateIso: todayIso,
      spinTickets: math.max(
        _snapshot.spinTickets,
        AppConstants.defaultDailySpins,
      ),
      scratchTickets: math.max(
        _snapshot.scratchTickets,
        AppConstants.defaultDailyScratches,
      ),
      checkIn: updatedCheckIn,
      tasks: <TaskItem>[...freshDaily, ...milestones],
    );
    await _persist();
  }

  /// Records a completed game session, updates balance, tasks, stats, and tickets.
  Future<GameOutcomeSummary> recordGameOutcome({
    required GameId gameId,
    required int score,
    required int coinsEarned,
    required bool won,
  }) async {
    final now = _clock();
    await _rolloverIfNewDay(now);

    final safeCoins = math.max(0, coinsEarned);
    final info = GameCatalog.byId(gameId);
    final prevStat = _snapshot.statFor(gameId);
    final isNewHighScore = score > 0 && score > prevStat.highScore;

    final updatedStats = Map<String, GameStat>.from(_snapshot.gameStats);
    updatedStats[gameId.key] = prevStat.copyWith(
      plays: prevStat.plays + 1,
      highScore: math.max(prevStat.highScore, score),
      totalCoinsEarned: prevStat.totalCoinsEarned + safeCoins,
    );

    var spinTickets = _snapshot.spinTickets;
    var scratchTickets = _snapshot.scratchTickets;
    var bonusTicketEarned = false;

    if (gameId == GameId.spinWin && spinTickets > 0) {
      spinTickets -= 1;
    } else if (gameId == GameId.scratchGold && scratchTickets > 0) {
      scratchTickets -= 1;
    } else if (gameId != GameId.spinWin && gameId != GameId.scratchGold) {
      _nonLuckGamesSinceBonusTicket += 1;
      if (_nonLuckGamesSinceBonusTicket >= 2) {
        _nonLuckGamesSinceBonusTicket = 0;
        spinTickets += 1;
        scratchTickets += 1;
        bonusTicketEarned = true;
      }
    }

    final updatedTransactions = List<WalletTransaction>.from(
      _snapshot.transactions,
    );
    if (safeCoins > 0) {
      updatedTransactions.insert(
        0,
        WalletTransaction(
          id: 'tx_${now.microsecondsSinceEpoch}',
          title: '${info.title} Reward',
          subtitle: score > 0 ? 'Score: $score pts' : 'Match completed',
          amountCoins: safeCoins,
          type: TransactionType.gameWin,
          status: TransactionStatus.completed,
          createdAt: now,
        ),
      );
    }

    final newLifetime = _snapshot.lifetimeEarnedCoins + safeCoins;
    final distinctPlayedCount = _countDistinctPlayed(updatedStats);

    final newlyCompleted = <String>[];
    final updatedTasks = _snapshot.tasks.map((task) {
      final wasCompleted = task.isCompleted;
      var nextProgress = task.progress;

      if (task.kind == TaskKind.daily) {
        switch (task.id) {
          case 'daily_first_play':
          case 'daily_arcade_grinder':
            nextProgress = (task.progress + 1).clamp(0, task.target);
          case 'daily_high_scorer':
            if ((gameId == GameId.skyCatcher || gameId == GameId.tapBlitz) &&
                score >= 60) {
              nextProgress = task.target;
            }
          case 'daily_brain_win':
            if ((gameId == GameId.mindMatch || gameId == GameId.mathBlitz) &&
                won) {
              nextProgress = task.target;
            }
          case 'daily_luck_spinner':
            if (gameId == GameId.spinWin || gameId == GameId.scratchGold) {
              nextProgress = (task.progress + 1).clamp(0, task.target);
            }
        }
      } else {
        nextProgress = _milestoneProgress(
          task: task,
          profile: _snapshot.profile,
          distinctGames: distinctPlayedCount,
          lifetimeCoins: newLifetime,
          referralsCount: _snapshot.referrals.length,
        );
      }

      final updated = task.copyWith(progress: nextProgress);
      if (!wasCompleted && updated.isCompleted) {
        newlyCompleted.add(updated.title);
      }
      return updated;
    }).toList();

    _snapshot = _snapshot.copyWith(
      coinBalance: _snapshot.coinBalance + safeCoins,
      lifetimeEarnedCoins: newLifetime,
      todayEarnedCoins: _snapshot.todayEarnedCoins + safeCoins,
      spinTickets: spinTickets,
      scratchTickets: scratchTickets,
      gameStats: updatedStats,
      tasks: updatedTasks,
      transactions: updatedTransactions,
    );

    await _persist();
    notifyListeners();

    return GameOutcomeSummary(
      coinsEarned: safeCoins,
      isNewHighScore: isNewHighScore,
      newlyCompletedTaskTitles: newlyCompleted,
      bonusTicketEarned: bonusTicketEarned,
    );
  }

  /// Grants extra tickets for Spin & Win or Scratch Gold when user runs out.
  Future<void> rechargeTickets(GameId gameId, {int amount = 2}) async {
    if (gameId == GameId.spinWin) {
      _snapshot = _snapshot.copyWith(
        spinTickets: _snapshot.spinTickets + amount,
      );
    } else if (gameId == GameId.scratchGold) {
      _snapshot = _snapshot.copyWith(
        scratchTickets: _snapshot.scratchTickets + amount,
      );
    }
    await _persist();
    notifyListeners();
  }

  /// Claims today's streak check-in reward.
  Future<ActionResult<int>> claimDailyCheckIn() async {
    final now = _clock();
    await _rolloverIfNewDay(now);
    final todayIso = Formatters.isoDate(now);

    if (!_snapshot.checkIn.canClaimToday(todayIso)) {
      return const ActionResult<int>.failure(
        'Today\'s check-in bonus is already claimed. Come back tomorrow!',
      );
    }

    final currentDayIndex = _snapshot.checkIn.streakDay % 7;
    final reward = AppConstants.dailyCheckInRewards[currentDayIndex];
    final nextStreak = currentDayIndex + 1;

    final updatedTransactions = List<WalletTransaction>.from(
      _snapshot.transactions,
    )..insert(
        0,
        WalletTransaction(
          id: 'tx_checkin_${now.microsecondsSinceEpoch}',
          title: 'Daily Check-In Day $nextStreak',
          subtitle: '7-day streak bonus',
          amountCoins: reward,
          type: TransactionType.checkInBonus,
          status: TransactionStatus.completed,
          createdAt: now,
        ),
      );

    final newLifetime = _snapshot.lifetimeEarnedCoins + reward;
    final updatedTasks = _recomputeMilestoneTasks(
      _snapshot.tasks,
      lifetimeCoins: newLifetime,
    );

    _snapshot = _snapshot.copyWith(
      coinBalance: _snapshot.coinBalance + reward,
      lifetimeEarnedCoins: newLifetime,
      todayEarnedCoins: _snapshot.todayEarnedCoins + reward,
      checkIn: DailyCheckInState(
        streakDay: nextStreak,
        lastClaimDateIso: todayIso,
      ),
      tasks: updatedTasks,
      transactions: updatedTransactions,
    );

    await _persist();
    notifyListeners();

    return ActionResult<int>.success(
      'Day $nextStreak streak claimed! +$reward Coins added.',
      data: reward,
    );
  }

  /// Claims a completed daily or milestone task reward.
  Future<ActionResult<int>> claimTask(String taskId) async {
    final now = _clock();
    final idx = _snapshot.tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) {
      return const ActionResult<int>.failure('Task not found.');
    }
    final task = _snapshot.tasks[idx];
    if (task.isClaimed) {
      return const ActionResult<int>.failure('Reward already claimed.');
    }
    if (!task.isCompleted) {
      return const ActionResult<int>.failure(
        'Complete the mission objective first to unlock this reward.',
      );
    }

    final tasksCopy = List<TaskItem>.from(_snapshot.tasks);
    tasksCopy[idx] = task.copyWith(isClaimed: true);

    final newLifetime = _snapshot.lifetimeEarnedCoins + task.rewardCoins;
    final updatedTasks = _recomputeMilestoneTasks(
      tasksCopy,
      lifetimeCoins: newLifetime,
    );

    final updatedTransactions = List<WalletTransaction>.from(
      _snapshot.transactions,
    )..insert(
        0,
        WalletTransaction(
          id: 'tx_task_${now.microsecondsSinceEpoch}',
          title: task.title,
          subtitle: 'Mission reward claimed',
          amountCoins: task.rewardCoins,
          type: TransactionType.taskReward,
          status: TransactionStatus.completed,
          createdAt: now,
        ),
      );

    _snapshot = _snapshot.copyWith(
      coinBalance: _snapshot.coinBalance + task.rewardCoins,
      lifetimeEarnedCoins: newLifetime,
      todayEarnedCoins: _snapshot.todayEarnedCoins + task.rewardCoins,
      tasks: updatedTasks,
      transactions: updatedTransactions,
    );

    await _persist();
    notifyListeners();

    return ActionResult<int>.success(
      'Claimed +${task.rewardCoins} Coins from "${task.title}"!',
      data: task.rewardCoins,
    );
  }

  /// Applies a friend's invite/promo code once to earn the welcome referral bonus.
  Future<ActionResult<int>> applyReferralCode(String rawCode) async {
    final code = rawCode.trim().toUpperCase();
    if (code.length < 5 || !RegExp(r'^[A-Z0-9]+$').hasMatch(code)) {
      return const ActionResult<int>.failure(
        'Enter a valid alphanumeric referral code (min 5 characters).',
      );
    }
    if (_snapshot.profile.appliedReferralCode != null) {
      return ActionResult<int>.failure(
        'You have already applied code ${_snapshot.profile.appliedReferralCode}.',
      );
    }
    if (code == _snapshot.profile.referralCode.toUpperCase()) {
      return const ActionResult<int>.failure(
        'You cannot apply your own referral code.',
      );
    }

    final now = _clock();
    const reward = AppConstants.referralWelcomeBonusCoins;
    final newLifetime = _snapshot.lifetimeEarnedCoins + reward;

    final updatedTasks = _snapshot.tasks.map((task) {
      if (task.id == 'milestone_refer_one') {
        return task.copyWith(progress: task.target);
      }
      if (task.id == 'milestone_500_coins') {
        return task.copyWith(progress: newLifetime.clamp(0, task.target));
      }
      return task;
    }).toList();

    final updatedTransactions = List<WalletTransaction>.from(
      _snapshot.transactions,
    )..insert(
        0,
        WalletTransaction(
          id: 'tx_ref_apply_${now.microsecondsSinceEpoch}',
          title: 'Referral Code Bonus ($code)',
          subtitle: 'Welcome invite credit',
          amountCoins: reward,
          type: TransactionType.referralBonus,
          status: TransactionStatus.completed,
          createdAt: now,
        ),
      );

    _snapshot = _snapshot.copyWith(
      profile: _snapshot.profile.copyWith(appliedReferralCode: code),
      coinBalance: _snapshot.coinBalance + reward,
      lifetimeEarnedCoins: newLifetime,
      todayEarnedCoins: _snapshot.todayEarnedCoins + reward,
      tasks: updatedTasks,
      transactions: updatedTransactions,
    );

    await _persist();
    notifyListeners();

    return const ActionResult<int>.success(
      'Code applied! +$reward Coins added to your wallet.',
      data: reward,
    );
  }

  /// Adds a simulated/demo friend referral credit for testing referral rewards and milestones.
  Future<ActionResult<int>> recordFriendReferral({String? friendName}) async {
    final now = _clock();
    const sampleNames = <String>[
      'Rohan Verma',
      'Priya Nair',
      'Kabir Shah',
      'Ananya Joshi',
      'Vikram Patel',
      'Meera Iyer',
    ];
    final nextName = friendName ??
        sampleNames[_snapshot.referrals.length % sampleNames.length];
    const bonus = AppConstants.referralSenderBonusCoins;

    final newFriend = ReferralFriend(
      id: 'ref_${now.microsecondsSinceEpoch}',
      name: nextName,
      joinedAt: now,
      bonusCoins: bonus,
      gamesPlayed: 3 + (_snapshot.referrals.length % 5),
    );

    final updatedReferrals = <ReferralFriend>[
      newFriend,
      ..._snapshot.referrals,
    ];
    final newLifetime = _snapshot.lifetimeEarnedCoins + bonus;

    final updatedTasks = _recomputeMilestoneTasks(
      _snapshot.tasks,
      lifetimeCoins: newLifetime,
      referralsCount: updatedReferrals.length,
    );

    final updatedTransactions = List<WalletTransaction>.from(
      _snapshot.transactions,
    )..insert(
        0,
        WalletTransaction(
          id: 'tx_ref_friend_${now.microsecondsSinceEpoch}',
          title: 'Invited $nextName',
          subtitle: 'Friend joined & played first game',
          amountCoins: bonus,
          type: TransactionType.referralBonus,
          status: TransactionStatus.completed,
          createdAt: now,
        ),
      );

    _snapshot = _snapshot.copyWith(
      coinBalance: _snapshot.coinBalance + bonus,
      lifetimeEarnedCoins: newLifetime,
      todayEarnedCoins: _snapshot.todayEarnedCoins + bonus,
      referrals: updatedReferrals,
      tasks: updatedTasks,
      transactions: updatedTransactions,
    );

    await _persist();
    notifyListeners();

    return ActionResult<int>.success(
      '$nextName joined via your invite! +$bonus Coins credited.',
      data: bonus,
    );
  }

  /// Claims a referral tier milestone chest once enough friends have joined.
  Future<ActionResult<int>> claimReferralMilestone(String milestoneId) async {
    final milestone = ReferralMilestone.catalog.firstWhere(
      (m) => m.id == milestoneId,
      orElse: () => const ReferralMilestone(
        id: '',
        requiredFriends: 999,
        rewardCoins: 0,
        title: '',
      ),
    );
    if (milestone.id.isEmpty) {
      return const ActionResult<int>.failure('Milestone not found.');
    }
    if (_snapshot.claimedReferralMilestones.contains(milestoneId)) {
      return const ActionResult<int>.failure('Milestone already claimed.');
    }
    if (_snapshot.referrals.length < milestone.requiredFriends) {
      return ActionResult<int>.failure(
        'Invite ${milestone.requiredFriends - _snapshot.referrals.length} more friend(s) to unlock.',
      );
    }

    final now = _clock();
    final newLifetime = _snapshot.lifetimeEarnedCoins + milestone.rewardCoins;
    final updatedClaimed = <String>[
      ..._snapshot.claimedReferralMilestones,
      milestoneId,
    ];
    final updatedTasks = _recomputeMilestoneTasks(
      _snapshot.tasks,
      lifetimeCoins: newLifetime,
    );
    final updatedTransactions = List<WalletTransaction>.from(
      _snapshot.transactions,
    )..insert(
        0,
        WalletTransaction(
          id: 'tx_ref_tier_${now.microsecondsSinceEpoch}',
          title: 'Referral Tier: ${milestone.title}',
          subtitle: '${milestone.requiredFriends} friends milestone',
          amountCoins: milestone.rewardCoins,
          type: TransactionType.referralBonus,
          status: TransactionStatus.completed,
          createdAt: now,
        ),
      );

    _snapshot = _snapshot.copyWith(
      coinBalance: _snapshot.coinBalance + milestone.rewardCoins,
      lifetimeEarnedCoins: newLifetime,
      todayEarnedCoins: _snapshot.todayEarnedCoins + milestone.rewardCoins,
      claimedReferralMilestones: updatedClaimed,
      tasks: updatedTasks,
      transactions: updatedTransactions,
    );

    await _persist();
    notifyListeners();

    return ActionResult<int>.success(
      '${milestone.title} unlocked! +${milestone.rewardCoins} Coins added.',
      data: milestone.rewardCoins,
    );
  }

  /// Submits a withdrawal request if balance, minimum, and account details pass validation.
  Future<ActionResult<WalletTransaction>> requestWithdrawal({
    required int coinsAmount,
    required PayoutMethod method,
    required String account,
  }) async {
    final trimmedAccount = account.trim();
    if (coinsAmount < AppConstants.minWithdrawalCoins) {
      const minInr = AppConstants.minWithdrawalCoins ~/ AppConstants.coinsPerInr;
      return const ActionResult<WalletTransaction>.failure(
        'Minimum withdrawal is ${AppConstants.minWithdrawalCoins} Coins (₹$minInr).',
      );
    }
    if (coinsAmount > _snapshot.coinBalance) {
      return const ActionResult<WalletTransaction>.failure(
        'Insufficient coin balance for this withdrawal.',
      );
    }
    if (trimmedAccount.length < 4) {
      return const ActionResult<WalletTransaction>.failure(
        'Please enter valid payout account details.',
      );
    }
    if (method == PayoutMethod.upi && !trimmedAccount.contains('@')) {
      return const ActionResult<WalletTransaction>.failure(
        'Enter a valid UPI ID containing "@" (e.g. player@okaxis).',
      );
    }
    if (method == PayoutMethod.giftVoucher && !trimmedAccount.contains('@')) {
      return const ActionResult<WalletTransaction>.failure(
        'Enter a valid email address for gift voucher delivery.',
      );
    }

    final now = _clock();
    final tx = WalletTransaction(
      id: 'tx_wd_${now.microsecondsSinceEpoch}',
      title: '${method.label} Withdrawal',
      subtitle: 'To $trimmedAccount • ${Formatters.inrFromCoins(coinsAmount)}',
      amountCoins: -coinsAmount,
      type: TransactionType.withdrawal,
      status: TransactionStatus.processing,
      createdAt: now,
      payoutMethod: method,
      destinationAccount: trimmedAccount,
    );

    final updatedTransactions = List<WalletTransaction>.from(
      _snapshot.transactions,
    )..insert(0, tx);

    _snapshot = _snapshot.copyWith(
      coinBalance: _snapshot.coinBalance - coinsAmount,
      totalWithdrawnCoins: _snapshot.totalWithdrawnCoins + coinsAmount,
      transactions: updatedTransactions,
    );

    await _persist();
    notifyListeners();

    return ActionResult<WalletTransaction>.success(
      'Withdrawal of ${Formatters.inrFromCoins(coinsAmount)} submitted via ${method.label}!',
      data: tx,
    );
  }

  /// Updates user profile identity and payout UPI ID.
  Future<ActionResult<void>> updateProfile({
    required String displayName,
    required String handle,
    required String avatarEmoji,
    required String upiId,
  }) async {
    final cleanName = displayName.trim();
    if (cleanName.length < 2) {
      return const ActionResult<void>.failure(
        'Display name must be at least 2 characters.',
      );
    }

    var cleanHandle = handle.trim();
    if (cleanHandle.isEmpty) {
      cleanHandle = '@${cleanName.toLowerCase().replaceAll(' ', '_')}';
    } else if (!cleanHandle.startsWith('@')) {
      cleanHandle = '@$cleanHandle';
    }

    final updatedProfile = _snapshot.profile.copyWith(
      displayName: cleanName,
      handle: cleanHandle,
      avatarEmoji: avatarEmoji,
      upiId: upiId.trim(),
    );

    final updatedTasks = _recomputeMilestoneTasks(
      _snapshot.tasks,
      profile: updatedProfile,
    );

    _snapshot = _snapshot.copyWith(
      profile: updatedProfile,
      tasks: updatedTasks,
    );
    await _persist();
    notifyListeners();
    return const ActionResult<void>.success('Profile updated!');
  }

  /// Persists user preference toggles (theme, haptics, sound cues, notifications).
  Future<void> updateSettings({
    bool? hapticsEnabled,
    bool? soundEffectsEnabled,
    bool? notificationsEnabled,
    bool? isDarkMode,
  }) async {
    _snapshot = _snapshot.copyWith(
      profile: _snapshot.profile.copyWith(
        hapticsEnabled: hapticsEnabled,
        soundEffectsEnabled: soundEffectsEnabled,
        notificationsEnabled: notificationsEnabled,
        isDarkMode: isDarkMode,
      ),
    );
    await _persist();
    notifyListeners();
  }

  /// Resets local progress back to a fresh starter state.
  Future<void> resetAllData() async {
    await _storage.remove(AppConstants.storageKey);
    _nonLuckGamesSinceBonusTicket = 0;
    _snapshot = SeedFactory.createInitialSnapshot(now: _clock());
    await _persist();
    notifyListeners();
  }

  int _countDistinctPlayed(Map<String, GameStat> stats) {
    var count = 0;
    for (final game in GameCatalog.all) {
      if ((stats[game.id.key]?.plays ?? 0) > 0) {
        count++;
      }
    }
    return count;
  }

  List<TaskItem> _recomputeMilestoneTasks(
    List<TaskItem> tasks, {
    UserProfile? profile,
    int? lifetimeCoins,
    int? referralsCount,
  }) {
    final activeProfile = profile ?? _snapshot.profile;
    final activeLifetime = lifetimeCoins ?? _snapshot.lifetimeEarnedCoins;
    final activeReferrals = referralsCount ?? _snapshot.referrals.length;
    final distinctGames = _snapshot.distinctGamesPlayed;

    return tasks.map((task) {
      if (task.kind != TaskKind.milestone) return task;
      final progress = _milestoneProgress(
        task: task,
        profile: activeProfile,
        distinctGames: distinctGames,
        lifetimeCoins: activeLifetime,
        referralsCount: activeReferrals,
      );
      return task.copyWith(progress: progress);
    }).toList();
  }

  int _milestoneProgress({
    required TaskItem task,
    required UserProfile profile,
    required int distinctGames,
    required int lifetimeCoins,
    required int referralsCount,
  }) {
    switch (task.id) {
      case 'milestone_profile':
        return profile.isProfileComplete ? 1 : 0;
      case 'milestone_refer_one':
        return (referralsCount > 0 || profile.appliedReferralCode != null)
            ? 1
            : 0;
      case 'milestone_all_7':
        return distinctGames.clamp(0, task.target);
      case 'milestone_500_coins':
        return lifetimeCoins.clamp(0, task.target);
      default:
        return task.progress;
    }
  }

  Future<void> _persist() async {
    await _storage.writeJson(AppConstants.storageKey, _snapshot.toJson());
  }
}
