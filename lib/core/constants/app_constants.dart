/// Application-wide reward economics, thresholds, and configuration constants.
class AppConstants {
  const AppConstants._();

  static const String appName = 'PlayMint';
  static const String appTagline = 'Play Mini-Games & Earn Rewards';
  static const String storageKey = 'playmint_snapshot_v1';

  /// Conversion rate: 10 Coins = ₹1.00 INR.
  static const int coinsPerInr = 10;

  /// Minimum coins required to submit a withdrawal request (500 Coins = ₹50).
  static const int minWithdrawalCoins = 500;

  /// Daily earning goal displayed on the Home dashboard.
  static const int dailyGoalCoins = 500;

  /// Coins awarded to the referrer when a friend joins.
  static const int referralSenderBonusCoins = 250;

  /// One-time welcome bonus awarded when applying a friend's referral code.
  static const int referralWelcomeBonusCoins = 100;

  /// Daily check-in rewards across a 7-day streak cycle.
  static const List<int> dailyCheckInRewards = <int>[
    20,
    35,
    50,
    75,
    100,
    125,
    200,
  ];

  /// Default daily free tickets for Spin & Win and Scratch Gold.
  static const int defaultDailySpins = 5;
  static const int defaultDailyScratches = 5;

  /// Avatar choices users can pick in Profile.
  static const List<String> avatarOptions = <String>[
    '🦊',
    '🦁',
    '🐼',
    '🚀',
    '⚡',
    '👑',
    '🎮',
    '🐉',
  ];
}
