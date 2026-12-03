import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/playmint_repository.dart';
import '../../../domain/models/game_info.dart';
import '../../core/widgets/coin_badge.dart';
import 'widgets/game_chrome.dart';

class _MemoryCard {
  const _MemoryCard({
    required this.pairId,
    required this.label,
    required this.icon,
    required this.darkColor,
    required this.lightColor,
    this.isFlipped = false,
    this.isMatched = false,
  });

  final int pairId;
  final String label;
  final IconData icon;
  final Color darkColor;
  final Color lightColor;
  final bool isFlipped;
  final bool isMatched;

  _MemoryCard copyWith({bool? isFlipped, bool? isMatched}) {
    return _MemoryCard(
      pairId: pairId,
      label: label,
      icon: icon,
      darkColor: darkColor,
      lightColor: lightColor,
      isFlipped: isFlipped ?? this.isFlipped,
      isMatched: isMatched ?? this.isMatched,
    );
  }
}

/// Game 6: 4x4 3D flip memory pair puzzle awarding efficiency bonuses.
class MindMatchGameScreen extends StatefulWidget {
  const MindMatchGameScreen({super.key, required this.repository});

  final PlayMintRepository repository;

  @override
  State<MindMatchGameScreen> createState() => _MindMatchGameScreenState();
}

class _MindMatchGameScreenState extends State<MindMatchGameScreen> {
  final math.Random _random = math.Random();
  late List<_MemoryCard> _cards;
  Timer? _clockTimer;

  int? _firstIndex;
  bool _busyComparing = false;
  int _moves = 0;
  int _elapsedSeconds = 0;
  int _matchedPairs = 0;
  bool _finished = false;

  GameInfo get _game => GameCatalog.byId(GameId.mindMatch);

