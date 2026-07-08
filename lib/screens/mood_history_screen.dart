import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/mood_model.dart';
import '../utils/constants.dart';
import '../widgets/mood_chart.dart';
import '../services/firebase_service.dart';

class MoodHistoryScreen extends StatefulWidget {
  const MoodHistoryScreen({super.key});

  @override
  State<MoodHistoryScreen> createState() => _MoodHistoryScreenState();
}

class _MoodHistoryScreenState extends State<MoodHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirebaseService _firebaseService = FirebaseService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Mood History'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primary,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textSecondary,
          tabs: const [
            Tab(text: 'Weekly'),
            Tab(text: 'Trend'),
          ],
        ),
      ),
      body: StreamBuilder<List<MoodEntry>>(
        stream: _firebaseService.getMoodHistory(limit: 50),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final entries = snapshot.data ?? [];
          
          if (entries.isEmpty) {
            return _buildEmptyState();
          }

          return Column(
            children: [
              // Charts
              SizedBox(
                height: 300,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: _buildWeeklyChart(entries),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: MoodLineChart(entries: entries.reversed.toList()),
                    ),
                  ],
                ),
              ),
              // Depression risk indicator
              _buildRiskIndicator(entries),
              const SizedBox(height: 8),
              // Mood list header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Entries',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      '${entries.length} entries',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Mood list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return _buildMoodListItem(entry);
                  },
                ),
              ),
            ],
          );
        }
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_rounded, size: 64, color: Colors.white.withValues(alpha: 0.1)),
          const SizedBox(height: 16),
          Text(
            'No mood entries yet.\nStart by scanning your mood!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pushReplacementNamed(context, '/camera'),
            child: const Text('Scan Now'),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart(List<MoodEntry> entries) {
    // Build last 7 days from today going back
    final now = DateTime.now();
    final dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    
    // Create a map of date-string → list of entries for that day
    final Map<String, List<MoodEntry>> grouped = {};
    for (final entry in entries) {
      final key = '${entry.timestamp.year}-${entry.timestamp.month}-${entry.timestamp.day}';
      grouped.putIfAbsent(key, () => []);
      grouped[key]!.add(entry);
    }

    // Generate aggregated entries for last 7 days
    final List<MoodEntry> dailyEntries = [];
    final List<String> labels = [];

    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final key = '${day.year}-${day.month}-${day.day}';
      labels.add(dayNames[day.weekday % 7]);

      if (grouped.containsKey(key)) {
        final dayEntries = grouped[key]!;
        // Use latest entry for that day
        dayEntries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        // Average the mood scores
        final avgScore = dayEntries.map((e) => e.mood.score).reduce((a, b) => a + b) / dayEntries.length;
        // Find the mood type closest to the average
        MoodType bestMood = dayEntries.first.mood;
        double bestDiff = 999;
        for (final m in MoodType.values) {
          final diff = (m.score - avgScore).abs();
          if (diff < bestDiff) {
            bestDiff = diff;
            bestMood = m;
          }
        }
        dailyEntries.add(MoodEntry(
          userId: dayEntries.first.userId,
          mood: bestMood,
          confidence: dayEntries.first.confidence,
          timestamp: day,
        ));
      } else {
        // No entry for this day — use neutral with score 0
        dailyEntries.add(MoodEntry(
          userId: '',
          mood: MoodType.neutral,
          confidence: 0,
          timestamp: day,
        ));
      }
    }

    return MoodBarChart(
      entries: dailyEntries,
      dayLabels: labels,
    );
  }

  Widget _buildRiskIndicator(List<MoodEntry> entries) {
    // Calculate average mood score
    double avgScore = 0;
    if (entries.isNotEmpty) {
      avgScore = entries
              .map((e) => e.mood.score)
              .reduce((a, b) => a + b) /
          entries.length;
    }

    String riskLevel;
    Color riskColor;
    IconData riskIcon;

    if (avgScore >= 4) {
      riskLevel = 'Low Risk — You\'re doing great! 🌟';
      riskColor = AppTheme.success;
      riskIcon = Icons.shield_rounded;
    } else if (avgScore >= 2.5) {
      riskLevel = 'Moderate — Keep monitoring your mood';
      riskColor = AppTheme.warning;
      riskIcon = Icons.warning_amber_rounded;
    } else {
      riskLevel = 'High Risk — Consider seeking support';
      riskColor = AppTheme.error;
      riskIcon = Icons.error_rounded;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: riskColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: riskColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(riskIcon, color: riskColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Depression Risk Assessment',
                  style: TextStyle(
                    fontSize: 12,
                    color: riskColor.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  riskLevel,
                  style: TextStyle(
                    fontSize: 14,
                    color: riskColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodListItem(MoodEntry entry) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: entry.mood.color.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: entry.mood.color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(entry.mood.emoji, style: const TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.mood.label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: entry.mood.color,
                  ),
                ),
                Text(
                  DateFormat('MMM d, yyyy — h:mm a').format(entry.timestamp),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: entry.mood.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${(entry.confidence * 100).toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: entry.mood.color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
