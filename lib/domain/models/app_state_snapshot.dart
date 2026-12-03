import 'game_info.dart';
import 'referral_entry.dart';
import 'task_item.dart';
import 'user_profile.dart';
import 'wallet_transaction.dart';

/// Complete persisted application state snapshot.
class AppStateSnapshot {
  const AppStateSnapshot({
    required this.profile,
    required this.coinBalance,
    required this.lifetimeEarnedCoins,
    required this.totalWithdrawnCoins,
    required this.todayEarnedCoins,
    required this.lastActiveDateIso,
    required this.spinTickets,
    required this.scratchTickets,
    required this.checkIn,
    required this.gameStats,
    required this.tasks,
    required this.transactions,
    required this.referrals,
    required this.claimedReferralMilestones,
  });

  final UserProfile profile;
  final int coinBalance;
  final int lifetimeEarnedCoins;
  final int totalWithdrawnCoins;
  final int todayEarnedCoins;
  final String lastActiveDateIso;
  final int spinTickets;
  final int scratchTickets;
  final DailyCheckInState checkIn;
  final Map<String, GameStat> gameStats;
  final List<TaskItem> tasks;
  final List<WalletTransaction> transactions;
  final List<ReferralFriend> referrals;
  final List<String> claimedReferralMilestones;

  int get totalGamesPlayed {
    var total = 0;
    for (final stat in gameStats.values) {
      total += stat.plays;
    }
    return total;
  }

  int get distinctGamesPlayed {
    var count = 0;
    for (final game in GameCatalog.all) {
      final stat = gameStats[game.id.key];
      if (stat != null && stat.plays > 0) {
        count++;
      }
    }
    return count;
  }

  int get pendingWithdrawalCoins {
    var total = 0;
    for (final tx in transactions) {
      if (tx.type == TransactionType.withdrawal &&
          tx.status == TransactionStatus.processing) {
        total += tx.amountCoins.abs();
      }
    }
    return total;
  }

  GameStat statFor(GameId id) => gameStats[id.key] ?? GameStat.empty;

  AppStateSnapshot copyWith({
    UserProfile? profile,
    int? coinBalance,
    int? lifetimeEarnedCoins,
    int? totalWithdrawnCoins,
    int? todayEarnedCoins,
    String? lastActiveDateIso,
    int? spinTickets,
    int? scratchTickets,
    DailyCheckInState? checkIn,
    Map<String, GameStat>? gameStats,
    List<TaskItem>? tasks,
    List<WalletTransaction>? transactions,
    List<ReferralFriend>? referrals,
    List<String>? claimedReferralMilestones,
  }) {
    return AppStateSnapshot(
      profile: profile ?? this.profile,
      coinBalance: coinBalance ?? this.coinBalance,
      lifetimeEarnedCoins: lifetimeEarnedCoins ?? this.lifetimeEarnedCoins,
      totalWithdrawnCoins: totalWithdrawnCoins ?? this.totalWithdrawnCoins,
      todayEarnedCoins: todayEarnedCoins ?? this.todayEarnedCoins,
      lastActiveDateIso: lastActiveDateIso ?? this.lastActiveDateIso,
      spinTickets: spinTickets ?? this.spinTickets,
      scratchTickets: scratchTickets ?? this.scratchTickets,
      checkIn: checkIn ?? this.checkIn,
      gameStats: gameStats ?? this.gameStats,
      tasks: tasks ?? this.tasks,
      transactions: transactions ?? this.transactions,
      referrals: referrals ?? this.referrals,
      claimedReferralMilestones:
          claimedReferralMilestones ?? this.claimedReferralMilestones,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'profile': profile.toJson(),
        'coinBalance': coinBalance,
        'lifetimeEarnedCoins': lifetimeEarnedCoins,
        'totalWithdrawnCoins': totalWithdrawnCoins,
        'todayEarnedCoins': todayEarnedCoins,
        'lastActiveDateIso': lastActiveDateIso,
        'spinTickets': spinTickets,
        'scratchTickets': scratchTickets,
        'checkIn': checkIn.toJson(),
        'gameStats': gameStats.map(
          (key, value) => MapEntry<String, dynamic>(key, value.toJson()),
        ),
        'tasks': tasks.map((t) => t.toJson()).toList(),
        'transactions': transactions.map((tx) => tx.toJson()).toList(),
        'referrals': referrals.map((r) => r.toJson()).toList(),
        'claimedReferralMilestones': claimedReferralMilestones,
      };

  factory AppStateSnapshot.fromJson(Map<String, dynamic> json) {
    final rawStats = json['gameStats'];
    final parsedStats = <String, GameStat>{};
    if (rawStats is Map<String, dynamic>) {
      for (final entry in rawStats.entries) {
        final val = entry.value;
        if (val is Map<String, dynamic>) {
          parsedStats[entry.key] = GameStat.fromJson(val);
        }
      }
    }

    final rawTasks = json['tasks'] as List<dynamic>? ?? const <dynamic>[];
    final parsedTasks = rawTasks
        .whereType<Map<String, dynamic>>()
        .map(TaskItem.fromJson)
        .toList();

    final rawTx = json['transactions'] as List<dynamic>? ?? const <dynamic>[];
    final parsedTx = rawTx
        .whereType<Map<String, dynamic>>()
        .map(WalletTransaction.fromJson)
        .toList();

    final rawReferrals =
        json['referrals'] as List<dynamic>? ?? const <dynamic>[];
    final parsedReferrals = rawReferrals
        .whereType<Map<String, dynamic>>()
        .map(ReferralFriend.fromJson)
        .toList();

    final rawMilestones =
        json['claimedReferralMilestones'] as List<dynamic>? ?? const <dynamic>[];

    return AppStateSnapshot(
      profile: UserProfile.fromJson(
        (json['profile'] as Map<String, dynamic>?) ?? <String, dynamic>{},
      ),
      coinBalance: (json['coinBalance'] as num?)?.toInt() ?? 0,
      lifetimeEarnedCoins: (json['lifetimeEarnedCoins'] as num?)?.toInt() ?? 0,
      totalWithdrawnCoins: (json['totalWithdrawnCoins'] as num?)?.toInt() ?? 0,
      todayEarnedCoins: (json['todayEarnedCoins'] as num?)?.toInt() ?? 0,
      lastActiveDateIso: (json['lastActiveDateIso'] as String?) ?? '',
      spinTickets: (json['spinTickets'] as num?)?.toInt() ?? 5,
      scratchTickets: (json['scratchTickets'] as num?)?.toInt() ?? 5,
      checkIn: DailyCheckInState.fromJson(
        (json['checkIn'] as Map<String, dynamic>?) ?? <String, dynamic>{},
      ),
      gameStats: parsedStats,
      tasks: parsedTasks,
      transactions: parsedTx,
      referrals: parsedReferrals,
      claimedReferralMilestones: rawMilestones.whereType<String>().toList(),
    );
  }
}
