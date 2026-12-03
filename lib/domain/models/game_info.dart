import 'package:flutter/material.dart';

/// Identifiers for the 7 playable earning mini-games.
enum GameId {
  spinWin('spin_win'),
  scratchGold('scratch_gold'),
  skyCatcher('sky_catcher'),
  tapBlitz('tap_blitz'),
  gemMines('gem_mines'),
  mindMatch('mind_match'),
  mathBlitz('math_blitz');

  const GameId(this.key);
  final String key;

  static GameId? fromKey(String key) {
    for (final value in GameId.values) {
      if (value.key == key) return value;
    }
    return null;
  }
}

/// Genre categories for filtering games on the Home dashboard.
enum GameCategory {
  arcade('Arcade'),
  luck('Luck'),
  puzzle('Puzzle'),
  strategy('Strategy');

  const GameCategory(this.label);
  final String label;
}

/// Immutable metadata descriptor for each mini-game.
class GameInfo {
  const GameInfo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.howToPlay,
    required this.category,
    required this.minReward,
    required this.maxReward,
    required this.durationLabel,
    required this.primaryColor,
    required this.secondaryColor,
    required this.icon,
    required this.badgeLabel,
  });

  final GameId id;
  final String title;
  final String subtitle;
  final String howToPlay;
  final GameCategory category;
  final int minReward;
  final int maxReward;
  final String durationLabel;
  final Color primaryColor;
  final Color secondaryColor;
  final IconData icon;
  final String badgeLabel;

  String get rewardRangeText => '$minReward–$maxReward 🪙';
}

/// Static registry of all 7 PlayMint mini-games.
class GameCatalog {
  const GameCatalog._();

  static const List<GameInfo> all = <GameInfo>[
    GameInfo(
      id: GameId.spinWin,
      title: 'Spin & Win',
      subtitle: 'Spin the 8-slice neon fortune wheel for instant coins',
      howToPlay:
          'Tap SPIN WHEEL to launch the wheel. Wherever the top pointer lands, those coins are added straight to your wallet!',
      category: GameCategory.luck,
      minReward: 10,
      maxReward: 250,
      durationLabel: '5 sec',
      primaryColor: Color(0xFFFFB020),
      secondaryColor: Color(0xFFFF5C7C),
      icon: Icons.casino_rounded,
      badgeLabel: 'JACKPOT',
    ),
    GameInfo(
      id: GameId.scratchGold,
      title: 'Scratch Gold',
      subtitle: 'Rub away metallic foil to reveal matching prize tiles',
      howToPlay:
          'Drag your finger across the silver foil card. Scratch at least 55% of the card to unlock the hidden coin prize!',
      category: GameCategory.luck,
      minReward: 20,
      maxReward: 150,
      durationLabel: '10 sec',
      primaryColor: Color(0xFF00E5A3),
      secondaryColor: Color(0xFF0EA5E9),
      icon: Icons.auto_awesome_rounded,
      badgeLabel: 'INSTANT',
    ),
    GameInfo(
      id: GameId.skyCatcher,
      title: 'Sky Catcher',
      subtitle: 'Slide your neon basket to catch falling coins & gems',
      howToPlay:
          'Drag left or right across the arena to catch falling Gold Coins (+10) and Gems (+25). Dodge red bombs or lose a heart!',
      category: GameCategory.arcade,
      minReward: 15,
      maxReward: 180,
      durationLabel: '35 sec',
      primaryColor: Color(0xFF38BDF8),
      secondaryColor: Color(0xFF6366F1),
      icon: Icons.rocket_launch_rounded,
      badgeLabel: '60 FPS',
    ),
    GameInfo(
      id: GameId.tapBlitz,
      title: 'Tap Blitz',
      subtitle: 'Fast 4x4 reflex arena — chain combos & avoid bombs',
      howToPlay:
          'Tap lit Coins and Diamonds quickly before they vanish to build up to a 4x combo multiplier. Never tap red Bombs!',
      category: GameCategory.arcade,
      minReward: 10,
      maxReward: 140,
      durationLabel: '25 sec',
      primaryColor: Color(0xFFFF5C7C),
      secondaryColor: Color(0xFF8B5CF6),
      icon: Icons.touch_app_rounded,
      badgeLabel: 'FAST',
    ),
    GameInfo(
      id: GameId.gemMines,
      title: 'Gem Mines',
      subtitle: 'Uncover hidden diamonds, multiply pot & cash out safely',
      howToPlay:
          'Pick a mine risk level and tap tiles to uncover Diamonds. Each gem boosts your coin pot—tap Cash Out before hitting a Mine!',
      category: GameCategory.strategy,
      minReward: 18,
      maxReward: 300,
      durationLabel: '1 min',
      primaryColor: Color(0xFF8B5CF6),
      secondaryColor: Color(0xFFEC4899),
      icon: Icons.diamond_rounded,
      badgeLabel: 'HOT',
    ),
    GameInfo(
      id: GameId.mindMatch,
      title: 'Mind Match',
      subtitle: 'Flip 3D cards & pair all 8 emblems in minimum moves',
      howToPlay:
          'Flip two cards at a time to match all 8 pairs. Fewer moves and faster completion award higher coin bonuses!',
      category: GameCategory.puzzle,
      minReward: 40,
      maxReward: 120,
      durationLabel: '45 sec',
      primaryColor: Color(0xFF10B981),
      secondaryColor: Color(0xFF14B8A6),
      icon: Icons.grid_view_rounded,
      badgeLabel: 'BRAIN',
    ),
    GameInfo(
      id: GameId.mathBlitz,
      title: 'Math Blitz',
      subtitle: 'Solve rapid arithmetic puzzles & stack streak multipliers',
      howToPlay:
          'Pick the correct answer for each equation within 30 seconds. Consecutive right answers boost your streak multiplier up to 3x!',
      category: GameCategory.puzzle,
      minReward: 10,
      maxReward: 150,
      durationLabel: '30 sec',
      primaryColor: Color(0xFFF59E0B),
      secondaryColor: Color(0xFFEF4444),
      icon: Icons.calculate_rounded,
      badgeLabel: 'STREAK',
    ),
  ];

  static GameInfo byId(GameId id) {
    return all.firstWhere((g) => g.id == id);
  }
}
