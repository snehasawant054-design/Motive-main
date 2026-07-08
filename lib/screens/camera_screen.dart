import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import '../services/mood_detection_service.dart';
import '../services/firebase_service.dart';
import '../utils/constants.dart';
import '../widgets/mood_card.dart';
import '../widgets/suggestion_box.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  CameraController? _cameraController;
  final MoodDetectionService _moodService = MoodDetectionService();
  bool _isInitialized = false;
  bool _isScanning = false;
  bool _showResults = false;
  MoodDetectionResult? _result;
  String _statusText = 'Position your face in the frame';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _moodService.initialize();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      final frontCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );

      await _cameraController!.initialize();
      if (mounted) {
        setState(() => _isInitialized = true);
      }
    } catch (e) {
      print('Camera init error: $e');
      if (mounted) {
        setState(() => _statusText = 'Camera not available');
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameraController == null || !_cameraController!.value.isInitialized)
      return;
    if (state == AppLifecycleState.inactive) {
      _cameraController?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _moodService.dispose();
    super.dispose();
  }

  Future<void> _scanMood() async {
    if (_cameraController == null ||
        !_cameraController!.value.isInitialized ||
        _isScanning) return;

    setState(() {
      _isScanning = true;
      _statusText = 'Analyzing your expression...';
    });

    try {
      final image = await _cameraController!.takePicture();
      final inputImage = InputImage.fromFilePath(image.path);
      final result = await _moodService.detectMoodFromImage(inputImage);

      if (mounted) {
        if (result != null) {
          setState(() {
            _result = result;
            _showResults = true;
            _isScanning = false;
            _statusText = 'Mood detected!';
          });
        } else {
          setState(() {
            _isScanning = false;
            _statusText = 'No face detected. Try again.';
          });
        }
      }

      // Clean up temp file
      try {
        await File(image.path).delete();
      } catch (_) {}
    } catch (e) {
      print('Scan error: $e');
      if (mounted) {
        setState(() {
          _isScanning = false;
          _statusText = 'Error scanning. Try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Mood Scan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _showResults ? _buildResultsView() : _buildCameraView(),
    );
  }

  Widget _buildCameraView() {
    return Column(
      children: [
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: _isScanning
                    ? AppTheme.accent
                    : AppTheme.primary.withValues(alpha: 0.3),
                width: 2,
              ),
              boxShadow: _isScanning
                  ? [
                      BoxShadow(
                        color: AppTheme.accent.withValues(alpha: 0.3),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ]
                  : [],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: _isInitialized
                  ? CameraPreview(_cameraController!)
                  : Container(
                      color: AppTheme.surfaceLight,
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              color: AppTheme.primary,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Initializing camera...',
                              style:
                                  TextStyle(color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        ),
        // Status text
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            _statusText,
            style: TextStyle(
              fontSize: 16,
              color: _isScanning ? AppTheme.accent : AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 20),
        // Scan button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: SizedBox(
            width: double.infinity,
            height: 58,
            child: ElevatedButton(
              onPressed: _isScanning ? null : _scanMood,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    _isScanning ? AppTheme.surfaceLight : AppTheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: _isScanning
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: AppTheme.accent,
                            strokeWidth: 2.5,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text('Scanning...'),
                      ],
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.face_rounded, size: 24),
                        SizedBox(width: 10),
                        Text(
                          'Scan My Mood',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _buildResultsView() {
    if (_result == null) return const SizedBox();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          MoodCard(
            mood: _result!.mood,
            confidence: _result!.confidence,
          ),
          const SizedBox(height: 24),
          // Suggestions
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Suggested Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ),
          const SizedBox(height: 14),
          ...(_result!.mood.suggestions.map((suggestion) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SuggestionBox(
                text: suggestion,
                icon: _getSuggestionIcon(suggestion),
                color: _result!.mood.color,
                onTap: () => _handleSuggestion(suggestion),
              ),
            );
          })),
          const SizedBox(height: 20),
          // Action buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isScanning ? null : () async {
                    setState(() => _isScanning = true);
                    try {
                      await FirebaseService().saveMoodEntry(
                        mood: _result!.mood,
                        confidence: _result!.confidence,
                      );
                      if (mounted) {
                         Navigator.pop(context, {
                          'mood': _result!.mood,
                          'confidence': _result!.confidence,
                        });
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Failed to save: $e')),
                        );
                        setState(() => _isScanning = false);
                      }
                    }
                  },
                  icon: _isScanning 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.save_rounded, size: 20),
                  label: Text(_isScanning ? 'Saving...' : 'Save Mood'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.success,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _showResults = false;
                      _result = null;
                      _statusText = 'Position your face in the frame';
                    });
                  },
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  label: const Text('Scan Again'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppTheme.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  IconData _getSuggestionIcon(String suggestion) {
    final lower = suggestion.toLowerCase();
    if (lower.contains('breathing') || lower.contains('breath'))
      return Icons.air_rounded;
    if (lower.contains('music') || lower.contains('listen'))
      return Icons.music_note_rounded;
    if (lower.contains('journal') || lower.contains('write'))
      return Icons.edit_note_rounded;
    if (lower.contains('walk')) return Icons.directions_walk_rounded;
    if (lower.contains('meditat')) return Icons.self_improvement_rounded;
    if (lower.contains('talk') || lower.contains('friend'))
      return Icons.people_rounded;
    if (lower.contains('video') || lower.contains('watch'))
      return Icons.play_circle_rounded;
    if (lower.contains('creative') || lower.contains('goal'))
      return Icons.star_rounded;
    if (lower.contains('ground')) return Icons.landscape_rounded;
    if (lower.contains('count')) return Icons.timer_rounded;
    if (lower.contains('water')) return Icons.water_drop_rounded;
    return Icons.lightbulb_rounded;
  }

  void _handleSuggestion(String suggestion) {
    final lower = suggestion.toLowerCase();
    if (lower.contains('breathing') || lower.contains('meditat')) {
      Navigator.pushNamed(context, '/meditation');
    } else if (lower.contains('journal') || lower.contains('write') || lower.contains('gratitude')) {
      Navigator.pushNamed(context, '/journal');
    }
  }
}
