import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/playmint_repository.dart';
import '../../../domain/models/game_info.dart';
import '../../core/widgets/coin_badge.dart';
import 'widgets/game_chrome.dart';

/// Game 2: Interactive metallic foil Scratch Card revealing 3x3 prize tiles.
class ScratchCardGameScreen extends StatefulWidget {
  const ScratchCardGameScreen({super.key, required this.repository});

  final PlayMintRepository repository;

  @override
  State<ScratchCardGameScreen> createState() => _ScratchCardGameScreenState();
}

class _ScratchCardGameScreenState extends State<ScratchCardGameScreen> {
  static const int _gridCells = 10;
  static const List<int> _prizeTiers = <int>[20, 35, 55, 90, 150];

  final math.Random _random = math.Random();
  final List<List<Offset>> _strokes = <List<Offset>>[];
  final Set<int> _scratchedGrid = <int>{};

  late List<IconData> _cardIcons;
  late IconData _winningIcon;
  late int _cardPrize;
  bool _revealed = false;
  bool _submitting = false;

  GameInfo get _game => GameCatalog.byId(GameId.scratchGold);

  @override
  void initState() {
    super.initState();
    _generateNewCard();
  }

  void _generateNewCard() {
    const iconPool = <IconData>[
      Icons.star_rounded,
      Icons.bolt_rounded,
      Icons.monetization_on_rounded,
      Icons.diamond_rounded,
      Icons.workspace_premium_rounded,
    ];
    const weights = <int>[30, 26, 22, 14, 8];
    final total = weights.fold<int>(0, (s, w) => s + w);
    var roll = _random.nextInt(total);
    var tierIndex = 0;
    for (var i = 0; i < weights.length; i++) {
      roll -= weights[i];
      if (roll < 0) {
        tierIndex = i;
        break;
      }
    }

    _winningIcon = iconPool[tierIndex];
    _cardPrize = _prizeTiers[tierIndex];

    final decoys = iconPool.where((ic) => ic != _winningIcon).toList();
    final tiles = <IconData>[
      _winningIcon,
      _winningIcon,
      _winningIcon,
      for (var i = 0; i < 6; i++) decoys[_random.nextInt(decoys.length)],
    ]..shuffle(_random);

    _cardIcons = tiles;
    _strokes.clear();
    _scratchedGrid.clear();
    _revealed = false;
    _submitting = false;
  }

  void _recordPoint(Offset localPos, Size cardSize) {
    if (_revealed || _submitting) return;
    if (widget.repository.snapshot.scratchTickets <= 0) return;

    setState(() {
      if (_strokes.isEmpty) {
        _strokes.add(<Offset>[localPos]);
      } else {
        _strokes.last.add(localPos);
      }

      final gx = (localPos.dx / cardSize.width * _gridCells)
          .floor()
          .clamp(0, _gridCells - 1);
      final gy = (localPos.dy / cardSize.height * _gridCells)
          .floor()
          .clamp(0, _gridCells - 1);

      for (var dx = -1; dx <= 1; dx++) {
        for (var dy = -1; dy <= 1; dy++) {
          final nx = (gx + dx).clamp(0, _gridCells - 1);
          final ny = (gy + dy).clamp(0, _gridCells - 1);
          _scratchedGrid.add(ny * _gridCells + nx);
        }
      }
    });

    if (_scratchedGrid.length >= 55) {
      _revealCard();
    }
  }

