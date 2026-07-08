import 'package:flutter/material.dart';

class BreathingAnimation extends StatefulWidget {
  final Duration breatheInDuration;
  final Duration holdDuration;
  final Duration breatheOutDuration;
  final bool isActive;

  const BreathingAnimation({
    super.key,
    this.breatheInDuration = const Duration(seconds: 4),
    this.holdDuration = const Duration(seconds: 4),
    this.breatheOutDuration = const Duration(seconds: 4),
    this.isActive = true,
  });

  @override
  State<BreathingAnimation> createState() => _BreathingAnimationState();
}

class _BreathingAnimationState extends State<BreathingAnimation>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  String _instruction = 'Breathe In';
  Color _glowColor = const Color(0xFF6C63FF);

  @override
  void initState() {
    super.initState();
    final totalDuration = widget.breatheInDuration +
        widget.holdDuration +
        widget.breatheOutDuration;

    _controller = AnimationController(
      vsync: this,
      duration: totalDuration,
    );

    final breatheInEnd =
        widget.breatheInDuration.inMilliseconds / totalDuration.inMilliseconds;
    final holdEnd = (widget.breatheInDuration.inMilliseconds +
            widget.holdDuration.inMilliseconds) /
        totalDuration.inMilliseconds;

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.5, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: breatheInEnd * 100,
      ),
      TweenSequenceItem(
        tween: ConstantTween(1.0),
        weight: (holdEnd - breatheInEnd) * 100,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.5)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: (1.0 - holdEnd) * 100,
      ),
    ]).animate(_controller);

    _controller.addListener(() {
      final progress = _controller.value;
      setState(() {
        if (progress < breatheInEnd) {
          _instruction = 'Breathe In';
          _glowColor = const Color(0xFF6C63FF);
        } else if (progress < holdEnd) {
          _instruction = 'Hold';
          _glowColor = const Color(0xFF00D9FF);
        } else {
          _instruction = 'Breathe Out';
          _glowColor = const Color(0xFF7E57C2);
        }
      });
    });

    if (widget.isActive) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(BreathingAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isActive && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        final scale = _scaleAnimation.value;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 250,
              height: 250,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Outer glow
                  Container(
                    width: 200 * scale + 30,
                    height: 200 * scale + 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _glowColor.withValues(alpha: 0.3 * scale),
                          blurRadius: 40 * scale,
                          spreadRadius: 10 * scale,
                        ),
                      ],
                    ),
                  ),
                  // Middle ring
                  Container(
                    width: 200 * scale + 10,
                    height: 200 * scale + 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _glowColor.withValues(alpha: 0.2),
                        width: 2,
                      ),
                    ),
                  ),
                  // Main circle
                  Container(
                    width: 200 * scale,
                    height: 200 * scale,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          _glowColor.withValues(alpha: 0.4),
                          _glowColor.withValues(alpha: 0.1),
                        ],
                      ),
                      border: Border.all(
                        color: _glowColor.withValues(alpha: 0.5),
                        width: 2,
                      ),
                    ),
                  ),
                  // Inner circle
                  Container(
                    width: 100 * scale,
                    height: 100 * scale,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _glowColor.withValues(alpha: 0.15),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: _glowColor,
                letterSpacing: 2,
              ),
              child: Text(_instruction),
            ),
          ],
        );
      },
    );
  }
}
