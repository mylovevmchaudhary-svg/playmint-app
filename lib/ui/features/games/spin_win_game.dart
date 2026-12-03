import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/playmint_repository.dart';
import '../../../domain/models/game_info.dart';
import '../../core/widgets/coin_badge.dart';
import 'widgets/game_chrome.dart';

/// Game 1: 8-slice physics-eased Lucky Spin Wheel awarding 10 to 250 Coins.
class SpinWinGameScreen extends StatefulWidget {
  const SpinWinGameScreen({super.key, required this.repository});

  final PlayMintRepository repository;

  @override
  State<SpinWinGameScreen> createState() => _SpinWinGameScreenState();
}

class _SpinWinGameScreenState extends State<SpinWinGameScreen>
    with SingleTickerProviderStateMixin {
  static const List<int> _prizes = <int>[10, 50, 20, 100, 15, 250, 30, 40];
  static const List<Color> _sliceColors = <Color>[
    Color(0xFF047857),
    Color(0xFF5B21B6),
    Color(0xFF0369A1),
    Color(0xFFB45309),
    Color(0xFFBE185D),
    Color(0xFFFFC83D),
    Color(0xFF0F766E),
    Color(0xFF4338CA),
  ];

  late final AnimationController _controller;
  late Animation<double> _angleAnim;
  final math.Random _random = math.Random();

  double _currentAngle = 0;
  bool _isSpinning = false;
  int _pendingPrize = 0;
  int? _lastWonCoins;

  GameInfo get _game => GameCatalog.byId(GameId.spinWin);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3800),
    );
    _angleAnim = AlwaysStoppedAnimation<double>(_currentAngle);
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && _isSpinning) {
        _onSpinCompleted();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _spin() {
    if (_isSpinning) return;
    final snapshot = widget.repository.snapshot;
    if (snapshot.spinTickets <= 0) return;

    Haptics.medium(snapshot.profile.hapticsEnabled);

    const weights = <int>[22, 14, 20, 8, 22, 3, 18, 13];
    final totalWeight = weights.fold<int>(0, (sum, w) => sum + w);
    var roll = _random.nextInt(totalWeight);
    var targetIndex = 0;
    for (var i = 0; i < weights.length; i++) {
      roll -= weights[i];
      if (roll < 0) {
        targetIndex = i;
        break;
      }
    }

    final sliceAngle = (2 * math.pi) / _prizes.length;
    final desiredMod =
        (2 * math.pi - (targetIndex * sliceAngle) % (2 * math.pi)) %
            (2 * math.pi);
    final currentMod = _currentAngle % (2 * math.pi);
    final forwardDelta = (desiredMod - currentMod + 2 * math.pi) % (2 * math.pi);
    final jitter = (_random.nextDouble() - 0.5) * sliceAngle * 0.45;
    final endAngle = _currentAngle + (2 * math.pi * 5) + forwardDelta + jitter;

    setState(() {
      _isSpinning = true;
      _pendingPrize = _prizes[targetIndex];
      _angleAnim = Tween<double>(
        begin: _currentAngle,
        end: endAngle,
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart),
      );
    });

    _currentAngle = endAngle;
    _controller.forward(from: 0);
  }

  Future<void> _onSpinCompleted() async {
    final prize = _pendingPrize;
    setState(() {
      _isSpinning = false;
      _lastWonCoins = prize;
    });

    Haptics.heavy(widget.repository.snapshot.profile.hapticsEnabled);
    final outcome = await widget.repository.recordGameOutcome(
      gameId: GameId.spinWin,
      score: prize,
      coinsEarned: prize,
      won: true,
    );

    if (!mounted) return;
    await showGameOutcomeDialog(
      context: context,
      game: _game,
      score: prize,
      outcome: outcome,
      currentBalance: widget.repository.snapshot.coinBalance,
      customSubtitle: 'The wheel landed on +$prize Coins!',
      onPlayAgain: () {
        if (widget.repository.snapshot.spinTickets > 0) {
          _spin();
        }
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
          final tickets = widget.repository.snapshot.spinTickets;
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    children: <Widget>[
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: <Widget>[
                          GameHudChip(
                            label: 'Spin Tickets',
                            value: '$tickets Left',
                            color: pm.goldText,
                            icon: Icons.confirmation_number_rounded,
                          ),
                          GameHudChip(
                            label: 'Last Spin',
                            value: _lastWonCoins == null
                                ? '--'
                                : '+$_lastWonCoins coins',
                            color: pm.mintText,
                            icon: Icons.auto_awesome_rounded,
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Semantics(
                        label: _isSpinning
                            ? 'Lucky prize wheel spinning'
                            : 'Lucky prize wheel with rewards from 10 to 250 coins',
                        child: SizedBox(
                          width: 300,
                          height: 318,
                          child: Stack(
                            alignment: Alignment.center,
                            children: <Widget>[
                              Positioned(
                                top: 18,
                                child: AnimatedBuilder(
                                  animation: _angleAnim,
                                  builder: (context, _) {
                                    return CustomPaint(
                                      size: const Size(288, 288),
                                      painter: _SpinWheelPainter(
                                        angle: _angleAnim.value,
                                        prizes: _prizes,
                                        colors: _sliceColors,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const Positioned(
                                top: 2,
                                child: ExcludeSemantics(
                                  child: Icon(
                                    Icons.arrow_drop_down_rounded,
                                    size: 48,
                                    color: Colors.white,
                                    shadows: <Shadow>[
                                      Shadow(
                                        color: Colors.black87,
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (tickets > 0)
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _isSpinning ? null : _spin,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.coinGold,
                              foregroundColor: const Color(0xFF281900),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            icon: const Icon(Icons.casino_rounded),
                            label: Text(
                              _isSpinning ? 'Spinning...' : 'SPIN WHEEL',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        )
                      else
                        MintSurfaceCard(
                          child: Column(
                            children: <Widget>[
                              Text(
                                'Out of Spin Tickets',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Play other games for bonus tickets or grab a free refill now.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                onPressed: () => widget.repository
                                    .rechargeTickets(GameId.spinWin),
                                icon: const Icon(Icons.bolt_rounded),
                                label: const Text('Get +2 Free Spins'),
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

class _SpinWheelPainter extends CustomPainter {
  const _SpinWheelPainter({
    required this.angle,
    required this.prizes,
    required this.colors,
  });

  final double angle;
  final List<int> prizes;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    final sliceAngle = (2 * math.pi) / prizes.length;

    canvas.drawCircle(
      center,
      radius + 8,
      Paint()
        ..color = const Color(0xFF1F2A48)
        ..style = PaintingStyle.fill,
    );

    canvas.drawCircle(
      center,
      radius + 6,
      Paint()
        ..color = AppColors.coinGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final rect = Rect.fromCircle(center: Offset.zero, radius: radius);
    for (var i = 0; i < prizes.length; i++) {
      final sliceColor = colors[i % colors.length];
      final start = -math.pi / 2 - sliceAngle / 2 + i * sliceAngle;
      canvas.drawArc(rect, start, sliceAngle, true, Paint()..color = sliceColor);

      canvas.drawArc(
        rect,
        start,
        sliceAngle,
        true,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );

      final isLightSlice = sliceColor == AppColors.coinGold;
      canvas.save();
      canvas.rotate(i * sliceAngle);
      final tp = TextPainter(
        text: TextSpan(
          text: '${prizes[i]}',
          style: TextStyle(
            color: isLightSlice ? const Color(0xFF1E293B) : Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(-tp.width / 2, -radius * 0.72));
      canvas.restore();
    }

    canvas.restore();

    canvas.drawCircle(center, 24, Paint()..color = const Color(0xFF0E1526));
    canvas.drawCircle(
      center,
      24,
      Paint()
        ..color = AppColors.coinGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawCircle(center, 8, Paint()..color = AppColors.coinGold);
  }

  @override
  bool shouldRepaint(covariant _SpinWheelPainter oldDelegate) {
    return oldDelegate.angle != angle;
  }
}
