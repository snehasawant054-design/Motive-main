import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../utils/quotes_data.dart';

class ActivitiesScreen extends StatelessWidget {
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Fun Activities')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Wellness Games 🎮',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Take a break and have some fun!',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 24),
            _buildActivityCard(
              context,
              title: 'Emoji Memory Match',
              subtitle: 'Test your focus with emoji pairs',
              icon: Icons.grid_view_rounded,
              color: const Color(0xFF6C63FF),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MemoryMatchGame()),
              ),
            ),
            const SizedBox(height: 14),
            _buildActivityCard(
              context,
              title: 'Positive Affirmations',
              subtitle: 'Tap for a boost of positivity',
              icon: Icons.favorite_rounded,
              color: const Color(0xFFEF5350),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AffirmationScreen()),
              ),
            ),
            const SizedBox(height: 14),
            _buildActivityCard(
              context,
              title: 'Gratitude Spin',
              subtitle: 'Spin the wheel for a gratitude prompt',
              icon: Icons.casino_rounded,
              color: const Color(0xFF4CAF50),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GratitudeSpinScreen()),
              ),
            ),
            const SizedBox(height: 14),
            _buildActivityCard(
              context,
              title: 'Breathing Challenge',
              subtitle: 'Quick 1-minute breathing game',
              icon: Icons.air_rounded,
              color: const Color(0xFF00D9FF),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BreathingChallengeScreen()),
              ),
            ),
            const SizedBox(height: 14),
            _buildActivityCard(
              context,
              title: 'Funny Jokes 😂',
              subtitle: 'Laugh your stress away',
              icon: Icons.emoji_emotions_rounded,
              color: const Color(0xFFFFB74D),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const JokesScreen()),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              color.withValues(alpha: 0.15),
              color.withValues(alpha: 0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: color, size: 24),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// 1) EMOJI MEMORY MATCH GAME
// ─────────────────────────────────────────────────────────────────
class MemoryMatchGame extends StatefulWidget {
  const MemoryMatchGame({super.key});

  @override
  State<MemoryMatchGame> createState() => _MemoryMatchGameState();
}

class _MemoryMatchGameState extends State<MemoryMatchGame> {
  final List<String> _emojis = ['😊', '😢', '😡', '😮', '😨', '🤗', '🥳', '😴'];
  late List<String> _cards;
  late List<bool> _revealed;
  late List<bool> _matched;
  int? _firstChoice;
  int _moves = 0;
  int _matchesFound = 0;
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _startGame() {
    _cards = [..._emojis, ..._emojis]..shuffle(Random());
    _revealed = List.filled(_cards.length, false);
    _matched = List.filled(_cards.length, false);
    _firstChoice = null;
    _moves = 0;
    _matchesFound = 0;
    _locked = false;
  }

