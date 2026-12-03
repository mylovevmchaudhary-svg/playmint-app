/// Represents a friend who joined using the player's referral code.
class ReferralFriend {
  const ReferralFriend({
    required this.id,
    required this.name,
    required this.joinedAt,
    required this.bonusCoins,
    required this.gamesPlayed,
  });

  final String id;
  final String name;
  final DateTime joinedAt;
  final int bonusCoins;
  final int gamesPlayed;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'joinedAt': joinedAt.toIso8601String(),
        'bonusCoins': bonusCoins,
        'gamesPlayed': gamesPlayed,
      };

  factory ReferralFriend.fromJson(Map<String, dynamic> json) {
    return ReferralFriend(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'Player',
      joinedAt:
          DateTime.tryParse((json['joinedAt'] as String?) ?? '') ??
          DateTime.now(),
      bonusCoins: (json['bonusCoins'] as num?)?.toInt() ?? 0,
      gamesPlayed: (json['gamesPlayed'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Milestone chest unlocked as more friends join.
class ReferralMilestone {
  const ReferralMilestone({
    required this.id,
    required this.requiredFriends,
    required this.rewardCoins,
    required this.title,
  });

  final String id;
  final int requiredFriends;
  final int rewardCoins;
  final String title;

  static const List<ReferralMilestone> catalog = <ReferralMilestone>[
    ReferralMilestone(
      id: 'ref_tier_1',
      requiredFriends: 1,
      rewardCoins: 100,
      title: 'Starter Duo',
    ),
    ReferralMilestone(
      id: 'ref_tier_3',
      requiredFriends: 3,
      rewardCoins: 300,
      title: 'Squad Leader',
    ),
    ReferralMilestone(
      id: 'ref_tier_5',
      requiredFriends: 5,
      rewardCoins: 600,
      title: 'Club Captain',
    ),
    ReferralMilestone(
      id: 'ref_tier_10',
      requiredFriends: 10,
      rewardCoins: 1500,
      title: 'Mint Legend',
    ),
  ];
}
