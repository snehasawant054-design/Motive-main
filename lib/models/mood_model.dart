import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/constants.dart';

class MoodEntry {
  final String? id;
  final String userId;
  final MoodType mood;
  final double confidence;
  final DateTime timestamp;

  MoodEntry({
    this.id,
    required this.userId,
    required this.mood,
    required this.confidence,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'mood': mood.name,
      'confidence': confidence,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  factory MoodEntry.fromMap(String id, Map<String, dynamic> map) {
    return MoodEntry(
      id: id,
      userId: map['userId'] ?? '',
      mood: moodTypeFromString(map['mood'] ?? 'neutral'),
      confidence: (map['confidence'] ?? 0.0).toDouble(),
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
