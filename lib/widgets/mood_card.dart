import 'package:flutter/material.dart';
import '../utils/constants.dart';

class MoodCard extends StatelessWidget {
  final MoodType mood;
  final double confidence;
  final VoidCallback? onTap;

  const MoodCard({
    super.key,
    required this.mood,
    required this.confidence,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              mood.color.withValues(alpha: 0.3),
              mood.gradientEnd.withValues(alpha: 0.15),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: mood.color.withValues(alpha: 0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: mood.color.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              mood.emoji,
              style: const TextStyle(fontSize: 56),
            ),
            const SizedBox(height: 12),
            Text(
              mood.label,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: mood.color,
              ),
            ),
            const SizedBox(height: 8),
            _buildConfidenceBar(),
            const SizedBox(height: 4),
            Text(
              'Confidence: ${(confidence * 100).toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfidenceBar() {
    return Container(
      width: 120,
      height: 6,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(3),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: confidence,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [mood.color, mood.gradientEnd],
            ),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}

class MiniMoodCard extends StatelessWidget {
  final MoodType mood;
  final String dayLabel;

  const MiniMoodCard({
    super.key,
    required this.mood,
    required this.dayLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: mood.color.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: mood.color.withValues(alpha: 0.4),
              width: 1.5,
            ),
          ),
          child: Center(
            child: Text(
              mood.emoji,
              style: const TextStyle(fontSize: 22),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          dayLabel,
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}
