import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/playmint_repository.dart';
import '../../../domain/models/game_info.dart';
import '../../core/widgets/coin_badge.dart';
import 'widgets/game_chrome.dart';

class _MathQuestion {
  const _MathQuestion({
    required this.prompt,
    required this.answer,
    required this.options,
  });

  final String prompt;
  final int answer;
  final List<int> options;
}

/// Game 7: 30-second rapid arithmetic quiz with streak multipliers and 3 hearts.
class MathBlitzGameScreen extends StatefulWidget {
  const MathBlitzGameScreen({super.key, required this.repository});

  final PlayMintRepository repository;

  @override
  State<MathBlitzGameScreen> createState() => _MathBlitzGameScreenState();
}

class _MathBlitzGameScreenState extends State<MathBlitzGameScreen> {
  static const int _matchSeconds = 30;
  final math.Random _random = math.Random();

  Timer? _timer;
  late _MathQuestion _question;
  int _timeLeft = _matchSeconds;
  int _lives = 3;
  int _score = 0;
  int _streak = 0;
  int _solvedCount = 0;
  bool _finished = false;
  String? _feedbackBanner;
  bool _feedbackCorrect = true;

  GameInfo get _game => GameCatalog.byId(GameId.mathBlitz);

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
    _timeLeft = _matchSeconds;
    _lives = 3;
    _score = 0;
    _streak = 0;
    _solvedCount = 0;
    _finished = false;
    _feedbackBanner = null;
    _question = _generateQuestion();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _finished) return;
      setState(() => _timeLeft -= 1);
      if (_timeLeft <= 0) {
        _finishMatch();
      }
    });
  }

  _MathQuestion _generateQuestion() {
    final tier = (_solvedCount ~/ 4).clamp(0, 3);
    final opRoll = _random.nextInt(3);

    int a;
    int b;
    int answer;
    String opSymbol;

    if (opRoll == 0) {
      a = 6 + _random.nextInt(15 + tier * 12);
      b = 4 + _random.nextInt(15 + tier * 10);
      answer = a + b;
      opSymbol = '+';
    } else if (opRoll == 1) {
      b = 3 + _random.nextInt(12 + tier * 8);
      answer = 4 + _random.nextInt(18 + tier * 10);
      a = b + answer;
      opSymbol = '−';
    } else {
      a = 2 + _random.nextInt(7 + tier * 3);
      b = 2 + _random.nextInt(8 + tier * 2);
      answer = a * b;
      opSymbol = '×';
    }

    final optionSet = <int>{answer};
    const deltas = <int>[-10, -4, -3, -2, -1, 1, 2, 3, 4, 10];
    while (optionSet.length < 4) {
      final candidate = answer + deltas[_random.nextInt(deltas.length)];
      if (candidate >= 0) {
        optionSet.add(candidate);
      }
    }

    final options = optionSet.toList()..shuffle(_random);
    return _MathQuestion(
      prompt: '$a $opSymbol $b = ?',
      answer: answer,
      options: options,
    );
  }

  void _submitAnswer(int selected) {
    if (_finished) return;
    final haptics = widget.repository.snapshot.profile.hapticsEnabled;

    if (selected == _question.answer) {
      Haptics.light(haptics);
      _streak += 1;
      _solvedCount += 1;
      final mult = (_streak ~/ 3 + 1).clamp(1, 3);
      setState(() {
        _score += 12 * mult;
        _feedbackCorrect = true;
        _feedbackBanner = 'Correct! +${12 * mult} pts (x$mult)';
        _question = _generateQuestion();
      });
    } else {
      Haptics.heavy(haptics);
      setState(() {
        _lives -= 1;
        _streak = 0;
        _feedbackCorrect = false;
        _feedbackBanner = 'Oops! Answer was ${_question.answer}';
      });
      if (_lives <= 0) {
        _finishMatch();
        return;
      }
      setState(() {
        _question = _generateQuestion();
      });
    }
  }

  Future<void> _finishMatch() async {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();

    final coins = _score <= 0 ? 10 : (_score * 0.65).round().clamp(12, 150);
    final outcome = await widget.repository.recordGameOutcome(
      gameId: GameId.mathBlitz,
      score: _score,
      coinsEarned: coins,
      won: _solvedCount >= 4 && _lives > 0,
    );

    if (!mounted) return;
    await showGameOutcomeDialog(
      context: context,
      game: _game,
      score: _score,
      outcome: outcome,
      currentBalance: widget.repository.snapshot.coinBalance,
      customSubtitle: 'Solved $_solvedCount equation(s) for $_score pts!',
      onPlayAgain: () {
        if (!mounted) return;
        setState(_startMatch);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pm = context.pm;
    final mult = (_streak ~/ 3 + 1).clamp(1, 3);

    return Scaffold(
      appBar: GameAppBar(game: _game, repository: widget.repository),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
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
                        value: '${_timeLeft}s',
                        color: pm.skyText,
                      ),
                      GameHudChip(
                        label: 'Streak',
                        value: 'x$mult',
                        color: pm.goldText,
                      ),
                      GameHudChip(
                        label: 'Lives',
                        value: '♥' * math.max(0, _lives),
                        semanticsValue: '$_lives lives remaining',
                        color: pm.dangerText,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  MintSurfaceCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 28,
                    ),
                    borderColor: pm.goldText.withValues(alpha: 0.5),
                    child: Column(
                      children: <Widget>[
                        Text(
                          'SOLVE FAST',
                          style: theme.textTheme.labelMedium,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _question.prompt,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                        if (_feedbackBanner != null) ...<Widget>[
                          const SizedBox(height: 10),
                          Semantics(
                            container: true,
                            liveRegion: true,
                            child: Text(
                              _feedbackBanner!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _feedbackCorrect
                                    ? pm.mintText
                                    : pm.dangerText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      mainAxisExtent: 86,
                    ),
                    itemCount: _question.options.length,
                    itemBuilder: (context, index) {
                      final option = _question.options[index];
                      return FilledButton(
                        onPressed: () => _submitAnswer(option),
                        style: FilledButton.styleFrom(
                          backgroundColor: pm.elevated,
                          foregroundColor: pm.textPrimary,
                          side: BorderSide(color: pm.stroke),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Text(
                          '$option',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      );
                    },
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
