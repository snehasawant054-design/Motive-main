import 'dart:async';
import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../utils/constants.dart';
import '../widgets/breathing_animation.dart';

class MeditationScreen extends StatefulWidget {
  const MeditationScreen({super.key});

  @override
  State<MeditationScreen> createState() => _MeditationScreenState();
}

class _MeditationScreenState extends State<MeditationScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  bool _isActive = false;
  int _selectedDuration = 60; // seconds
  int _timeRemaining = 60;
  Timer? _timer;
  bool _sessionComplete = false;

  final List<Map<String, dynamic>> _durations = [
    {'label': '1 min', 'seconds': 60},
    {'label': '3 min', 'seconds': 180},
    {'label': '5 min', 'seconds': 300},
    {'label': '10 min', 'seconds': 600},
  ];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startSession() {
    setState(() {
      _isActive = true;
      _timeRemaining = _selectedDuration;
      _sessionComplete = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeRemaining > 0) {
        setState(() => _timeRemaining--);
      } else {
        timer.cancel();
        _firebaseService.saveMeditationLog(
          durationSeconds: _selectedDuration,
        );
        setState(() {
          _isActive = false;
          _sessionComplete = true;
        });
      }
    });
  }

  void _stopSession() {
    _timer?.cancel();
    setState(() {
      _isActive = false;
    });
  }

  String _formatTime(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Meditation'),
        actions: [
          if (_isActive)
            IconButton(
              onPressed: _stopSession,
              icon: const Icon(Icons.stop_rounded, color: AppTheme.error),
            ),
        ],
      ),
      body: _sessionComplete ? _buildCompletionView() : _buildMainView(),
    );
  }

  Widget _buildMainView() {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.2,
          colors: [
            _isActive
                ? AppTheme.primary.withValues(alpha: 0.08)
                : Colors.transparent,
            AppTheme.background,
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            // Breathing animation
            BreathingAnimation(isActive: _isActive),
            const SizedBox(height: 30),
            // Timer
            Text(
              _formatTime(_timeRemaining),
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w300,
                color: _isActive ? AppTheme.primary : AppTheme.textSecondary,
                letterSpacing: 4,
              ),
            ),
            const Spacer(),
            // Duration selector (if not active)
            if (!_isActive) ...[
              const Text(
                'Select Duration',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _durations.map((d) {
                  final isSelected = d['seconds'] == _selectedDuration;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedDuration = d['seconds'];
                        _timeRemaining = d['seconds'];
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primary
                            : AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.primary.withValues(alpha: 0.15),
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color:
                                      AppTheme.primary.withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : [],
                      ),
                      child: Text(
                        d['label'],
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 30),
              // Start button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton(
                    onPressed: _startSession,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 8,
                      shadowColor: AppTheme.primary.withValues(alpha: 0.4),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.play_arrow_rounded, size: 28),
                        SizedBox(width: 8),
                        Text(
                          'Start Session',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletionView() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppTheme.success, Color(0xFF81C784)],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.success.withValues(alpha: 0.4),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 50,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Session Complete! 🎉',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'You meditated for ${_selectedDuration ~/ 60} ${_selectedDuration >= 120 ? "minutes" : "minute"}.\nGreat job taking care of your mental health!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withValues(alpha: 0.6),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  _sessionComplete = false;
                  _timeRemaining = _selectedDuration;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text('Meditate Again'),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Back to Home',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