  void _onCardTap(int index) {
    if (_locked || _revealed[index] || _matched[index]) return;

    setState(() {
      _revealed[index] = true;
    });

    if (_firstChoice == null) {
      _firstChoice = index;
    } else {
      _moves++;
      _locked = true;
      if (_cards[_firstChoice!] == _cards[index]) {
        // Match!
        setState(() {
          _matched[_firstChoice!] = true;
          _matched[index] = true;
          _matchesFound++;
          _locked = false;
          _firstChoice = null;
        });
        if (_matchesFound == _emojis.length) {
          Future.delayed(const Duration(milliseconds: 500), () {
            _showVictory();
          });
        }
      } else {
        // No match
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) {
            setState(() {
              _revealed[_firstChoice!] = false;
              _revealed[index] = false;
              _locked = false;
              _firstChoice = null;
            });
          }
        });
      }
    }
  }

  void _showVictory() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('🎉 You Won!', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textPrimary)),
        content: Text(
          'Completed in $_moves moves!\nGreat focus exercise.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _startGame());
            },
            child: const Text('Play Again', style: TextStyle(color: AppTheme.primary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Done', style: TextStyle(color: AppTheme.textSecondary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Emoji Memory Match'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                'Moves: $_moves',
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Progress
            LinearProgressIndicator(
              value: _matchesFound / _emojis.length,
              backgroundColor: AppTheme.surfaceLight,
              valueColor: const AlwaysStoppedAnimation(AppTheme.primary),
              borderRadius: BorderRadius.circular(10),
              minHeight: 8,
            ),
            const SizedBox(height: 8),
            Text(
              '$_matchesFound / ${_emojis.length} matches',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 13),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                ),
                itemCount: _cards.length,
                itemBuilder: (context, index) {
                  final isShowable = _revealed[index] || _matched[index];
                  return GestureDetector(
                    onTap: () => _onCardTap(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: _matched[index]
                            ? AppTheme.success.withValues(alpha: 0.2)
                            : isShowable
                                ? AppTheme.primary.withValues(alpha: 0.15)
                                : AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _matched[index]
                              ? AppTheme.success.withValues(alpha: 0.4)
                              : isShowable
                                  ? AppTheme.primary.withValues(alpha: 0.3)
                                  : AppTheme.primary.withValues(alpha: 0.1),
                          width: 1.5,
                        ),
                        boxShadow: isShowable
                            ? [
                                BoxShadow(
                                  color: AppTheme.primary.withValues(alpha: 0.15),
                                  blurRadius: 8,
                                ),
                              ]
                            : [],
                      ),
                      child: Center(
                        child: Text(
                          isShowable ? _cards[index] : '?',
                          style: TextStyle(
                            fontSize: isShowable ? 30 : 24,
                            color: isShowable ? null : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () => setState(() => _startGame()),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Restart'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// 2) POSITIVE AFFIRMATION SCREEN
// ─────────────────────────────────────────────────────────────────
class AffirmationScreen extends StatefulWidget {
  const AffirmationScreen({super.key});

  @override
  State<AffirmationScreen> createState() => _AffirmationScreenState();
}

class _AffirmationScreenState extends State<AffirmationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late MotivationalQuote _current;

  @override
  void initState() {
    super.initState();
    _current = getRandomQuote();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _nextQuote() {
    _controller.reset();
    setState(() {
      _current = getRandomQuote();
    });
    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Positive Affirmations')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  size: 48,
                  color: AppTheme.error,
                ),
              ),
              const SizedBox(height: 40),
              ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primary.withValues(alpha: 0.1),
                        AppTheme.accent.withValues(alpha: 0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppTheme.primary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '"${_current.text}"',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                          height: 1.6,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '— ${_current.author}',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.primary.withValues(alpha: 0.8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: _nextQuote,
                icon: const Icon(Icons.shuffle_rounded),
                label: const Text('Another One'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// 3) GRATITUDE SPIN WHEEL
// ─────────────────────────────────────────────────────────────────
class GratitudeSpinScreen extends StatefulWidget {
  const GratitudeSpinScreen({super.key});

  @override
  State<GratitudeSpinScreen> createState() => _GratitudeSpinScreenState();
}

class _GratitudeSpinScreenState extends State<GratitudeSpinScreen>
    with SingleTickerProviderStateMixin {
  final List<Map<String, dynamic>> _prompts = [
    {'emoji': '🌟', 'text': 'Name 3 things that made you smile today'},
    {'emoji': '💙', 'text': 'Who is someone you\'re grateful for and why?'},
    {'emoji': '🌻', 'text': 'What\'s one thing you love about yourself?'},
    {'emoji': '🎵', 'text': 'What\'s a song that always lifts your mood?'},
    {'emoji': '🌅', 'text': 'Describe your happiest memory this week'},
    {'emoji': '🍕', 'text': 'What\'s a simple pleasure you enjoyed recently?'},
    {'emoji': '📚', 'text': 'What\'s something new you learned today?'},
    {'emoji': '🤗', 'text': 'Who made you feel loved recently?'},
    {'emoji': '🏠', 'text': 'What do you love about the place you live?'},
    {'emoji': '🌈', 'text': 'What challenge made you stronger?'},
    {'emoji': '☀️', 'text': 'What\'s the best part of your morning routine?'},
    {'emoji': '🎉', 'text': 'What\'s an accomplishment you\'re proud of?'},
  ];

  int _currentIndex = 0;
  bool _isSpinning = false;
  late AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  void _spin() {
    if (_isSpinning) return;
    setState(() => _isSpinning = true);
    _spinController.reset();
    _spinController.forward();

    // Simulate spin with rapid index changes
    int count = 0;
    final totalSpins = 15 + Random().nextInt(10);
    Timer.periodic(Duration(milliseconds: 80 + count * 8), (timer) {
      count++;
      if (mounted) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % _prompts.length;
        });
      }
      if (count >= totalSpins) {
        timer.cancel();
        if (mounted) {
          setState(() => _isSpinning = false);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final prompt = _prompts[_currentIndex];
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Gratitude Spin')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  prompt['emoji'],
                  key: ValueKey<int>(_currentIndex),
                  style: const TextStyle(fontSize: 72),
                ),
              ),
              const SizedBox(height: 32),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Container(
                  key: ValueKey<int>(_currentIndex),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _isSpinning
                          ? AppTheme.warning.withValues(alpha: 0.4)
                          : AppTheme.success.withValues(alpha: 0.3),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (_isSpinning ? AppTheme.warning : AppTheme.success)
                            .withValues(alpha: 0.1),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Text(
                    prompt['text'],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: 200,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _isSpinning ? null : _spin,
                  icon: AnimatedRotation(
                    turns: _isSpinning ? 3 : 0,
                    duration: const Duration(seconds: 2),
                    child: const Icon(Icons.casino_rounded, size: 24),
                  ),
                  label: Text(_isSpinning ? 'Spinning...' : 'Spin! 🎰'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.success,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// 4) BREATHING CHALLENGE GAME
// ─────────────────────────────────────────────────────────────────
class BreathingChallengeScreen extends StatefulWidget {
  const BreathingChallengeScreen({super.key});

  @override
  State<BreathingChallengeScreen> createState() =>
      _BreathingChallengeScreenState();
}

class _BreathingChallengeScreenState extends State<BreathingChallengeScreen>
    with TickerProviderStateMixin {
  int _score = 0;
  int _round = 0;
  final int _totalRounds = 5;
  String _phase = 'ready'; // ready, inhale, hold, exhale, done
  double _progress = 0;
  Timer? _timer;
  late AnimationController _circleController;

  @override
  void initState() {
    super.initState();
    _circleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _circleController.dispose();
    super.dispose();
  }

  void _startRound() {
    setState(() {
      _round++;
      _phase = 'inhale';
      _progress = 0;
    });
    _circleController.reset();
    _circleController.forward();
    _runPhase('inhale', 4, () {
      _runPhase('hold', 4, () {
        _runPhase('exhale', 4, () {
          setState(() => _score += 10);
          if (_round < _totalRounds) {
            setState(() => _phase = 'ready');
          } else {
            setState(() => _phase = 'done');
          }
        });
      });
    });
  }

  void _runPhase(String name, int durationSec, VoidCallback onComplete) {
    setState(() {
      _phase = name;
      _progress = 0;
    });
    _circleController.reset();
    _circleController.duration = Duration(seconds: durationSec);
    _circleController.forward();

    int elapsed = 0;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      elapsed += 100;
      if (mounted) {
        setState(() {
          _progress = elapsed / (durationSec * 1000);
        });
      }
      if (elapsed >= durationSec * 1000) {
        timer.cancel();
        onComplete();
      }
    });
  }

  Color get _phaseColor {
    switch (_phase) {
      case 'inhale':
        return AppTheme.primary;
      case 'hold':
        return AppTheme.warning;
      case 'exhale':
        return AppTheme.accent;
      default:
        return AppTheme.success;
    }
  }

  String get _phaseLabel {
    switch (_phase) {
      case 'ready':
        return 'Tap to begin Round ${_round + 1}';
      case 'inhale':
        return 'Breathe In...';
      case 'hold':
        return 'Hold...';
      case 'exhale':
        return 'Breathe Out...';
      case 'done':
        return 'Challenge Complete!';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Breathing Challenge'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                'Score: $_score',
                style: const TextStyle(
                  color: AppTheme.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: SizedBox(
            height: MediaQuery.of(context).size.height -
                MediaQuery.of(context).padding.top -
                kToolbarHeight - 40,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Round info
                Text(
                  _phase == 'done'
                      ? '🎉 All Done!'
                      : 'Round $_round / $_totalRounds',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(height: 24),
                // Breathing circle — extra padding to prevent clipping on scale
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: GestureDetector(
                    onTap: _phase == 'ready' ? _startRound : null,
                    child: AnimatedBuilder(
                      animation: _circleController,
                      builder: (context, child) {
                        double scale = 1.0;
                        if (_phase == 'inhale') {
                          scale = 1.0 + _circleController.value * 0.35;
                        } else if (_phase == 'exhale') {
                          scale = 1.35 - _circleController.value * 0.35;
                        } else if (_phase == 'hold') {
                          scale = 1.35;
                        }
                        return Transform.scale(
                          scale: scale,
                          child: Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  _phaseColor.withValues(alpha: 0.3),
                                  _phaseColor.withValues(alpha: 0.05),
                                ],
                              ),
                              border: Border.all(
                                color: _phaseColor.withValues(alpha: 0.5),
                                width: 3,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: _phaseColor.withValues(alpha: 0.2),
                                  blurRadius: 30,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                _phase == 'ready'
                                    ? '▶'
                                    : _phase == 'done'
                                        ? '✓'
                                        : _phase == 'inhale'
                                            ? '🌬️'
                                            : _phase == 'hold'
                                                ? '⏸️'
                                                : '💨',
                                style: const TextStyle(fontSize: 36),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Phase label
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    _phaseLabel,
                    key: ValueKey<String>(_phase + _round.toString()),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: _phaseColor,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Progress bar
                if (_phase != 'ready' && _phase != 'done')
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 60),
                    child: LinearProgressIndicator(
                      value: _progress,
                      backgroundColor: AppTheme.surfaceLight,
                      valueColor: AlwaysStoppedAnimation(_phaseColor),
                      borderRadius: BorderRadius.circular(10),
                      minHeight: 6,
                    ),
                  ),
                if (_phase == 'done') ...[
                  const SizedBox(height: 30),
                  Text(
                    'Final Score: $_score',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.success,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Great exercise for your mind! 🧘',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Done'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// 5) FUNNY JOKES SCREEN
// ─────────────────────────────────────────────────────────────────
class JokesScreen extends StatefulWidget {
  const JokesScreen({super.key});

  @override
  State<JokesScreen> createState() => _JokesScreenState();
}

class _JokesScreenState extends State<JokesScreen>
    with SingleTickerProviderStateMixin {
  final List<Map<String, String>> _jokes = [
    {'setup': 'Why don\'t scientists trust atoms?', 'punchline': 'Because they make up everything! 😂'},
    {'setup': 'What do you call a fake noodle?', 'punchline': 'An impasta! 🍝'},
    {'setup': 'Why did the scarecrow win an award?', 'punchline': 'Because he was outstanding in his field! 🌾'},
    {'setup': 'What do you call a bear with no teeth?', 'punchline': 'A gummy bear! 🐻'},
    {'setup': 'Why don\'t eggs tell jokes?', 'punchline': 'They\'d crack each other up! 🥚'},
    {'setup': 'What do you call a sleeping dinosaur?', 'punchline': 'A dino-snore! 🦕'},
    {'setup': 'Why did the bicycle fall over?', 'punchline': 'Because it was two-tired! 🚲'},
    {'setup': 'What did the ocean say to the beach?', 'punchline': 'Nothing, it just waved! 🌊'},
    {'setup': 'Why can\'t you give Elsa a balloon?', 'punchline': 'Because she will let it go! 🎈'},
    {'setup': 'What do you call cheese that isn\'t yours?', 'punchline': 'Nacho cheese! 🧀'},
    {'setup': 'Why did the math book look so sad?', 'punchline': 'Because it had too many problems! 📚'},
    {'setup': 'What did the left eye say to the right eye?', 'punchline': 'Between us, something smells! 👃'},
    {'setup': 'Why don\'t skeletons fight each other?', 'punchline': 'They don\'t have the guts! 💀'},
    {'setup': 'What did one wall say to the other?', 'punchline': 'I\'ll meet you at the corner! 🏠'},
    {'setup': 'Why did the student eat his homework?', 'punchline': 'Because the teacher said it was a piece of cake! 🎂'},
    {'setup': 'What do you call a dog that does magic?', 'punchline': 'A Labracadabrador! 🐕'},
    {'setup': 'Why are ghosts bad liars?', 'punchline': 'Because you can see right through them! 👻'},
    {'setup': 'What did the grape do when it got stepped on?', 'punchline': 'Nothing, it just let out a little wine! 🍇'},
    {'setup': 'Why don\'t oysters share?', 'punchline': 'Because they\'re shellfish! 🦪'},
    {'setup': 'How do trees access the internet?', 'punchline': 'They log in! 🌳'},
    {'setup': 'What did the coffee say to its date?', 'punchline': 'Hey there, hot stuff! ☕'},
    {'setup': 'Why was the broom late?', 'punchline': 'It over-swept! 🧹'},
    {'setup': 'What do you call a lazy kangaroo?', 'punchline': 'A pouch potato! 🦘'},
    {'setup': 'Why did the golfer bring two pairs of pants?', 'punchline': 'In case he got a hole in one! ⛳'},
    {'setup': 'What do you call a fish without eyes?', 'punchline': 'A fsh! 🐟'},
  ];

  int _currentIndex = 0;
  bool _showPunchline = false;
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _jokes.shuffle(Random());
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _bounceAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  void _revealPunchline() {
    setState(() => _showPunchline = true);
    _bounceController.reset();
    _bounceController.forward();
  }

  void _nextJoke() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % _jokes.length;
      _showPunchline = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final joke = _jokes[_currentIndex];
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Funny Jokes 😂')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🤣', style: TextStyle(fontSize: 56)),
              const SizedBox(height: 30),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFFFB74D).withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  joke['setup']!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (_showPunchline)
                ScaleTransition(
                  scale: _bounceAnimation,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFFFB74D).withValues(alpha: 0.15),
                          const Color(0xFFFF8A65).withValues(alpha: 0.08),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFFFB74D).withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      joke['punchline']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFFB74D),
                        height: 1.5,
                      ),
                    ),
                  ),
                )
              else
                SizedBox(
                  width: 200,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _revealPunchline,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFB74D),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Reveal Punchline 👀',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 30),
              if (_showPunchline)
                TextButton.icon(
                  onPressed: _nextJoke,
                  icon: const Icon(Icons.skip_next_rounded),
                  label: const Text('Next Joke'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFFFB74D),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
