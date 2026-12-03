import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/repositories/playmint_repository.dart';
import '../../../domain/models/game_info.dart';
import '../../../domain/models/user_profile.dart';
import '../../core/widgets/coin_badge.dart';
import '../games/gem_mines_game.dart';
import '../games/math_blitz_game.dart';
import '../games/mind_match_game.dart';
import '../games/scratch_card_game.dart';
import '../games/sky_catcher_game.dart';
import '../games/spin_win_game.dart';
import '../games/tap_blitz_game.dart';
import 'home_view_model.dart';

/// Page 1: Dashboard featuring daily earnings goal, category filters, and 7 playable games.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.viewModel,
    required this.repository,
    required this.onGoWallet,
    required this.onGoTasks,
  });

  final HomeViewModel viewModel;
  final PlayMintRepository repository;
  final VoidCallback onGoWallet;
  final VoidCallback onGoTasks;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _launchGame(BuildContext context, GameId gameId) {
    final haptics = widget.repository.snapshot.profile.hapticsEnabled;
    Haptics.light(haptics);

    final Widget page = switch (gameId) {
      GameId.spinWin => SpinWinGameScreen(repository: widget.repository),
      GameId.scratchGold => ScratchCardGameScreen(repository: widget.repository),
      GameId.skyCatcher => SkyCatcherGameScreen(repository: widget.repository),
      GameId.tapBlitz => TapBlitzGameScreen(repository: widget.repository),
      GameId.gemMines => GemMinesGameScreen(repository: widget.repository),
      GameId.mindMatch => MindMatchGameScreen(repository: widget.repository),
      GameId.mathBlitz => MathBlitzGameScreen(repository: widget.repository),
    };

    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final snapshot = vm.snapshot;
        final profile = snapshot.profile;
        final games = vm.filteredGames;
        final theme = Theme.of(context);
        final pm = context.pm;
        final dailyGoalProgress =
            (snapshot.todayEarnedCoins / AppConstants.dailyGoalCoins)
                .clamp(0.0, 1.0);
        final rank = UserRank.forLifetimeCoins(snapshot.lifetimeEarnedCoins);

        return SafeArea(
          child: CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    Row(
                      children: <Widget>[
                        ExcludeSemantics(
                          child: Container(
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: pm.elevated,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: pm.stroke),
                            ),
                            child: Text(
                              profile.avatarEmoji,
                              style: const TextStyle(fontSize: 22),
                            ),
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Hi, ${profile.displayName}',
                                style: theme.textTheme.titleLarge,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${rank.label} • ${Formatters.inrFromCoins(snapshot.coinBalance)} balance',
                                style: theme.textTheme.bodyMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: AppColors.heroGradient,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    const Text(
                                      'Today\'s Earnings',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Semantics(
                                      label:
                                          'Today\'s earnings: ${Formatters.coins(snapshot.todayEarnedCoins)} coins',
                                      child: ExcludeSemantics(
                                        child: Text(
                                          '+${Formatters.coins(snapshot.todayEarnedCoins)} 🪙',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 26,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              FilledButton.icon(
                                onPressed: () =>
                                    _launchGame(context, GameId.spinWin),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.coinGold,
                                  foregroundColor: const Color(0xFF281900),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 11,
                                  ),
                                ),
                                icon: const Icon(Icons.casino_rounded, size: 18),
                                label: Text('Spin (${snapshot.spinTickets})'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: dailyGoalProgress,
                              minHeight: 7,
                              semanticsLabel: 'Daily coin goal progress',
                              semanticsValue:
                                  '${snapshot.todayEarnedCoins} of ${AppConstants.dailyGoalCoins} coins',
                              backgroundColor:
                                  Colors.black.withValues(alpha: 0.35),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.mintPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            runSpacing: 4,
                            children: <Widget>[
                              Text(
                                'Daily Goal: ${snapshot.todayEarnedCoins} / ${AppConstants.dailyGoalCoins} coins',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextButton(
                                onPressed: widget.onGoTasks,
                                style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xFFFFE58F),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  minimumSize: const Size(48, 48),
                                  tapTargetSize:
                                      MaterialTapTargetSize.padded,
                                ),
                                child: const Text(
                                  'View Missions →',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _searchController,
                      onChanged: vm.updateSearch,
                      decoration: InputDecoration(
                        labelText: 'Search games',
                        hintText: 'Search 7 earning games...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: vm.searchQuery.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                onPressed: () {
                                  _searchController.clear();
                                  vm.updateSearch('');
                                },
                                icon: const Icon(Icons.close_rounded),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: <Widget>[
                          _CategoryChip(
                            label: 'All (${GameCatalog.all.length})',
                            selected: vm.selectedCategory == null,
                            onTap: () => vm.selectCategory(null),
                          ),
                          ...GameCategory.values.map(
                            (category) => _CategoryChip(
                              label: category.label,
                              selected: vm.selectedCategory == category,
                              onTap: () => vm.selectCategory(category),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SectionHeader(
                      title: 'Play & Earn Games',
                      subtitle: 'All 7 games credit real coins to your wallet',
                      trailing: Text(
                        '${games.length} Games',
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (games.isEmpty)
                      MintSurfaceCard(
                        child: Column(
                          children: <Widget>[
                            Icon(
                              Icons.search_off_rounded,
                              size: 38,
                              color: pm.textMuted,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No matching games found',
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                      )
                    else
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final columns = constraints.maxWidth >= 600 ? 2 : 1;
                          if (columns == 1) {
                            return Column(
                              children: games
                                  .map(
                                    (game) => Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: _GameCard(
                                        game: game,
                                        highScore:
                                            snapshot.statFor(game.id).highScore,
                                        plays: snapshot.statFor(game.id).plays,
                                        onPlay: () =>
                                            _launchGame(context, game.id),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            );
                          }
                          final rows = <Widget>[];
                          for (var i = 0; i < games.length; i += 2) {
                            final left = games[i];
                            final right =
                                i + 1 < games.length ? games[i + 1] : null;
                            rows.add(
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      Expanded(
                                        child: _GameCard(
                                          game: left,
                                          highScore: snapshot
                                              .statFor(left.id)
                                              .highScore,
                                          plays: snapshot
                                              .statFor(left.id)
                                              .plays,
                                          onPlay: () =>
                                              _launchGame(context, left.id),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: right == null
                                            ? const SizedBox.shrink()
                                            : _GameCard(
                                                game: right,
                                                highScore: snapshot
                                                    .statFor(right.id)
                                                    .highScore,
                                                plays: snapshot
                                                    .statFor(right.id)
                                                    .plays,
                                                onPlay: () => _launchGame(
                                                  context,
                                                  right.id,
                                                ),
                                              ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }
                          return Column(children: rows);
                        },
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

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pm = context.pm;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: theme.colorScheme.primary.withValues(alpha: 0.2),
        backgroundColor: pm.surface,
        side: BorderSide(
          color: selected ? theme.colorScheme.primary : pm.stroke,
        ),
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.game,
    required this.highScore,
    required this.plays,
    required this.onPlay,
  });

  final GameInfo game;
  final int highScore;
  final int plays;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pm = context.pm;
    final badgeColor = pm.isDark ? game.primaryColor : pm.textPrimary;

    return Semantics(
      button: true,
      label:
          'Play ${game.title}. ${game.subtitle}. Earn ${game.minReward} to ${game.maxReward} coins',
      child: MintSurfaceCard(
        onTap: onPlay,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: <Widget>[
            ExcludeSemantics(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[game.primaryColor, game.secondaryColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(game.icon, color: Colors.white, size: 32),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            game.title,
                            style: theme.textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: game.primaryColor.withValues(
                              alpha: pm.isDark ? 0.16 : 0.2,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            game.badgeLabel,
                            style: TextStyle(
                              color: badgeColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      game.subtitle,
                      style: theme.textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          game.rewardRangeText,
                          style: TextStyle(
                            color: pm.goldText,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '• ${game.durationLabel}',
                          style: theme.textTheme.labelMedium,
                        ),
                        if (plays > 0)
                          Text(
                            '• Best $highScore',
                            style: theme.textTheme.labelMedium,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            ExcludeSemantics(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Play',
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
