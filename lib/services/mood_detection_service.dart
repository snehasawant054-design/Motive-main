import 'dart:math';
import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import '../utils/constants.dart';

class MoodDetectionResult {
  final MoodType mood;
  final double confidence;

  MoodDetectionResult({required this.mood, required this.confidence});
}

class MoodDetectionService {
  late final FaceDetector _faceDetector;
  bool _isInitialized = false;

  void initialize() {
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableClassification: true,
        enableLandmarks: true,
        enableTracking: true,
        performanceMode: FaceDetectorMode.accurate,
      ),
    );
    _isInitialized = true;
  }

  bool get isInitialized => _isInitialized;

  Future<MoodDetectionResult?> detectMoodFromImage(InputImage inputImage) async {
    if (!_isInitialized) initialize();

    try {
      final faces = await _faceDetector.processImage(inputImage);

      if (faces.isEmpty) return null;

      final face = faces.first;
      return _analyzeFace(face);
    } catch (e) {
      print('Mood detection error: $e');
      return null;
    }
  }

  MoodDetectionResult _analyzeFace(Face face) {
    final smileProb = face.smilingProbability ?? 0.5;
    final leftEyeOpen = face.leftEyeOpenProbability ?? 0.5;
    final rightEyeOpen = face.rightEyeOpenProbability ?? 0.5;
    final avgEyeOpen = (leftEyeOpen + rightEyeOpen) / 2;

    MoodType mood;
    double confidence;

    if (smileProb > 0.75) {
      mood = MoodType.happy;
      confidence = smileProb;
    } else if (smileProb > 0.5 && avgEyeOpen > 0.7) {
      mood = MoodType.surprised;
      confidence = (smileProb + avgEyeOpen) / 2;
    } else if (smileProb >= 0.3 && smileProb <= 0.6) {
      mood = MoodType.neutral;
      confidence = 1.0 - (smileProb - 0.45).abs() * 3;
    } else if (smileProb < 0.3 && avgEyeOpen < 0.4) {
      mood = MoodType.angry;
      confidence = (1.0 - smileProb + (1.0 - avgEyeOpen)) / 2;
    } else if (smileProb < 0.2 && avgEyeOpen > 0.6) {
      mood = MoodType.fear;
      confidence = (1.0 - smileProb + avgEyeOpen) / 2;
    } else if (smileProb < 0.3) {
      mood = MoodType.sad;
      confidence = 1.0 - smileProb;
    } else {
      mood = MoodType.neutral;
      confidence = 0.5;
    }

    confidence = max(0.3, min(0.98, confidence));

    return MoodDetectionResult(mood: mood, confidence: confidence);
  }

  InputImage? buildInputImage(CameraImage cameraImage, CameraDescription camera) {
    try {
      final rotation = _rotationFromCamera(camera);
      final format = InputImageFormat.nv21;

      final plane = cameraImage.planes.first;
      final inputImage = InputImage.fromBytes(
        bytes: plane.bytes,
        metadata: InputImageMetadata(
          size: Size(
            cameraImage.width.toDouble(),
            cameraImage.height.toDouble(),
          ),
          rotation: rotation,
          format: format,
          bytesPerRow: plane.bytesPerRow,
        ),
      );
      return inputImage;
    } catch (e) {
      print('Build input image error: $e');
      return null;
    }
  }

  InputImageRotation _rotationFromCamera(CameraDescription camera) {
    final sensorOrientation = camera.sensorOrientation;
    switch (sensorOrientation) {
      case 0:
        return InputImageRotation.rotation0deg;
      case 90:
        return InputImageRotation.rotation90deg;
      case 180:
        return InputImageRotation.rotation180deg;
      case 270:
        return InputImageRotation.rotation270deg;
      default:
        return InputImageRotation.rotation0deg;
    }
  }

  void dispose() {
    if (_isInitialized) {
      _faceDetector.close();
    }
  }
}
