import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/referral_entry.dart';
import '../../core/widgets/coin_badge.dart';
import 'refer_view_model.dart';

/// Page 3: Invite friends, share referral code, apply invite codes, and claim tier chests.
class ReferScreen extends StatefulWidget {
  const ReferScreen({
    super.key,
    required this.viewModel,
    required this.onGoWallet,
  });

  final ReferViewModel viewModel;
  final VoidCallback onGoWallet;

  @override
  State<ReferScreen> createState() => _ReferScreenState();
}

class _ReferScreenState extends State<ReferScreen> {
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final snapshot = vm.snapshot;
        final haptics = snapshot.profile.hapticsEnabled;
        final pm = context.pm;
        final theme = Theme.of(context);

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
                                'Refer & Earn',
                                style: theme.textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Invite friends & earn instant bonus coins',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        CoinPill(
                          coins: snapshot.coinBalance,
                          onTap: widget.onGoWallet,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: AppColors.violetGradient,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'UNLIMITED INVITE REWARDS',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Earn ${AppConstants.referralSenderBonusCoins} Coins per friend',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Your friend also receives +${AppConstants.referralWelcomeBonusCoins} Coins welcome bonus when entering your code.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.5,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: <Widget>[
                              _MiniMetric(
                                label: 'Friends Joined',
                                value: '${vm.referrals.length}',
                              ),
                              const SizedBox(width: 12),
                              _MiniMetric(
                                label: 'Referral Coins',
                                value:
                                    '${Formatters.coins(vm.totalReferralCoins)} coins',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    MintSurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Your Unique Referral Code',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: pm.elevated,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.45),
                              ),
                            ),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Semantics(
                                    label:
                                        'Your referral code is ${vm.referralCode}',
                                    child: SelectableText(
                                      vm.referralCode,
                                      style: TextStyle(
                                        fontSize: 21,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 2.2,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                                Semantics(
                                  button: true,
                                  label: 'Copy referral code ${vm.referralCode}',
                                  child: OutlinedButton.icon(
                                    onPressed: () async {
                                      Haptics.light(haptics);
                                      await vm.copyCode();
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Copied code ${vm.referralCode}!',
                                          ),
                                        ),
                                      );
                                    },
                                    icon:
                                        const Icon(Icons.copy_rounded, size: 17),
                                    label: const Text('Copy'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () async {
                                Haptics.medium(haptics);
                                final opened = await vm.shareInvite();
                                if (!context.mounted) return;
                                if (!opened) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Invite link & code copied to clipboard!',
                                      ),
                                    ),
                                  );
                                }
                              },
                              icon: const Icon(Icons.share_rounded),
                              label: const Text('Share Invite Link'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    MintSurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Have a Friend\'s Code?',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            vm.appliedReferralCode == null
                                ? 'Enter any valid code (or try WELCOME50) for +${AppConstants.referralWelcomeBonusCoins} Coins.'
                                : 'Applied invite code: ${vm.appliedReferralCode} ✓',
                            style: theme.textTheme.bodyMedium,
                          ),
                          if (vm.appliedReferralCode == null) ...<Widget>[
                            const SizedBox(height: 12),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: TextField(
                                    controller: _codeController,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    decoration: const InputDecoration(
                                      labelText: 'Friend Referral Code',
                                      hintText: 'e.g. WELCOME50',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                FilledButton(
                                  onPressed: () async {
                                    Haptics.medium(haptics);
                                    final res = await vm.applyCode(
                                      _codeController.text,
                                    );
                                    if (!context.mounted) return;
                                    if (res.ok) _codeController.clear();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(res.message)),
                                    );
                                  },
                                  child: const Text('Apply'),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    const SectionHeader(
                      title: 'Referral Tier Chests',
                      subtitle: 'Unlock bonus coin chests as your squad grows',
                    ),
                    const SizedBox(height: 12),
                    ...ReferralMilestone.catalog.map((tier) {
                      final isClaimed = snapshot.claimedReferralMilestones
                          .contains(tier.id);
                      final unlocked =
                          vm.referrals.length >= tier.requiredFriends;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: MintSurfaceCard(
                          borderColor: unlocked && !isClaimed
                              ? pm.goldText
                              : pm.stroke,
                          child: Row(
                            children: <Widget>[
                              ExcludeSemantics(
                                child: Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color:
                                        (unlocked ? pm.goldText : pm.textMuted)
                                            .withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: Icon(
                                    isClaimed
                                        ? Icons.verified_rounded
                                        : Icons.card_giftcard_rounded,
                                    color: unlocked ? pm.goldText : pm.textMuted,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      '${tier.title} (${tier.requiredFriends} Friends)',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    Text(
                                      '+${tier.rewardCoins} Bonus Coins',
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                              if (isClaimed)
                                Text(
                                  'Claimed ✓',
                                  style: TextStyle(
                                    color: pm.mintText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                )
                              else if (unlocked)
                                Semantics(
                                  button: true,
                                  label:
                                      'Claim ${tier.rewardCoins} coins for ${tier.title}',
                                  child: FilledButton(
                                    onPressed: () async {
                                      Haptics.medium(haptics);
                                      final res =
                                          await vm.claimMilestone(tier.id);
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(res.message)),
                                      );
                                    },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.coinGold,
                                      foregroundColor: const Color(0xFF281900),
                                    ),
                                    child: const Text('Claim'),
                                  ),
                                )
                              else
                                Semantics(
                                  label:
                                      '${vm.referrals.length} of ${tier.requiredFriends} friends invited',
                                  child: ExcludeSemantics(
                                    child: Text(
                                      '${vm.referrals.length}/${tier.requiredFriends}',
                                      style: theme.textTheme.labelMedium,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 14),
                    SectionHeader(
                      title: 'Invited Friends',
                      subtitle: 'People who joined with your code',
                      trailing: TextButton.icon(
                        onPressed: () async {
                          Haptics.light(haptics);
                          final res = await vm.simulateFriendJoined();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(res.message)),
                          );
                        },
                        icon: const Icon(
                          Icons.person_add_alt_1_rounded,
                          size: 18,
                        ),
                        label: const Text('Test Invite'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (vm.referrals.isEmpty)
                      MintSurfaceCard(
                        child: Column(
                          children: <Widget>[
                            Icon(
                              Icons.groups_rounded,
                              size: 40,
                              color: pm.textMuted,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No friends joined yet',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Share your code above or tap "Test Invite" to preview referral rewards.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      )
                    else
                      ...vm.referrals.map(
                        (friend) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: MintSurfaceCard(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: <Widget>[
                                ExcludeSemantics(
                                  child: CircleAvatar(
                                    backgroundColor:
                                        pm.violetText.withValues(alpha: 0.16),
                                    child: Text(
                                      friend.name.isNotEmpty
                                          ? friend.name[0].toUpperCase()
                                          : 'P',
                                      style: TextStyle(
                                        color: pm.violetText,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        friend.name,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      Text(
                                        'Joined ${Formatters.relativeTime(friend.joinedAt)} • ${friend.gamesPlayed} games played',
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                Semantics(
                                  label:
                                      'Earned ${friend.bonusCoins} bonus coins',
                                  child: ExcludeSemantics(
                                    child: Text(
                                      '+${friend.bonusCoins} 🪙',
                                      style: TextStyle(
                                        color: pm.mintText,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: MergeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
