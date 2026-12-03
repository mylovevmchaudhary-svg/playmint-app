import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/playmint_repository.dart';
import '../../../domain/models/game_info.dart';
import '../../core/widgets/coin_badge.dart';
import 'widgets/game_chrome.dart';

enum _DropKind { coin, gem, star, bomb }

class _FallingItem {
  _FallingItem({
    required this.x,
    required this.y,
    required this.speed,
    required this.kind,
  });

  double x;
  double y;
  final double speed;
  final _DropKind kind;
}

/// Game 3: 60fps arcade coin catcher with drag, button, and keyboard controls.
class SkyCatcherGameScreen extends StatefulWidget {
  const SkyCatcherGameScreen({super.key, required this.repository});

  final PlayMintRepository repository;

  @override
  State<SkyCatcherGameScreen> createState() => _SkyCatcherGameScreenState();
}

class _SkyCatcherGameScreenState extends State<SkyCatcherGameScreen>
    with SingleTickerProviderStateMixin {
  static const double _matchDuration = 35.0;

  late final Ticker _ticker;
  final math.Random _random = math.Random();
  final List<_FallingItem> _items = <_FallingItem>[];

  Duration _lastTick = Duration.zero;
  double _timeLeft = _matchDuration;
  double _spawnTimer = 0;
  double _basketX = 0.5;
  int _score = 0;
  int _lives = 3;
  bool _running = true;
  bool _finished = false;

  GameInfo get _game => GameCatalog.byId(GameId.skyCatcher);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _resetGame() {
    _items.clear();
    _lastTick = Duration.zero;
    _timeLeft = _matchDuration;
    _spawnTimer = 0;
    _basketX = 0.5;
    _score = 0;
    _lives = 3;
    _running = true;
    _finished = false;
    if (!_ticker.isActive) {
      _ticker.start();
    }
    setState(() {});
  }

  void _onTick(Duration elapsed) {
    if (!_running || _finished) return;
    if (_lastTick == Duration.zero) {
      _lastTick = elapsed;
      return;
    }

    final dt = ((elapsed - _lastTick).inMicroseconds / 1000000.0)
        .clamp(0.0, 0.05);
    _lastTick = elapsed;

    _timeLeft = math.max(0.0, _timeLeft - dt);
    _spawnTimer += dt;
    final spawnInterval = _timeLeft > 18 ? 0.58 : 0.42;

    if (_spawnTimer >= spawnInterval) {
      _spawnTimer = 0;
      _spawnItem();
    }

    final haptics = widget.repository.snapshot.profile.hapticsEnabled;
    for (var i = _items.length - 1; i >= 0; i--) {
      final item = _items[i];
      item.y += item.speed * dt;

      final caught =
          item.y >= 0.83 && item.y <= 0.93 && (item.x - _basketX).abs() <= 0.13;
      if (caught) {
        _items.removeAt(i);
        switch (item.kind) {
          case _DropKind.coin:
            _score += 10;
            Haptics.light(haptics);
          case _DropKind.gem:
            _score += 25;
            Haptics.medium(haptics);
          case _DropKind.star:
            _score += 40;
            Haptics.medium(haptics);
          case _DropKind.bomb:
            _lives -= 1;
            Haptics.heavy(haptics);
        }
      } else if (item.y > 1.05) {
        _items.removeAt(i);
      }
    }

    if (_timeLeft <= 0 || _lives <= 0) {
      _finishMatch();
      return;
    }

    if (mounted) setState(() {});
  }

  void _spawnItem() {
    final roll = _random.nextInt(100);
    final _DropKind kind;
    if (roll < 52) {
      kind = _DropKind.coin;
    } else if (roll < 74) {
      kind = _DropKind.gem;
    } else if (roll < 84) {
      kind = _DropKind.star;
    } else {
      kind = _DropKind.bomb;
    }

    _items.add(
      _FallingItem(
        x: 0.08 + _random.nextDouble() * 0.84,
        y: -0.05,
        speed: 0.34 + _random.nextDouble() * 0.24,
        kind: kind,
      ),
    );
  }

  Future<void> _finishMatch() async {
    if (_finished) return;
    _finished = true;
    _running = false;
    _ticker.stop();

    final coins = _score <= 0 ? 10 : (_score * 0.65).round().clamp(15, 180);
    final outcome = await widget.repository.recordGameOutcome(
      gameId: GameId.skyCatcher,
      score: _score,
      coinsEarned: coins,
      won: _lives > 0,
    );

    if (!mounted) return;
    await showGameOutcomeDialog(
      context: context,
      game: _game,
      score: _score,
      outcome: outcome,
      currentBalance: widget.repository.snapshot.coinBalance,
      customSubtitle: _lives > 0
          ? 'Wave survived! You caught $_score pts worth of loot.'
          : 'Hit 3 bombs! You still keep $coins Coins from your haul.',
      onPlayAgain: _resetGame,
    );
  }

  void _nudgeBasket(double delta) {
    if (!_running) return;
    setState(() {
      _basketX = (_basketX + delta).clamp(0.11, 0.89);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pm = context.pm;
    final potentialCoins =
        _score <= 0 ? 10 : (_score * 0.65).round().clamp(15, 180);

    return Scaffold(
      appBar: GameAppBar(game: _game, repository: widget.repository),
      body: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              _nudgeBasket(-0.1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              _nudgeBasket(0.1),
        },
        child: Focus(
          autofocus: true,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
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
                        color: pm.skyText,
                        icon: Icons.star_rounded,
                      ),
                      GameHudChip(
                        label: 'Time',
                        value: '${_timeLeft.ceil()}s',
                        color: pm.mintText,
                        icon: Icons.timer_rounded,
                      ),
                      GameHudChip(
                        label: 'Lives',
                        value: '♥' * math.max(0, _lives),
                        semanticsValue: '$_lives lives remaining',
                        color: pm.dangerText,
                        icon: Icons.favorite_rounded,
                      ),
                      GameHudChip(
                        label: 'Reward',
                        value: '+$potentialCoins 🪙',
                        semanticsValue: 'Estimated $potentialCoins coins',
                        color: pm.goldText,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Semantics(
                      label:
                          'Sky Catcher arena. Score $_score, $_lives lives left. Drag or use Left and Right buttons to move basket.',
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return GestureDetector(
                            onHorizontalDragUpdate: (details) {
                              if (!_running || constraints.maxWidth <= 0) return;
                              setState(() {
                                _basketX = (_basketX +
                                        details.delta.dx / constraints.maxWidth)
                                    .clamp(0.11, 0.89);
                              });
                            },
                            onTapDown: (details) {
                              if (!_running || constraints.maxWidth <= 0) return;
                              setState(() {
                                _basketX = (details.localPosition.dx /
                                        constraints.maxWidth)
                                    .clamp(0.11, 0.89);
                              });
                            },
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0E1629),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: pm.stroke),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: CustomPaint(
                                  painter: _SkyCatcherPainter(
                                    basketX: _basketX,
                                    items: _items,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _nudgeBasket(-0.12),
                          icon: const Icon(Icons.arrow_back_rounded),
                          label: const Text('Move Left'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _nudgeBasket(0.12),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Move Right'),
                        ),
                      ),
                    ],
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

class _SkyCatcherPainter extends CustomPainter {
  const _SkyCatcherPainter({required this.basketX, required this.items});

  final double basketX;
  final List<_FallingItem> items;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;
    for (var i = 1; i < 5; i++) {
      final gx = size.width * (i / 5);
      canvas.drawLine(Offset(gx, 0), Offset(gx, size.height), gridPaint);
    }

    for (final item in items) {
      final center = Offset(item.x * size.width, item.y * size.height);
      switch (item.kind) {
        case _DropKind.coin:
          canvas.drawCircle(center, 15, Paint()..color = AppColors.coinGold);
          canvas.drawCircle(
            center,
            10,
            Paint()
              ..color = const Color(0xFFFFF1B8)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2,
          );
        case _DropKind.gem:
          final path = Path()
            ..moveTo(center.dx, center.dy - 16)
            ..lineTo(center.dx + 14, center.dy)
            ..lineTo(center.dx, center.dy + 16)
            ..lineTo(center.dx - 14, center.dy)
            ..close();
          canvas.drawPath(path, Paint()..color = AppColors.skyAccent);
        case _DropKind.star:
          canvas.drawCircle(
            center,
            17,
            Paint()..color = AppColors.mintPrimary.withValues(alpha: 0.28),
          );
          canvas.drawCircle(center, 11, Paint()..color = AppColors.mintPrimary);
        case _DropKind.bomb:
          canvas.drawCircle(
            center,
            15,
            Paint()..color = AppColors.coralDanger,
          );
          canvas.drawLine(
            center.translate(-6, -6),
            center.translate(6, 6),
            Paint()
              ..color = Colors.white
              ..strokeWidth = 2.5
              ..strokeCap = StrokeCap.round,
          );
          canvas.drawLine(
            center.translate(6, -6),
            center.translate(-6, 6),
            Paint()
              ..color = Colors.white
              ..strokeWidth = 2.5
              ..strokeCap = StrokeCap.round,
          );
      }
    }

    final basketWidth = math.min(96.0, size.width * 0.24);
    final bx = basketX * size.width;
    final by = size.height * 0.88;
    final basketRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(bx, by), width: basketWidth, height: 22),
      const Radius.circular(12),
    );
    canvas.drawRRect(
      basketRect,
      Paint()
        ..shader = const LinearGradient(
          colors: <Color>[AppColors.mintPrimary, AppColors.skyAccent],
        ).createShader(basketRect.outerRect),
    );
  }

  @override
  bool shouldRepaint(covariant _SkyCatcherPainter oldDelegate) => true;
}
