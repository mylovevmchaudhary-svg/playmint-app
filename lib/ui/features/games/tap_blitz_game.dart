import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/playmint_repository.dart';
import '../../../domain/models/game_info.dart';
import '../../core/widgets/coin_badge.dart';
import 'widgets/game_chrome.dart';

enum _TapTargetKind { coin, diamond, bomb }

class _TapCell {
  const _TapCell({required this.kind, required this.ttlTicks});

  final _TapTargetKind kind;
  final int ttlTicks;

  _TapCell decrement() => _TapCell(kind: kind, ttlTicks: ttlTicks - 1);
}

/// Game 4: Fast 4x4 reflex tap arena with combo multiplier up to 4x.
class TapBlitzGameScreen extends StatefulWidget {
  const TapBlitzGameScreen({super.key, required this.repository});

  final PlayMintRepository repository;

  @override
  State<TapBlitzGameScreen> createState() => _TapBlitzGameScreenState();
}

class _TapBlitzGameScreenState extends State<TapBlitzGameScreen> {
  static const int _totalTicks = 125; // 25 seconds at 200ms per tick.
  final math.Random _random = math.Random();
  final List<_TapCell?> _cells = List<_TapCell?>.filled(16, null);

  Timer? _timer;
  int _ticksLeft = _totalTicks;
  int _score = 0;
  int _combo = 0;
  bool _finished = false;

  GameInfo get _game => GameCatalog.byId(GameId.tapBlitz);