  Future<void> _revealCard() async {
    if (_revealed || _submitting) return;
    if (widget.repository.snapshot.scratchTickets <= 0) return;

    setState(() {
      _revealed = true;
      _submitting = true;
    });

    Haptics.heavy(widget.repository.snapshot.profile.hapticsEnabled);
    final outcome = await widget.repository.recordGameOutcome(
      gameId: GameId.scratchGold,
      score: _cardPrize,
      coinsEarned: _cardPrize,
      won: true,
    );

    if (!mounted) return;
    await showGameOutcomeDialog(
      context: context,
      game: _game,
      score: _cardPrize,
      outcome: outcome,
      currentBalance: widget.repository.snapshot.coinBalance,
      customSubtitle: 'Matched 3 prize symbols for +$_cardPrize Coins!',
      onPlayAgain: () {
        if (!mounted) return;
        setState(_generateNewCard);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pm = context.pm;

    return Scaffold(
      appBar: GameAppBar(game: _game, repository: widget.repository),
      body: ListenableBuilder(
        listenable: widget.repository,
        builder: (context, _) {
          final tickets = widget.repository.snapshot.scratchTickets;
          final pct = _scratchedGrid.length.clamp(0, 100);

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    children: <Widget>[
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: <Widget>[
                          GameHudChip(
                            label: 'Scratch Cards',
                            value: '$tickets Left',
                            color: pm.mintText,
                            icon: Icons.style_rounded,
                          ),
                          GameHudChip(
                            label: 'Scratched',
                            value: _revealed ? '100%' : '$pct%',
                            color: pm.goldText,
                            icon: Icons.cleaning_services_rounded,
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      if (tickets > 0 || _revealed) ...<Widget>[
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final cardSize = math.min(
                              constraints.maxWidth,
                              320.0,
                            );
                            final boxSize = Size(cardSize, cardSize * 0.92);
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: SizedBox(
                                width: boxSize.width,
                                height: boxSize.height,
                                child: Stack(
                                  children: <Widget>[
                                    Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: pm.surface,
                                        border: Border.all(
                                          color: pm.goldText,
                                          width: 2,
                                        ),
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                      child: Column(
                                        children: <Widget>[
                                          Text(
                                            'PRIZE: +$_cardPrize COINS',
                                            style: TextStyle(
                                              color: pm.goldText,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 15,
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          Expanded(
                                            child: GridView.builder(
                                              physics:
                                                  const NeverScrollableScrollPhysics(),
                                              gridDelegate:
                                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: 3,
                                                mainAxisSpacing: 8,
                                                crossAxisSpacing: 8,
                                              ),
                                              itemCount: 9,
                                              itemBuilder: (context, index) {
                                                final isWin =
                                                    _cardIcons[index] ==
                                                        _winningIcon;
                                                return Container(
                                                  decoration: BoxDecoration(
                                                    color: isWin
                                                        ? AppColors.coinGold
                                                            .withValues(
                                                            alpha: 0.22,
                                                          )
                                                        : pm.elevated,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      14,
                                                    ),
                                                    border: Border.all(
                                                      color: isWin
                                                          ? pm.goldText
                                                          : pm.stroke,
                                                    ),
                                                  ),
                                                  child: Icon(
                                                    _cardIcons[index],
                                                    size: 30,
                                                    color: isWin
                                                        ? pm.goldText
                                                        : pm.textSecondary,
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (!_revealed)
                                      Semantics(
                                        label:
                                            'Scratch card foil, $pct percent scratched. Drag to scratch or use Quick Reveal Card button below.',
                                        child: GestureDetector(
                                          onPanStart: (details) {
                                            _strokes.add(<Offset>[]);
                                            _recordPoint(
                                              details.localPosition,
                                              boxSize,
                                            );
                                          },
                                          onPanUpdate: (details) =>
                                              _recordPoint(
                                            details.localPosition,
                                            boxSize,
                                          ),
                                          child: CustomPaint(
                                            size: boxSize,
                                            painter: _FoilMaskPainter(
                                              strokes: _strokes,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _revealed ? null : _revealCard,
                            icon: const Icon(Icons.auto_awesome_rounded),
                            label: Text(
                              _revealed
                                  ? 'Revealed!'
                                  : 'Quick Reveal Card',
                            ),
                          ),
                        ),
                      ] else
                        MintSurfaceCard(
                          child: Column(
                            children: <Widget>[
                              Text(
                                'Out of Scratch Cards',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Play other games for bonus cards or grab a free refill now.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                onPressed: () => widget.repository
                                    .rechargeTickets(GameId.scratchGold),
                                icon: const Icon(Icons.bolt_rounded),
                                label: const Text('Get +2 Free Cards'),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FoilMaskPainter extends CustomPainter {
  const _FoilMaskPainter({required this.strokes});

  final List<List<Offset>> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.saveLayer(rect, Paint());

    final foilPaint = Paint()
      ..shader = const LinearGradient(
        colors: <Color>[
          Color(0xFFCBD5E1),
          Color(0xFFE2E8F0),
          Color(0xFF94A3B8),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);
    canvas.drawRect(rect, foilPaint);

    final stripePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 14;
    for (double x = -size.height; x < size.width + size.height; x += 48) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height * 0.6, size.height),
        stripePaint,
      );
    }

    final tp = TextPainter(
      text: const TextSpan(
        text: 'SCRATCH HERE\nTO WIN COINS',
        style: TextStyle(
          color: Color(0xFF0F172A),
          fontSize: 20,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.8,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 32);
    tp.paint(
      canvas,
      Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2),
    );

    final clearPaint = Paint()
      ..blendMode = BlendMode.clear
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 36
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.length == 1) {
        canvas.drawCircle(
          stroke.first,
          18,
          Paint()..blendMode = BlendMode.clear,
        );
      } else if (stroke.length > 1) {
        final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
        for (var i = 1; i < stroke.length; i++) {
          path.lineTo(stroke[i].dx, stroke[i].dy);
        }
        canvas.drawPath(path, clearPaint);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FoilMaskPainter oldDelegate) => true;
}
