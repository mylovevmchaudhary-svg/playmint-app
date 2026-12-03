import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/user_profile.dart';

/// Helper to emit tactile feedback only when enabled in user settings.
class Haptics {
  const Haptics._();

  static void light(bool enabled) {
    if (enabled) HapticFeedback.lightImpact();
  }

  static void medium(bool enabled) {
    if (enabled) HapticFeedback.mediumImpact();
  }

  static void heavy(bool enabled) {
    if (enabled) HapticFeedback.heavyImpact();
  }
}

/// Accessible pill displaying current coin balance with 48dp minimum tap target when interactive.
class CoinPill extends StatelessWidget {
  const CoinPill({
    super.key,
    required this.coins,
    this.onTap,
    this.compact = false,
  });

  final int coins;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final pm = context.pm;
    final label = '${Formatters.coins(coins)} coins';

    final pill = Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 11 : 14,
        vertical: compact ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.coinGold.withValues(alpha: pm.isDark ? 0.14 : 0.22),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: pm.isDark
              ? AppColors.coinGold.withValues(alpha: 0.55)
              : AppColors.coinAmber.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ExcludeSemantics(
            child: Container(
              width: compact ? 20 : 22,
              height: compact ? 20 : 22,
              decoration: const BoxDecoration(
                gradient: AppColors.goldGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.monetization_on_rounded,
                size: 14,
                color: Color(0xFF3E2200),
              ),
            ),
          ),
          const SizedBox(width: 7),
          ExcludeSemantics(
            child: Text(
              Formatters.coins(coins),
              style: TextStyle(
                color: pm.goldText,
                fontWeight: FontWeight.w800,
                fontSize: compact ? 13 : 15,
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) {
      return Semantics(label: label, child: pill);
    }

    return Semantics(
      button: true,
      label: '$label. Open Wallet',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(widthFactor: 1, child: pill),
          ),
        ),
      ),
    );
  }
}

/// Consistent bordered surface container adapting to Dark and Light themes.
class MintSurfaceCard extends StatelessWidget {
  const MintSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
    this.gradient,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Gradient? gradient;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pm = context.pm;
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? pm.surface : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: borderColor ?? pm.stroke,
          width: 1,
        ),
      ),
      child: child,
    );

    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: box,
      ),
    );
  }
}

/// Section header row with optional trailing widget.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: theme.textTheme.titleLarge),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(subtitle!, style: theme.textTheme.bodyMedium),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Badge showing the user's current tier rank with WCAG-safe colors in both themes.
class RankBadge extends StatelessWidget {
  const RankBadge({super.key, required this.rank});

  final UserRank rank;

  Color _colorFor(UserRank rank, bool isDark) {
    if (isDark) {
      return switch (rank) {
        UserRank.bronze => const Color(0xFFE09F5A),
        UserRank.silver => const Color(0xFFCBD5E1),
        UserRank.gold => AppColors.coinGold,
        UserRank.platinum => AppColors.skyAccent,
        UserRank.diamond => const Color(0xFFB79CFF),
      };
    }
    return switch (rank) {
      UserRank.bronze => const Color(0xFF9A3412),
      UserRank.silver => const Color(0xFF334155),
      UserRank.gold => const Color(0xFF854D0E),
      UserRank.platinum => const Color(0xFF0369A1),
      UserRank.diamond => const Color(0xFF5B21B6),
    };
  }

  @override
  Widget build(BuildContext context) {
    final pm = context.pm;
    final color = _colorFor(rank, pm.isDark);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: pm.isDark ? 0.16 : 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.workspace_premium_rounded, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            '${rank.label} Tier',
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
