import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/mood_model.dart';
import '../models/journal_model.dart';
import '../utils/constants.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ─── Auth ───
  User? get currentUser => _auth.currentUser;
  String? get userId => _auth.currentUser?.uid;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<User?> signInAnonymously() async {
    try {
      final result = await _auth.signInAnonymously();
      return result.user;
    } catch (e) {
      print('Sign in anonymously error: $e');
      return null;
    }
  }

  Future<User?> registerWithEmail(String email, String password) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return result.user;
    } catch (e) {
      print('Register error: $e');
      rethrow;
    }
  }

  Future<User?> signInWithEmail(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return result.user;
    } catch (e) {
      print('Sign in email error: $e');
      rethrow;
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (e) {
      print('Password reset error: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ─── Mood Entries ───
  Future<void> saveMoodEntry({
    required MoodType mood,
    required double confidence,
  }) async {
    final uid = userId;
    if (uid == null) return;

    try {
      final entry = MoodEntry(
        id: '',
        userId: uid,
        mood: mood,
        confidence: confidence,
        timestamp: DateTime.now(),
      );
      await _firestore.collection('moods').add(entry.toMap());
    } catch (e) {
      print('Save mood error: $e');
      rethrow;
    }
  }

  Stream<List<MoodEntry>> getMoodHistory({int limit = 100}) {
    final uid = userId;
    if (uid == null) return Stream.value([]);

    return _firestore
        .collection('moods')
        .where('userId', isEqualTo: uid)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MoodEntry.fromMap(doc.id, doc.data()))
            .toList());
  }

  // ─── Journal ───
  Future<void> saveJournalEntry({
    required String content,
    MoodType mood = MoodType.neutral,
  }) async {
    final uid = userId;
    if (uid == null) return;

    try {
      await _firestore.collection('journals').add({
        'userId': uid,
        'content': content,
        'mood': mood.name,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Save journal error: $e');
      rethrow;
    }
  }

  Stream<List<JournalEntry>> getJournalEntries() {
    final uid = userId;
    if (uid == null) return Stream.value([]);

    return _firestore
        .collection('journals')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => JournalEntry.fromMap(doc.id, doc.data()))
            .toList());
  }

  // ─── AI Chat ───
  Future<void> saveChatMessage({
    required String content,
    required String role, // 'user' or 'ai'
  }) async {
    final uid = userId;
    if (uid == null) return;

    try {
      await _firestore.collection('chats').add({
        'userId': uid,
        'content': content,
        'role': role,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Save chat error: $e');
      rethrow;
    }
  }

  Stream<List<Map<String, String>>> getChatMessages() {
    final uid = userId;
    if (uid == null) return Stream.value([]);

    return _firestore
        .collection('chats')
        .where('userId', isEqualTo: uid)
        .orderBy('timestamp', descending: true)
        .limit(100)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              return {
                'role': data['role'] as String,
                'content': data['content'] as String,
              };
            }).toList().reversed.toList());
  }

  // ─── Meditation ───
  Future<void> saveMeditationLog({
    required int durationSeconds,
  }) async {
    final uid = userId;
    if (uid == null) return;

    try {
      await _firestore.collection('meditation_logs').add({
        'userId': uid,
        'duration': durationSeconds,
        'date': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Save meditation error: $e');
      rethrow;
    }
  }
}
