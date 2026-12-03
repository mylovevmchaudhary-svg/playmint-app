import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/playmint_repository.dart';
import '../../../domain/models/game_info.dart';
import '../../core/widgets/coin_badge.dart';
import 'widgets/game_chrome.dart';

/// Game 5: 5x5 Gem Mines treasure board with progressive multipliers and Cash Out.
class GemMinesGameScreen extends StatefulWidget {
  const GemMinesGameScreen({super.key, required this.repository});

  final PlayMintRepository repository;

  @override
  State<GemMinesGameScreen> createState() => _GemMinesGameScreenState();
}

class _GemMinesGameScreenState extends State<GemMinesGameScreen> {
  static const int _boardSize = 25;
  static const int _baseStake = 15;

  final math.Random _random = math.Random();
  late Set<int> _minePositions;
  final Set<int> _revealed = <int>{};

  int _mineCount = 5;
  bool _busted = false;
  bool _cashedOut = false;

  GameInfo get _game => GameCatalog.byId(GameId.gemMines);

  @override
  void initState() {
    super.initState();
    _newBoard();
  }

  void _newBoard() {
    final indices = List<int>.generate(_boardSize, (i) => i)..shuffle(_random);
    _minePositions = indices.take(_mineCount).toSet();
    _revealed.clear();
    _busted = false;
    _cashedOut = false;
  }

  double get _multiplier {
    if (_revealed.isEmpty) return 1.0;
    final perGemStep = switch (_mineCount) {
      3 => 0.24,
      5 => 0.42,
      _ => 0.78,
    };
    return math.pow(1.0 + perGemStep, _revealed.length).toDouble();
  }

  int get _currentPot =>
      (_baseStake * _multiplier).round().clamp(_baseStake, 300);

  Future<void> _tapTile(int index) async {
    if (_busted || _cashedOut || _revealed.contains(index)) return;
    final haptics = widget.repository.snapshot.profile.hapticsEnabled;

    if (_minePositions.contains(index)) {
      Haptics.heavy(haptics);
      setState(() {
        _busted = true;
        _revealed.add(index);
      });
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      final outcome = await widget.repository.recordGameOutcome(
        gameId: GameId.gemMines,
        score: _revealed.length * 10,
        coinsEarned: 0,
        won: false,
      );
      if (!mounted) return;
      await showGameOutcomeDialog(
        context: context,
        game: _game,
        score: 0,
        outcome: outcome,
        currentBalance: widget.repository.snapshot.coinBalance,
        customSubtitle: 'You hit a hidden mine! Cash out earlier next round.',
        onPlayAgain: () {
          if (!mounted) return;
          setState(_newBoard);
        },
      );
      return;
    }

    Haptics.light(haptics);
    setState(() {
      _revealed.add(index);
    });

    if (_revealed.length >= _boardSize - _mineCount) {
      await _cashOut();
    }
  }

  Future<void> _cashOut() async {
    if (_busted || _cashedOut || _revealed.isEmpty) return;
    Haptics.heavy(widget.repository.snapshot.profile.hapticsEnabled);
    setState(() => _cashedOut = true);

    final payout = _currentPot;
    final outcome = await widget.repository.recordGameOutcome(
      gameId: GameId.gemMines,
      score: payout,
      coinsEarned: payout,
      won: true,
    );

    if (!mounted) return;
    await showGameOutcomeDialog(
      context: context,
      game: _game,
      score: payout,
      outcome: outcome,
      currentBalance: widget.repository.snapshot.coinBalance,
      customSubtitle:
          'Cashed out safely after ${_revealed.length} diamond(s) at ${_multiplier.toStringAsFixed(2)}x!',
      onPlayAgain: () {
        if (!mounted) return;
        setState(_newBoard);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pm = context.pm;
    final canChangeRisk = _revealed.isEmpty && !_busted && !_cashedOut;

    return Scaffold(
      appBar: GameAppBar(game: _game, repository: widget.repository),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                children: <Widget>[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: <Widget>[
                      GameHudChip(
                        label: 'Multiplier',
                        value: '${_multiplier.toStringAsFixed(2)}x',
                        color: pm.violetText,
                      ),
                      GameHudChip(
                        label: 'Current Pot',
                        value: _revealed.isEmpty
                            ? 'Tap a tile'
                            : '+$_currentPot 🪙',
                        semanticsValue: _revealed.isEmpty
                            ? 'Tap a tile to begin'
                            : '$_currentPot coins',
                        color: pm.goldText,
                      ),
                      GameHudChip(
                        label: 'Mines',
                        value: '$_mineCount Hidden',
                        color: pm.dangerText,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: <int>[3, 5, 8].map((count) {
                      return ChoiceChip(
                        label: Text('$count Mines'),
                        selected: _mineCount == count,
                        onSelected: canChangeRisk
                            ? (_) => setState(() {
                                  _mineCount = count;
                                  _newBoard();
                                })
                            : null,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  AspectRatio(
                    aspectRatio: 1,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 5,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                      ),
                      itemCount: _boardSize,
                      itemBuilder: (context, index) {
                        final isMine = _minePositions.contains(index);
                        final isRevealed = _revealed.contains(index);
                        final showMine = (_busted || _cashedOut) && isMine;
                        final row = (index ~/ 5) + 1;
                        final col = (index % 5) + 1;

                        Color bg = pm.surface;
                        Color border = pm.stroke;
                        IconData? icon;
                        Color iconColor = pm.textSecondary;
                        String stateLabel = 'unrevealed';

                        if (isRevealed && !isMine) {
                          bg = AppColors.mintPrimary.withValues(alpha: 0.22);
                          border = pm.mintText;
                          icon = Icons.diamond_rounded;
                          iconColor = pm.mintText;
                          stateLabel = 'diamond found';
                        } else if (showMine) {
                          bg = isRevealed
                              ? AppColors.coralDanger.withValues(alpha: 0.3)
                              : AppColors.coralDanger.withValues(alpha: 0.14);
                          border = pm.dangerText;
                          icon = Icons.dangerous_rounded;
                          iconColor = pm.dangerText;
                          stateLabel = 'mine';
                        }

                        return Semantics(
                          button: !isRevealed && !_busted && !_cashedOut,
                          label: 'Row $row Column $col, $stateLabel',
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: (isRevealed || _busted || _cashedOut)
                                  ? null
                                  : () => _tapTile(index),
                              borderRadius: BorderRadius.circular(14),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 140),
                                decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: border,
                                    width: isRevealed ? 1.8 : 1,
                                  ),
                                ),
                                child: Center(
                                  child: ExcludeSemantics(
                                    child: icon == null
                                        ? Icon(
                                            Icons.question_mark_rounded,
                                            size: 18,
                                            color: pm.textMuted,
                                          )
                                        : Icon(
                                            icon,
                                            size: 24,
                                            color: iconColor,
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed:
                          (_revealed.isNotEmpty && !_busted && !_cashedOut)
                              ? _cashOut
                              : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.mintDark,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      icon: const Icon(Icons.savings_rounded),
                      label: Text(
                        _revealed.isEmpty
                            ? 'Uncover at least 1 Gem to Cash Out'
                            : 'Cash Out +$_currentPot Coins',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
