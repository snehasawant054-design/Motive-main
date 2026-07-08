import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../utils/quotes_data.dart';
import '../widgets/mood_card.dart';
import '../services/firebase_service.dart';
import '../models/mood_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final FirebaseService _firebaseService = FirebaseService();
  int _selectedIndex = 0;
  MoodType? _lastMood;
  double _lastConfidence = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/emergency'),
        backgroundColor: AppTheme.error,
        child: const Icon(Icons.emergency_rounded, color: Colors.white),
        tooltip: 'Emergency Help',
      ),
    );
  }

  Widget _buildBody() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A1A3E), AppTheme.background],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              if (_lastMood != null) ...[
                _buildCurrentMood(),
                const SizedBox(height: 24),
              ],
              _buildQuickActions(),
              const SizedBox(height: 24),
              _buildMotivationalQuote(),
              const SizedBox(height: 24),
              _buildFunActivities(),
              const SizedBox(height: 24),
              _buildWeeklyOverview(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final hour = DateTime.now().hour;
    String greeting;
    IconData icon;
    if (hour < 12) {
      greeting = 'Good Morning';
      icon = Icons.wb_sunny_rounded;
    } else if (hour < 17) {
      greeting = 'Good Afternoon';
      icon = Icons.wb_cloudy_rounded;
    } else {
      greeting = 'Good Evening';
      icon = Icons.nights_stay_rounded;
    }

    final user = _firebaseService.currentUser;
    final name = user?.displayName ?? user?.email?.split('@').first ?? 'User';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppTheme.warning, size: 22),
                const SizedBox(width: 8),
                Text(
                  greeting,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Hi, $name',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
        PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == 'logout') {
              await _firebaseService.signOut();
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout_rounded, color: AppTheme.error, size: 20),
                  SizedBox(width: 10),
                  Text('Logout', style: TextStyle(color: AppTheme.error)),
                ],
              ),
            ),
          ],
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppTheme.primary.withValues(alpha: 0.2),
              ),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: AppTheme.primary,
              size: 22,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentMood() {
    return MoodCard(
      mood: _lastMood!,
      confidence: _lastConfidence,
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildActionCard(
              'Scan Mood',
              Icons.camera_alt_rounded,
              const Color(0xFF6C63FF),
              () async {
                final result =
                    await Navigator.pushNamed(context, '/camera');
                if (result != null && result is Map) {
                  setState(() {
                    _lastMood = result['mood'] as MoodType;
                    _lastConfidence = result['confidence'] as double;
                  });
                }
              },
            ),
            _buildActionCard(
              'Gratitude Journal',
              Icons.edit_note_rounded,
              const Color(0xFF4CAF50),
              () => Navigator.pushNamed(context, '/journal'),
            ),
            _buildActionCard(
              'Meditate',
              Icons.self_improvement_rounded,
              const Color(0xFF00D9FF),
              () => Navigator.pushNamed(context, '/meditation'),
            ),
            _buildActionCard(
              'AI Chat',
              Icons.chat_bubble_rounded,
              const Color(0xFFFFB74D),
              () => Navigator.pushNamed(context, '/chat'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(
      String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
          border: Border.all(
            color: color.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMotivationalQuote() {
    final quote = getDailyQuote();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primary.withValues(alpha: 0.12),
            AppTheme.accent.withValues(alpha: 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.warning.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.format_quote_rounded, color: AppTheme.warning, size: 20),
              ),
              const SizedBox(width: 10),
              const Text(
                'Daily Motivation',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '"${quote.text}"',
            style: TextStyle(
              fontSize: 14,
              fontStyle: FontStyle.italic,
              color: Colors.white.withValues(alpha: 0.75),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '— ${quote.author}',
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.primary.withValues(alpha: 0.8),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFunActivities() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Fun Activities 🎮',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/activities'),
              child: const Text(
                'See All →',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 110,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildMiniActivityCard(
                '🧠',
                'Memory Match',
                const Color(0xFF6C63FF),
                () => Navigator.pushNamed(context, '/activities'),
              ),
              _buildMiniActivityCard(
                '💖',
                'Affirmations',
                const Color(0xFFEF5350),
                () => Navigator.pushNamed(context, '/activities'),
              ),
              _buildMiniActivityCard(
                '🎰',
                'Gratitude Spin',
                const Color(0xFF4CAF50),
                () => Navigator.pushNamed(context, '/activities'),
              ),
              _buildMiniActivityCard(
                '🌬️',
                'Breathing',
                const Color(0xFF00D9FF),
                () => Navigator.pushNamed(context, '/activities'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMiniActivityCard(
      String emoji, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              color.withValues(alpha: 0.15),
              color.withValues(alpha: 0.05),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyOverview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'This Week',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/mood_history'),
              child: const Text(
                'See All →',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        StreamBuilder<List<MoodEntry>>(
          stream: _firebaseService.getMoodHistory(limit: 50),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            
            final entries = snapshot.data ?? [];
            final now = DateTime.now();
            final dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
            
            // Group entries by calendar day
            final Map<String, List<MoodEntry>> grouped = {};
            for (final entry in entries) {
              final key = '${entry.timestamp.year}-${entry.timestamp.month}-${entry.timestamp.day}';
              grouped.putIfAbsent(key, () => []);
              grouped[key]!.add(entry);
            }
            
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              decoration: BoxDecoration(
                color: AppTheme.surfaceLight.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(7, (i) {
                  final day = now.subtract(Duration(days: 6 - i));
                  final key = '${day.year}-${day.month}-${day.day}';
                  
                  MoodType mood = MoodType.neutral;
                  if (grouped.containsKey(key) && grouped[key]!.isNotEmpty) {
                    // Use the latest mood for that day
                    final dayEntries = grouped[key]!;
                    dayEntries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
                    mood = dayEntries.first.mood;
                  }
                  
                  return MiniMoodCard(
                    mood: mood, 
                    dayLabel: dayNames[day.weekday % 7],
                  );
                }),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border(
          top: BorderSide(
            color: AppTheme.primary.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          switch (index) {
            case 0:
              break; // Home
            case 1:
              Navigator.pushNamed(context, '/camera');
              break;
            case 2:
              Navigator.pushNamed(context, '/mood_history');
              break;
            case 3:
              Navigator.pushNamed(context, '/chat');
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt_rounded),
            label: 'Scan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_rounded),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_rounded),
            label: 'Chat',
          ),
        ],
      ),
    );
  }
}