  @override
  void initState() {
    super.initState();
    _resetBoard();
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  void _resetBoard() {
    _clockTimer?.cancel();
    const specs = <(String, IconData, Color, Color)>[
      ('Diamond', Icons.diamond_rounded, AppColors.skyAccent, Color(0xFF0369A1)),
      (
        'Flame',
        Icons.local_fire_department_rounded,
        AppColors.coralDanger,
        Color(0xFFBE123C),
      ),
      ('Bolt', Icons.bolt_rounded, AppColors.coinGold, Color(0xFF92400E)),
      (
        'Rocket',
        Icons.rocket_launch_rounded,
        AppColors.electricViolet,
        Color(0xFF5B21B6),
      ),
      ('Leaf', Icons.eco_rounded, AppColors.mintPrimary, Color(0xFF047857)),
      (
        'Crown',
        Icons.workspace_premium_rounded,
        Color(0xFFF472B6),
        Color(0xFF9D174D),
      ),
      (
        'Controller',
        Icons.sports_esports_rounded,
        Color(0xFF38BDF8),
        Color(0xFF1D4ED8),
      ),
      ('Star', Icons.star_rounded, Color(0xFFFBBF24), Color(0xFFB45309)),
    ];

    final deck = <_MemoryCard>[
      for (var i = 0; i < specs.length; i++) ...<_MemoryCard>[
        _MemoryCard(
          pairId: i,
          label: specs[i].$1,
          icon: specs[i].$2,
          darkColor: specs[i].$3,
          lightColor: specs[i].$4,
        ),
        _MemoryCard(
          pairId: i,
          label: specs[i].$1,
          icon: specs[i].$2,
          darkColor: specs[i].$3,
          lightColor: specs[i].$4,
        ),
      ],
    ]..shuffle(_random);

    _cards = deck;
    _firstIndex = null;
    _busyComparing = false;
    _moves = 0;
    _elapsedSeconds = 0;
    _matchedPairs = 0;
    _finished = false;

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _finished) return;
      setState(() => _elapsedSeconds += 1);
    });
  }

  Future<void> _onTapCard(int index) async {
    if (_finished || _busyComparing) return;
    final card = _cards[index];
    if (card.isFlipped || card.isMatched) return;

    final haptics = widget.repository.snapshot.profile.hapticsEnabled;
    Haptics.light(haptics);

    setState(() {
      _cards[index] = card.copyWith(isFlipped: true);
    });

    if (_firstIndex == null) {
      _firstIndex = index;
      return;
    }

    final firstIdx = _firstIndex!;
    _firstIndex = null;
    _moves += 1;

    if (_cards[firstIdx].pairId == _cards[index].pairId) {
      Haptics.medium(haptics);
      setState(() {
        _cards[firstIdx] = _cards[firstIdx].copyWith(isMatched: true);
        _cards[index] = _cards[index].copyWith(isMatched: true);
        _matchedPairs += 1;
      });
      if (_matchedPairs >= 8) {
        await _completeMatch();
      }
    } else {
      _busyComparing = true;
      await Future<void>.delayed(const Duration(milliseconds: 520));
      if (!mounted) return;
      setState(() {
        _cards[firstIdx] = _cards[firstIdx].copyWith(isFlipped: false);
        _cards[index] = _cards[index].copyWith(isFlipped: false);
        _busyComparing = false;
      });
    }
  }

  Future<void> _completeMatch() async {
    if (_finished) return;
    _finished = true;
    _clockTimer?.cancel();

    final score = math.max<int>(40, 220 - (_moves * 5) - _elapsedSeconds);
    final rawCoins = 40 +
        math.max<int>(0, (24 - _moves) * 4) +
        math.max<int>(0, 45 - _elapsedSeconds);
    final coins = rawCoins.clamp(40, 120).toInt();

    final outcome = await widget.repository.recordGameOutcome(
      gameId: GameId.mindMatch,
      score: score,
      coinsEarned: coins,
      won: true,
    );

    if (!mounted) return;
    await showGameOutcomeDialog(
      context: context,
      game: _game,
      score: score,
      outcome: outcome,
      currentBalance: widget.repository.snapshot.coinBalance,
      customSubtitle:
          'All 8 pairs matched in $_moves moves (${_elapsedSeconds}s)!',
      onPlayAgain: () {
        if (!mounted) return;
        setState(_resetBoard);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pm = context.pm;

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
                        label: 'Pairs',
                        value: '$_matchedPairs / 8',
                        color: pm.mintText,
                      ),
                      GameHudChip(
                        label: 'Moves',
                        value: '$_moves',
                        color: pm.skyText,
                      ),
                      GameHudChip(
                        label: 'Time',
                        value: '${_elapsedSeconds}s',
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
                          itemCount: _cards.length,
                          itemBuilder: (context, index) {
                            final card = _cards[index];
                            final faceUp = card.isFlipped || card.isMatched;
                            final cardColor =
                                pm.isDark ? card.darkColor : card.lightColor;
                            final semanticLabel = card.isMatched
                                ? 'Card ${index + 1}, ${card.label}, matched'
                                : card.isFlipped
                                    ? 'Card ${index + 1}, ${card.label}, face up'
                                    : 'Card ${index + 1}, face down';

                            return Semantics(
                              button: !faceUp,
                              label: semanticLabel,
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: faceUp ? null : () => _onTapCard(index),
                                  borderRadius: BorderRadius.circular(16),
                                  child: TweenAnimationBuilder<double>(
                                    tween: Tween<double>(
                                      begin: 0,
                                      end: faceUp ? 1.0 : 0.0,
                                    ),
                                    duration: const Duration(milliseconds: 220),
                                    builder: (context, value, _) {
                                      final angle = value * math.pi;
                                      final isFront = value >= 0.5;
                                      return Transform(
                                        alignment: Alignment.center,
                                        transform: Matrix4.identity()
                                          ..setEntry(3, 2, 0.001)
                                          ..rotateY(angle),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: isFront
                                                ? cardColor.withValues(
                                                    alpha: 0.18,
                                                  )
                                                : pm.surface,
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            border: Border.all(
                                              color: card.isMatched
                                                  ? pm.mintText
                                                  : isFront
                                                      ? cardColor
                                                      : pm.stroke,
                                              width: isFront ? 1.8 : 1,
                                            ),
                                          ),
                                          child: Center(
                                            child: ExcludeSemantics(
                                              child: isFront
                                                  ? Transform(
                                                      alignment:
                                                          Alignment.center,
                                                      transform:
                                                          Matrix4.identity()
                                                            ..rotateY(math.pi),
                                                      child: Icon(
                                                        card.icon,
                                                        size: 30,
                                                        color: cardColor,
                                                      ),
                                                    )
                                                  : Icon(
                                                      Icons
                                                          .question_mark_rounded,
                                                      size: 22,
                                                      color: pm.textMuted,
                                                    ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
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
