import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../data/repositories/playmint_repository.dart';
import '../../../../domain/models/game_info.dart';
import '../../../core/widgets/coin_badge.dart';

/// Top bar shared across all 7 mini-games with rules button and live wallet coin pill.
class GameAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GameAppBar({
    super.key,
    required this.game,
    required this.repository,
  });

  final GameInfo game;
  final PlayMintRepository repository;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(game.title),
      actions: <Widget>[
        ListenableBuilder(
          listenable: repository,
          builder: (context, _) {
            return Padding(
              padding: const EdgeInsets.only(right: 4),
              child: CoinPill(
                coins: repository.snapshot.coinBalance,
                compact: true,
              ),
            );
          },
        ),
        IconButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text('How to Play ${game.title}'),
              content: Text(game.howToPlay),
              actions: <Widget>[
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Got it'),
                ),
              ],
            ),
          ),
          icon: const Icon(Icons.help_outline_rounded),
          tooltip: 'How to Play',
        ),
      ],
    );
  }
}

/// Compact HUD metric badge displayed inside game arenas with merged semantics.
class GameHudChip extends StatelessWidget {
  const GameHudChip({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    this.icon,
    this.semanticsValue,
  });

  final String label;
  final String value;
  final Color color;
  final IconData? icon;
  final String? semanticsValue;

  @override
  Widget build(BuildContext context) {
    final pm = context.pm;
    final accessibleColor = pm.isDark ? color : pm.textPrimary;
    return Semantics(
      label: '$label: ${semanticsValue ?? value}',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: pm.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: accessibleColor.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 16, color: accessibleColor),
                const SizedBox(width: 5),
              ],
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: pm.textMuted,
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: pm.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Displays the post-match summary, earned coins, new high score, and replay actions.
Future<void> showGameOutcomeDialog({
  required BuildContext context,
  required GameInfo game,
  required int score,
  required GameOutcomeSummary outcome,
  required int currentBalance,
  required VoidCallback onPlayAgain,
  String? customSubtitle,
}) async {
  final wonCoins = outcome.coinsEarned > 0;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final pm = dialogContext.pm;
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ExcludeSemantics(
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    gradient: wonCoins
                        ? AppColors.goldGradient
                        : const LinearGradient(
                            colors: <Color>[
                              AppColors.dangerDark,
                              AppColors.coralDanger,
                            ],
                          ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    wonCoins
                        ? Icons.emoji_events_rounded
                        : Icons.dangerous_rounded,
                    size: 36,
                    color: wonCoins ? const Color(0xFF3E2200) : Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                wonCoins ? 'Awesome Match!' : 'Boom! Better Luck Next Time',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              if (customSubtitle != null) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  customSubtitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
              if (outcome.isNewHighScore) ...<Widget>[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: pm.mintText.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'NEW PERSONAL BEST!',
                    style: TextStyle(
                      color: pm.mintText,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: pm.elevated,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: pm.stroke),
                ),
                child: Column(
                  children: <Widget>[
                    Text(
                      wonCoins
                          ? '+${Formatters.coins(outcome.coinsEarned)} Coins'
                          : '0 Coins Won',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: wonCoins ? pm.goldText : pm.dangerText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Semantics(
                      label:
                          'Worth ${Formatters.inrFromCoins(outcome.coinsEarned)}, Score $score',
                      child: ExcludeSemantics(
                        child: Text(
                          '≈ ${Formatters.inrFromCoins(outcome.coinsEarned)} • Score: $score',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Semantics(
                      label:
                          'Wallet balance: ${Formatters.coins(currentBalance)} coins',
                      child: ExcludeSemantics(
                        child: Text(
                          'Wallet Balance: ${Formatters.coins(currentBalance)} 🪙',
                          style: TextStyle(
                            color: pm.mintText,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (outcome.bonusTicketEarned) ...<Widget>[
                const SizedBox(height: 10),
                _OutcomeNote(
                  icon: Icons.confirmation_number_rounded,
                  color: pm.skyText,
                  text: 'Bonus +1 Spin & +1 Scratch Ticket unlocked!',
                ),
              ],
              if (outcome.newlyCompletedTaskTitles.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                _OutcomeNote(
                  icon: Icons.task_alt_rounded,
                  color: pm.mintText,
                  text:
                      'Mission ready to claim: ${outcome.newlyCompletedTaskTitles.join(', ')}',
                ),
              ],
              const SizedBox(height: 18),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        if (context.mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Home'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        onPlayAgain();
                      },
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      child: const Text('Play Again'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _OutcomeNote extends StatelessWidget {
  const _OutcomeNote({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
