import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/game_info.dart';
import '../../core/widgets/coin_badge.dart';
import 'profile_view_model.dart';

/// Page 5: Player rank, high-score stats across 7 games, profile editor, and settings.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.viewModel,
    required this.onGoWallet,
  });

  final ProfileViewModel viewModel;
  final VoidCallback onGoWallet;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final snapshot = viewModel.snapshot;
        final profile = viewModel.profile;
        final rank = viewModel.rank;
        final nextRank = rank.nextRank;
        final pm = context.pm;
        final theme = Theme.of(context);

        return SafeArea(
          child: CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Profile',
                            style: theme.textTheme.headlineMedium,
                          ),
                        ),
                        CoinPill(
                          coins: snapshot.coinBalance,
                          onTap: onGoWallet,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    MintSurfaceCard(
                      child: Column(
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              ExcludeSemantics(
                                child: Container(
                                  width: 64,
                                  height: 64,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.heroGradient,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    profile.avatarEmoji,
                                    style: const TextStyle(fontSize: 32),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      profile.displayName,
                                      style: theme.textTheme.titleLarge,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      profile.upiId.isEmpty
                                          ? '${profile.handle} • Add UPI for +50 coins task'
                                          : '${profile.handle} • ${profile.upiId}',
                                      style: theme.textTheme.bodyMedium,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 6),
                                    RankBadge(rank: rank),
                                  ],
                                ),
                              ),
                              IconButton.filledTonal(
                                onPressed: () => _openEditProfileSheet(context),
                                icon: const Icon(Icons.edit_rounded),
                                tooltip: 'Edit Profile',
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: viewModel.rankProgress,
                              minHeight: 8,
                              semanticsLabel: 'Rank progress',
                              semanticsValue: nextRank == null
                                  ? 'Max rank achieved'
                                  : '${Formatters.coins(snapshot.lifetimeEarnedCoins)} of ${Formatters.coins(nextRank.minCoins)} coins to ${nextRank.label}',
                              backgroundColor: pm.elevated,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                theme.colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: 8,
                            runSpacing: 4,
                            children: <Widget>[
                              Text(
                                'Perk: ${rank.perkLabel}',
                                style: theme.textTheme.labelMedium,
                              ),
                              Text(
                                nextRank == null
                                    ? 'Max Rank Achieved!'
                                    : '${Formatters.coins(snapshot.lifetimeEarnedCoins)} / ${Formatters.coins(nextRank.minCoins)} to ${nextRank.label}',
                                style: theme.textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: <Widget>[
                        _StatTile(
                          label: 'Games Played',
                          value: '${snapshot.totalGamesPlayed}',
                          icon: Icons.sports_esports_rounded,
                          color: pm.mintText,
                        ),
                        const SizedBox(width: 10),
                        _StatTile(
                          label: 'Games Tried',
                          value: '${snapshot.distinctGamesPlayed} / 7',
                          icon: Icons.grid_view_rounded,
                          color: pm.skyText,
                        ),
                        const SizedBox(width: 10),
                        _StatTile(
                          label: 'Day Streak',
                          value: '${snapshot.checkIn.streakDay}/7',
                          icon: Icons.local_fire_department_rounded,
                          color: pm.goldText,
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const SectionHeader(
                      title: '7-Game High Scores',
                      subtitle: 'Your personal bests and earnings by game',
                    ),
                    const SizedBox(height: 12),
                    MintSurfaceCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Column(
                        children: List<Widget>.generate(
                          GameCatalog.all.length,
                          (index) {
                            final game = GameCatalog.all[index];
                            final stat = snapshot.statFor(game.id);
                            final iconColor = pm.isDark
                                ? game.primaryColor
                                : pm.textPrimary;
                            return Column(
                              children: <Widget>[
                                MergeSemantics(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: <Widget>[
                                        ExcludeSemantics(
                                          child: Container(
                                            width: 38,
                                            height: 38,
                                            decoration: BoxDecoration(
                                              color: game.primaryColor
                                                  .withValues(alpha: 0.16),
                                              borderRadius:
                                                  BorderRadius.circular(11),
                                            ),
                                            child: Icon(
                                              game.icon,
                                              color: iconColor,
                                              size: 20,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Text(
                                                game.title,
                                                style:
                                                    theme.textTheme.titleMedium,
                                              ),
                                              Text(
                                                '${stat.plays} plays • Best: ${stat.highScore} pts',
                                                style:
                                                    theme.textTheme.bodyMedium,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Semantics(
                                          label:
                                              '${Formatters.coins(stat.totalCoinsEarned)} coins earned',
                                          child: ExcludeSemantics(
                                            child: Text(
                                              '+${Formatters.coins(stat.totalCoinsEarned)} 🪙',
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
                                if (index < GameCatalog.all.length - 1)
                                  Divider(height: 1, color: pm.stroke),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const SectionHeader(
                      title: 'App Preferences',
                      subtitle: 'Customize look, feel & reminders',
                    ),
                    const SizedBox(height: 12),
                    MintSurfaceCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      child: Column(
                        children: <Widget>[
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            secondary: const Icon(Icons.dark_mode_rounded),
                            title: const Text('Dark Mode'),
                            subtitle: const Text('Obsidian gaming theme'),
                            value: profile.isDarkMode,
                            onChanged: viewModel.setDarkMode,
                          ),
                          Divider(height: 1, color: pm.stroke),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            secondary: const Icon(Icons.vibration_rounded),
                            title: const Text('Haptic Feedback'),
                            subtitle: const Text('Tactile vibration during games'),
                            value: profile.hapticsEnabled,
                            onChanged: viewModel.setHaptics,
                          ),
                          Divider(height: 1, color: pm.stroke),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            secondary: const Icon(Icons.volume_up_rounded),
                            title: const Text('Reward FX Cues'),
                            subtitle: const Text('Animated reward & combo cues'),
                            value: profile.soundEffectsEnabled,
                            onChanged: viewModel.setSoundEffects,
                          ),
                          Divider(height: 1, color: pm.stroke),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            secondary:
                                const Icon(Icons.notifications_active_rounded),
                            title: const Text('Daily Streak Reminders'),
                            subtitle:
                                const Text('Notify when daily check-in opens'),
                            value: profile.notificationsEnabled,
                            onChanged: viewModel.setNotifications,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    MintSurfaceCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      child: Column(
                        children: <Widget>[
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.help_outline_rounded),
                            title: const Text('How Payouts & Coins Work'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _showInfoDialog(
                              context,
                              title: 'PlayMint Coin & Payout Guide',
                              body:
                                  '• 10 Coins = ₹1.00 INR.\n'
                                  '• Earn coins by playing all 7 mini-games, claiming daily check-in streaks, completing missions, and referring friends.\n'
                                  '• Minimum withdrawal is ${AppConstants.minWithdrawalCoins} Coins (₹${AppConstants.minWithdrawalCoins ~/ AppConstants.coinsPerInr}).\n\n'
                                  'Note: This standalone build stores all coins, missions, and withdrawal requests locally on your device via SharedPreferences. Connect a backend payment server before publishing real-money payouts.',
                            ),
                          ),
                          Divider(height: 1, color: pm.stroke),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              Icons.restart_alt_rounded,
                              color: pm.dangerText,
                            ),
                            title: Text(
                              'Reset Local Progress',
                              style: TextStyle(color: pm.dangerText),
                            ),
                            onTap: () => _confirmReset(context),
                          ),
                        ],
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

  Future<void> _openEditProfileSheet(BuildContext context) async {
    final profile = viewModel.profile;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => _EditProfileSheet(
        viewModel: viewModel,
        initialName: profile.displayName,
        initialHandle: profile.handle,
        initialAvatar: profile.avatarEmoji,
        initialUpi: profile.upiId,
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset All Progress?'),
        content: const Text(
          'This clears your coins, high scores, referrals, and transaction history back to the fresh starter account.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.dangerDark,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await viewModel.resetAllData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All progress reset to fresh start.')),
      );
    }
  }

  Future<void> _showInfoDialog(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: <Widget>[
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: MergeSemantics(
        child: MintSurfaceCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ExcludeSemantics(child: Icon(icon, color: color, size: 20)),
              const SizedBox(height: 8),
              Text(
                value,
                style: theme.textTheme.titleLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                label,
                style: theme.textTheme.labelMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({
    required this.viewModel,
    required this.initialName,
    required this.initialHandle,
    required this.initialAvatar,
    required this.initialUpi,
  });

  final ProfileViewModel viewModel;
  final String initialName;
  final String initialHandle;
  final String initialAvatar;
  final String initialUpi;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _handleController;
  late final TextEditingController _upiController;
  late String _selectedAvatar;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _handleController = TextEditingController(text: widget.initialHandle);
    _upiController = TextEditingController(text: widget.initialUpi);
    _selectedAvatar = widget.initialAvatar;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _handleController.dispose();
    _upiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pm = context.pm;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text('Edit Profile', style: theme.textTheme.titleLarge),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text('Choose Avatar', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: AppConstants.avatarOptions.map((emoji) {
                final selected = emoji == _selectedAvatar;
                return Semantics(
                  button: true,
                  selected: selected,
                  label: 'Avatar $emoji',
                  child: InkWell(
                    onTap: () => setState(() => _selectedAvatar = emoji),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? theme.colorScheme.primary.withValues(alpha: 0.2)
                            : pm.elevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? theme.colorScheme.primary
                              : pm.stroke,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: ExcludeSemantics(
                        child: Text(emoji, style: const TextStyle(fontSize: 22)),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Display Name',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _handleController,
              decoration: const InputDecoration(
                labelText: 'Player Handle',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _upiController,
              decoration: const InputDecoration(
                labelText: 'Default UPI ID (for payouts)',
                hintText: 'e.g. aarav@okaxis',
              ),
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: 10),
              Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  style: TextStyle(
                    color: pm.dangerText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  final res = await widget.viewModel.updateProfile(
                    displayName: _nameController.text,
                    handle: _handleController.text,
                    avatarEmoji: _selectedAvatar,
                    upiId: _upiController.text,
                  );
                  if (!context.mounted) return;
                  if (res.ok) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(res.message)),
                    );
                  } else {
                    setState(() => _error = res.message);
                  }
                },
                child: const Text('Save Changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
