# Motive

Motive is a comprehensive mood detection & mental health support application built with Flutter.
It is designed to help users track their mental well-being, log their moods, keep journals, and receive AI-assisted support or suggestions for their daily mental health care.

## Features

- **Mood Detection:** Utilizing Google ML Kit Face Detection, users can get mood assessments right through the camera.
- **Mood History & Journaling:** An integrated journaling system with calendar and mood chart integration (via `fl_chart`) to visualize your emotional state over time.
- **Guided Meditation & Breathing:** Access built-in breathing animations and meditation suggestions to alleviate stress.
- **AI Chat Service:** Specialized AI support chat to help navigate daily struggles and prompt emotional well-being.
- **Emergency Screen:** Quick access to crisis lines and emergency mental health resources.

## Dependencies & Packages

- [Flutter](https://flutter.dev/) - UI Toolkit
- [Firebase Core](https://pub.dev/packages/firebase_core), [Auth](https://pub.dev/packages/firebase_auth), & [Cloud Firestore](https://pub.dev/packages/cloud_firestore) - Backend & Authentication
- [Camera](https://pub.dev/packages/camera) & [Google ML Kit Face Detection](https://pub.dev/packages/google_mlkit_face_detection) - On-device face & emotion analysis
- [fl_chart](https://pub.dev/packages/fl_chart) - Data visualization for mood tracking
- [Provider](https://pub.dev/packages/provider) - State management

## Getting Started

1. Clone the repository down to your local machine:
```bash
git clone https://github.com/parassawal/Motive.git
```

2. Ensure you have the Flutter SDK installed (`^3.10.7` recommended). 

3. Install the dependencies:
```bash
flutter pub get
```

4. You will need a valid `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) configured with Firebase for the backend to function correctly. Ensure these are placed in the appropriate `android/app` and `ios/Runner` directories, respectively.

5. Run the app:
```bash
flutter run
```

## Platform Support
This project compiles to Android, iOS, Web, macOS, Windows, and Linux. However, it is primarily optimized for Mobile (Android/iOS) given the nature of the camera and face detection plugins.
