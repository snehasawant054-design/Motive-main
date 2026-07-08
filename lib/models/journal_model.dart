import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/constants.dart';

class JournalEntry {
  final String id;
  final String userId;
  final String content;
  final MoodType mood;
  final DateTime createdAt;

  JournalEntry({
    required this.id,
    required this.userId,
    required this.content,
    required this.mood,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'content': content,
      'mood': mood.name,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory JournalEntry.fromMap(String id, Map<String, dynamic> map) {
    return JournalEntry(
      id: id,
      userId: map['userId'] ?? '',
      content: map['content'] ?? (map['text'] ?? ''), // Handle legacy 'text' field if exists
      mood: MoodType.values.firstWhere(
        (e) => e.name == map['mood'],
        orElse: () => MoodType.neutral,
      ),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }
}
