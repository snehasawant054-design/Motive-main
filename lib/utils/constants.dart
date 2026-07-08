import 'package:flutter/material.dart';

// ─── Mood Types ───
enum MoodType {
  happy,
  sad,
  angry,
  neutral,
  surprised,
  fear,
  disgust,
}

extension MoodTypeExtension on MoodType {
  String get emoji {
    switch (this) {
      case MoodType.happy:
        return '😊';
      case MoodType.sad:
        return '😞';
      case MoodType.angry:
        return '😡';
      case MoodType.neutral:
        return '😐';
      case MoodType.surprised:
        return '😮';
      case MoodType.fear:
        return '😨';
      case MoodType.disgust:
        return '🤢';
    }
  }

  String get label {
    switch (this) {
      case MoodType.happy:
        return 'Happy';
      case MoodType.sad:
        return 'Sad';
      case MoodType.angry:
        return 'Angry';
      case MoodType.neutral:
        return 'Neutral';
      case MoodType.surprised:
        return 'Surprised';
      case MoodType.fear:
        return 'Fear';
      case MoodType.disgust:
        return 'Disgust';
    }
  }

  int get score {
    switch (this) {
      case MoodType.happy:
        return 5;
      case MoodType.surprised:
        return 4;
      case MoodType.neutral:
        return 3;
      case MoodType.fear:
        return 2;
      case MoodType.sad:
        return 1;
      case MoodType.angry:
        return 1;
      case MoodType.disgust:
        return 1;
    }
  }

  Color get color {
    switch (this) {
      case MoodType.happy:
        return const Color(0xFF4CAF50);
      case MoodType.sad:
        return const Color(0xFF5C6BC0);
      case MoodType.angry:
        return const Color(0xFFEF5350);
      case MoodType.neutral:
        return const Color(0xFF78909C);
      case MoodType.surprised:
        return const Color(0xFFFFB74D);
      case MoodType.fear:
        return const Color(0xFF7E57C2);
      case MoodType.disgust:
        return const Color(0xFF8D6E63);
    }
  }

  Color get gradientEnd {
    switch (this) {
      case MoodType.happy:
        return const Color(0xFF81C784);
      case MoodType.sad:
        return const Color(0xFF9FA8DA);
      case MoodType.angry:
        return const Color(0xFFE57373);
      case MoodType.neutral:
        return const Color(0xFFB0BEC5);
      case MoodType.surprised:
        return const Color(0xFFFFCC80);
      case MoodType.fear:
        return const Color(0xFFB39DDB);
      case MoodType.disgust:
        return const Color(0xFFBCAAA4);
    }
  }

  List<String> get suggestions {
    switch (this) {
      case MoodType.happy:
        return [
          'Write in your gratitude journal',
          'Share your happiness with a friend',
          'Do something creative',
          'Go for a walk outside',
        ];
      case MoodType.sad:
        return [
          '5-minute breathing exercise',
          'Listen to calming music',
          'Write your thoughts in journal',
          'Talk to someone you trust',
          'Watch something uplifting',
        ];
      case MoodType.angry:
        return [
          'Try a breathing exercise',
          'Count to 10 slowly',
          'Go for a short walk',
          'Write down your feelings',
          'Listen to calming music',
        ];
      case MoodType.neutral:
        return [
          'Try a quick meditation',
          'Read something inspiring',
          'Set a small goal for today',
          'Connect with a friend',
        ];
      case MoodType.surprised:
        return [
          'Take a moment to process',
          'Write about what surprised you',
          'Share your experience',
          'Take a few deep breaths',
        ];
      case MoodType.fear:
        return [
          'Practice grounding exercise',
          'Deep breathing — 4-7-8 technique',
          'Talk to someone you trust',
          'Write about your feelings',
          'Listen to calming sounds',
        ];
      case MoodType.disgust:
        return [
          'Step away from the situation',
          'Practice mindful breathing',
          'Drink some water',
          'Focus on something pleasant',
        ];
    }
  }

  IconData get icon {
    switch (this) {
      case MoodType.happy:
        return Icons.sentiment_very_satisfied;
      case MoodType.sad:
        return Icons.sentiment_very_dissatisfied;
      case MoodType.angry:
        return Icons.mood_bad;
      case MoodType.neutral:
        return Icons.sentiment_neutral;
      case MoodType.surprised:
        return Icons.sentiment_satisfied;
      case MoodType.fear:
        return Icons.psychology;
      case MoodType.disgust:
        return Icons.sick;
    }
  }
}

MoodType moodTypeFromString(String value) {
  return MoodType.values.firstWhere(
    (e) => e.name == value,
    orElse: () => MoodType.neutral,
  );
}

// ─── App Theme ───
class AppTheme {
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFF9D97FF);
  static const Color primaryDark = Color(0xFF4A42E8);
  static const Color accent = Color(0xFF00D9FF);
  static const Color background = Color(0xFF0F0F23);
  static const Color surface = Color(0xFF1A1A2E);
  static const Color surfaceLight = Color(0xFF252542);
  static const Color cardColor = Color(0xFF16213E);
  static const Color textPrimary = Color(0xFFE8E8E8);
  static const Color textSecondary = Color(0xFF9E9EB8);
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFB74D);
  static const Color error = Color(0xFFEF5350);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: primary,
        secondary: accent,
        surface: surface,
        error: error,
      ),
      scaffoldBackgroundColor: background,
      cardColor: cardColor,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: textPrimary,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: TextStyle(
          color: textPrimary,
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          color: textSecondary,
          fontSize: 14,
        ),
        bodySmall: TextStyle(
          color: textSecondary,
          fontSize: 12,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        hintStyle: const TextStyle(color: textSecondary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }
}

// ─── Emergency Helplines ───
class EmergencyHelpline {
  final String name;
  final String number;
  final String description;
  final String country;

  const EmergencyHelpline({
    required this.name,
    required this.number,
    required this.description,
    this.country = 'India',
  });
}

const List<EmergencyHelpline> emergencyHelplines = [
  EmergencyHelpline(
    name: 'Kiran Mental Health Helpline',
    number: '1800-599-0019',
    description: '24/7 toll-free mental health helpline by Govt. of India',
  ),
  EmergencyHelpline(
    name: 'Vandrevala Foundation',
    number: '1860-2662-345',
    description: '24/7 mental health support helpline',
  ),
  EmergencyHelpline(
    name: 'iCall',
    number: '9152987821',
    description: 'Psychosocial helpline by TISS',
  ),
  EmergencyHelpline(
    name: 'AASRA',
    number: '9820466726',
    description: 'Crisis intervention & suicide prevention',
  ),
  EmergencyHelpline(
    name: 'Emergency',
    number: '112',
    description: 'National emergency number',
  ),
];