  @override
  void initState() {
    super.initState();
    _startMatch();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startMatch() {
    _timer?.cancel();
    for (var i = 0; i < _cells.length; i++) {
      _cells[i] = null;
    }
    _ticksLeft = _totalTicks;
    _score = 0;
    _combo = 0;
    _finished = false;
    _spawnTargets(2);

    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (!mounted || _finished) return;
      setState(() {
        _ticksLeft -= 1;
        var activeCount = 0;
        for (var i = 0; i < _cells.length; i++) {
          final cell = _cells[i];
          if (cell != null) {
            final next = cell.decrement();
            if (next.ttlTicks <= 0) {
              _cells[i] = null;
            } else {
              _cells[i] = next;
              activeCount += 1;
            }
          }
        }
        if (activeCount < 3 && _random.nextDouble() < 0.72) {
          _spawnTargets(1);
        }
      });

      if (_ticksLeft <= 0) {
        _finishMatch();
      }
    });
  }

  void _spawnTargets(int count) {
    final emptyIndices = <int>[
      for (var i = 0; i < _cells.length; i++)
        if (_cells[i] == null) i,
    ];
    if (emptyIndices.isEmpty) return;
    emptyIndices.shuffle(_random);

    for (var i = 0; i < math.min(count, emptyIndices.length); i++) {
      final roll = _random.nextInt(100);
      final _TapTargetKind kind;
      final int ttl;
      if (roll < 55) {
        kind = _TapTargetKind.coin;
        ttl = 7;
      } else if (roll < 80) {
        kind = _TapTargetKind.diamond;
        ttl = 5;
      } else {
        kind = _TapTargetKind.bomb;
        ttl = 7;
      }
      _cells[emptyIndices[i]] = _TapCell(kind: kind, ttlTicks: ttl);
    }
  }

  void _tapCell(int index) {
    if (_finished) return;
    final cell = _cells[index];
    if (cell == null) return;

    final haptics = widget.repository.snapshot.profile.hapticsEnabled;
    setState(() {
      _cells[index] = null;
      switch (cell.kind) {
        case _TapTargetKind.coin:
          _combo += 1;
          final mult = (_combo ~/ 3 + 1).clamp(1, 4);
          _score += 10 * mult;
          Haptics.light(haptics);
        case _TapTargetKind.diamond:
          _combo += 1;
          final mult = (_combo ~/ 3 + 1).clamp(1, 4);
          _score += 20 * mult;
          Haptics.medium(haptics);
        case _TapTargetKind.bomb:
          _combo = 0;
          _score = math.max(0, _score - 20);
          Haptics.heavy(haptics);
      }
    });
  }

  Future<void> _finishMatch() async {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();

    final coins = _score <= 0 ? 10 : (_score / 3.5).round().clamp(12, 140);
    final outcome = await widget.repository.recordGameOutcome(
      gameId: GameId.tapBlitz,
      score: _score,
      coinsEarned: coins,
      won: _score >= 40,
    );

    if (!mounted) return;
    await showGameOutcomeDialog(
      context: context,
      game: _game,
      score: _score,
      outcome: outcome,
      currentBalance: widget.repository.snapshot.coinBalance,
      customSubtitle: 'Reflex round finished with $_score pts!',
      onPlayAgain: _startMatch,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pm = context.pm;
    final secondsLeft = (_ticksLeft / 5).ceil();
    final multiplier = (_combo ~/ 3 + 1).clamp(1, 4);
    final previewCoins =
        _score <= 0 ? 10 : (_score / 3.5).round().clamp(12, 140);

    return Scaffold(
      appBar: GameAppBar(game: _game, repository: widget.repository),
      body: SafeArea(
        child: Padding(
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
                        label: 'Score',
                        value: '$_score',
                        color: pm.mintText,
                      ),
                      GameHudChip(
                        label: 'Time',
                        value: '${secondsLeft}s',
                        color: pm.skyText,
                      ),
                      GameHudChip(
                        label: 'Combo',
                        value: 'x$multiplier',
                        color: pm.violetText,
                      ),
                      GameHudChip(
                        label: 'Est. Coins',
                        value: '+$previewCoins 🪙',
                        semanticsValue: '$previewCoins coins',
                        color: pm.goldText,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                          ),
                          itemCount: 16,
                          itemBuilder: (context, index) {
                            final cell = _cells[index];
                            final Color bg;
                            final Color border;
                            final String semanticLabel;
                            IconData? icon;
                            Color iconColor = pm.textPrimary;

                            if (cell == null) {
                              bg = pm.surface;
                              border = pm.stroke;
                              semanticLabel = 'Pad ${index + 1}, empty';
                            } else {
                              switch (cell.kind) {
                                case _TapTargetKind.coin:
                                  bg = AppColors.coinGold
                                      .withValues(alpha: 0.22);
                                  border = pm.goldText;
                                  icon = Icons.monetization_on_rounded;
                                  iconColor = pm.goldText;
                                  semanticLabel =
                                      'Pad ${index + 1}, coin target, tap';
                                case _TapTargetKind.diamond:
                                  bg = AppColors.skyAccent
                                      .withValues(alpha: 0.22);
                                  border = pm.skyText;
                                  icon = Icons.diamond_rounded;
                                  iconColor = pm.skyText;
                                  semanticLabel =
                                      'Pad ${index + 1}, diamond bonus, tap';
                                case _TapTargetKind.bomb:
                                  bg = AppColors.coralDanger
                                      .withValues(alpha: 0.22);
                                  border = pm.dangerText;
                                  icon = Icons.dangerous_rounded;
                                  iconColor = pm.dangerText;
                                  semanticLabel =
                                      'Pad ${index + 1}, bomb trap, do not tap';
                              }
                            }

                            return Semantics(
                              button: cell != null,
                              label: semanticLabel,
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: cell == null
                                      ? null
                                      : () => _tapCell(index),
                                  borderRadius: BorderRadius.circular(18),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 110),
                                    decoration: BoxDecoration(
                                      color: bg,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: border,
                                        width: cell == null ? 1 : 2,
                                      ),
                                    ),
                                    child: icon == null
                                        ? null
                                        : ExcludeSemantics(
                                            child: Icon(
                                              icon,
                                              size: 32,
                                              color: iconColor,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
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
