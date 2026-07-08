import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart'; // This will be needed if you run flutterfire configure
import 'utils/constants.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/camera_screen.dart';
import 'screens/mood_history_screen.dart';
import 'screens/journal_screen.dart';
import 'screens/meditation_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/emergency_screen.dart';
import 'screens/activities_screen.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'services/firebase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set status bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  // Initialize Firebase
  await Firebase.initializeApp();

  runApp(const MotiveApp());
}

class MotiveApp extends StatelessWidget {
  const MotiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Motive',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: StreamBuilder<User?>(
        stream: FirebaseService().authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData && snapshot.data != null) {
            return const HomeScreen();
          }
          return const LoginScreen();
        },
      ),
      routes: {
        '/home': (context) => const HomeScreen(),
        '/camera': (context) => const CameraScreen(),
        '/mood_history': (context) => const MoodHistoryScreen(),
        '/journal': (context) => const JournalScreen(),
        '/meditation': (context) => const MeditationScreen(),
        '/chat': (context) => const ChatScreen(),
        '/emergency': (context) => const EmergencyScreen(),
        '/activities': (context) => const ActivitiesScreen(),
      },
    );
  }
}
