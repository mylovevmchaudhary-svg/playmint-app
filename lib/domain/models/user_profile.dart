/// Player rank tiers determined by lifetime earned coins.
enum UserRank {
  bronze('Bronze', 0, 'Standard Payouts'),
  silver('Silver', 500, '+5% Daily Bonus'),
  gold('Gold', 1500, 'Priority UPI Payouts'),
  platinum('Platinum', 3500, '+10% Task Multiplier'),
  diamond('Diamond', 7500, 'VIP Jackpot Access');

  const UserRank(this.label, this.minCoins, this.perkLabel);
  final String label;
  final int minCoins;
  final String perkLabel;

  UserRank? get nextRank {
    final idx = UserRank.values.indexOf(this);
    if (idx + 1 < UserRank.values.length) {
      return UserRank.values[idx + 1];
    }
    return null;
  }

  static UserRank forLifetimeCoins(int coins) {
    var matched = UserRank.bronze;
    for (final rank in UserRank.values) {
      if (coins >= rank.minCoins) {
        matched = rank;
      }
    }
    return matched;
  }
}

/// Per-game play count, high score, and cumulative coin earnings.
class GameStat {
  const GameStat({
    required this.plays,
    required this.highScore,
    required this.totalCoinsEarned,
  });

  static const GameStat empty = GameStat(
    plays: 0,
    highScore: 0,
    totalCoinsEarned: 0,
  );

  final int plays;
  final int highScore;
  final int totalCoinsEarned;

  GameStat copyWith({
    int? plays,
    int? highScore,
    int? totalCoinsEarned,
  }) {
    return GameStat(
      plays: plays ?? this.plays,
      highScore: highScore ?? this.highScore,
      totalCoinsEarned: totalCoinsEarned ?? this.totalCoinsEarned,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'plays': plays,
        'highScore': highScore,
        'totalCoinsEarned': totalCoinsEarned,
      };

  factory GameStat.fromJson(Map<String, dynamic> json) {
    return GameStat(
      plays: (json['plays'] as num?)?.toInt() ?? 0,
      highScore: (json['highScore'] as num?)?.toInt() ?? 0,
      totalCoinsEarned: (json['totalCoinsEarned'] as num?)?.toInt() ?? 0,
    );
  }
}

/// User identity, payout configuration, and app settings.
class UserProfile {
  const UserProfile({
    required this.displayName,
    required this.handle,
    required this.avatarEmoji,
    required this.upiId,
    required this.referralCode,
    this.appliedReferralCode,
    required this.hapticsEnabled,
    required this.soundEffectsEnabled,
    required this.notificationsEnabled,
    required this.isDarkMode,
    required this.joinedAt,
  });

  final String displayName;
  final String handle;
  final String avatarEmoji;
  final String upiId;
  final String referralCode;
  final String? appliedReferralCode;
  final bool hapticsEnabled;
  final bool soundEffectsEnabled;
  final bool notificationsEnabled;
  final bool isDarkMode;
  final DateTime joinedAt;

  bool get isProfileComplete =>
      displayName.trim().isNotEmpty && upiId.trim().contains('@');

  UserProfile copyWith({
    String? displayName,
    String? handle,
    String? avatarEmoji,
    String? upiId,
    String? referralCode,
    String? appliedReferralCode,
    bool? hapticsEnabled,
    bool? soundEffectsEnabled,
    bool? notificationsEnabled,
    bool? isDarkMode,
  }) {
    return UserProfile(
      displayName: displayName ?? this.displayName,
      handle: handle ?? this.handle,
      avatarEmoji: avatarEmoji ?? this.avatarEmoji,
      upiId: upiId ?? this.upiId,
      referralCode: referralCode ?? this.referralCode,
      appliedReferralCode: appliedReferralCode ?? this.appliedReferralCode,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      soundEffectsEnabled: soundEffectsEnabled ?? this.soundEffectsEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      joinedAt: joinedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'displayName': displayName,
        'handle': handle,
        'avatarEmoji': avatarEmoji,
        'upiId': upiId,
        'referralCode': referralCode,
        'appliedReferralCode': appliedReferralCode,
        'hapticsEnabled': hapticsEnabled,
        'soundEffectsEnabled': soundEffectsEnabled,
        'notificationsEnabled': notificationsEnabled,
        'isDarkMode': isDarkMode,
        'joinedAt': joinedAt.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      displayName: (json['displayName'] as String?) ?? 'Aarav Player',
      handle: (json['handle'] as String?) ?? '@aarav_mint',
      avatarEmoji: (json['avatarEmoji'] as String?) ?? '🦊',
      upiId: (json['upiId'] as String?) ?? '',
      referralCode: (json['referralCode'] as String?) ?? 'MINT4829',
      appliedReferralCode: json['appliedReferralCode'] as String?,
      hapticsEnabled: (json['hapticsEnabled'] as bool?) ?? true,
      soundEffectsEnabled: (json['soundEffectsEnabled'] as bool?) ?? true,
      notificationsEnabled: (json['notificationsEnabled'] as bool?) ?? true,
      isDarkMode: (json['isDarkMode'] as bool?) ?? true,
      joinedAt:
          DateTime.tryParse((json['joinedAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
