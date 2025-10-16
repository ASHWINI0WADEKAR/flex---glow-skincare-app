import 'dart:io';
import 'dart:io';
import 'dart:math';
import 'dart:ui';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;

class FaceShapeDetectionService {
  static Future<Map<String, dynamic>> detectFaceShape(File imageFile) async {
    try {
      // Load and process image
      final imageBytes = await imageFile.readAsBytes();
      
      // Decode image to get actual dimensions
      final decodedImage = img.decodeImage(imageBytes);
      if (decodedImage == null) {
        throw Exception('Failed to decode image');
      }
      
      final inputImage = InputImage.fromFile(imageFile);

      // Initialize face detector
      final faceDetector = FaceDetector(
        options: FaceDetectorOptions(
          enableContours: true,
          enableLandmarks: true,
          enableClassification: true,
          enableTracking: true,
          minFaceSize: 0.1,
          performanceMode: FaceDetectorMode.accurate,
        ),
      );

      // Detect faces
      final faces = await faceDetector.processImage(inputImage);
      
      if (faces.isEmpty) {
        return {
          'success': false,
          'message': 'No face detected. Please ensure your face is clearly visible in the image.',
        };
      }

      // Get the first (largest) face
      final face = faces.first;
      
      // Analyze face shape using landmarks
      final faceShape = _analyzeFaceShape(face);
      
      // Generate face landmarks for visualization
      final landmarks = _generateFaceLandmarks(face);
      
      return {
        'success': true,
        'faceShape': faceShape,
        'confidence': _calculateConfidence(face),
        'landmarks': landmarks,
        'measurements': _getFaceMeasurements(face),
        'recommendations': _getFaceYogaRecommendations(faceShape),
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Face shape detection failed: $e',
      };
    }
  }

  // Analyze face shape using facial landmarks
  static String _analyzeFaceShape(Face face) {
    // Get key facial measurements
    final measurements = _getFaceMeasurements(face);
    
    // Calculate ratios for shape determination
    final jawToForeheadRatio = measurements['jawWidth']! / measurements['foreheadWidth']!;
    final cheekToJawRatio = measurements['cheekWidth']! / measurements['jawWidth']!;
    final faceLengthToWidthRatio = measurements['faceLength']! / measurements['faceWidth']!;
    final chinToCheekRatio = measurements['chinWidth']! / measurements['cheekWidth']!;

    // Determine face shape based on ratios
    if (faceLengthToWidthRatio > 1.4) {
      return 'Oval';
    } else if (jawToForeheadRatio > 0.9 && faceLengthToWidthRatio < 1.1) {
      return 'Square';
    } else if (jawToForeheadRatio < 0.7 && chinToCheekRatio < 0.8) {
      return 'Heart';
    } else if (cheekToJawRatio > 1.2 && jawToForeheadRatio < 0.8) {
      return 'Diamond';
    } else if (faceLengthToWidthRatio < 1.1 && jawToForeheadRatio > 0.8) {
      return 'Round';
    } else {
      return 'Oval'; // Default fallback
    }
  }

  // Get detailed face measurements
  static Map<String, double> _getFaceMeasurements(Face face) {
    final landmarks = face.landmarks;
    
    // Key points for measurements
    final leftEar = landmarks[FaceLandmarkType.leftEar]?.position;
    final rightEar = landmarks[FaceLandmarkType.rightEar]?.position;
    final leftEye = landmarks[FaceLandmarkType.leftEye]?.position;
    final rightEye = landmarks[FaceLandmarkType.rightEye]?.position;
    final noseBase = landmarks[FaceLandmarkType.noseBase]?.position;
    final bottomMouth = landmarks[FaceLandmarkType.bottomMouth]?.position;
    final leftCheek = landmarks[FaceLandmarkType.leftCheek]?.position;
    final rightCheek = landmarks[FaceLandmarkType.rightCheek]?.position;

    if (leftEar == null || rightEar == null || leftEye == null || rightEye == null) {
      // Fallback measurements using bounding box
      final boundingBox = face.boundingBox;
      return {
        'faceWidth': boundingBox.width.toDouble(),
        'faceLength': boundingBox.height.toDouble(),
        'foreheadWidth': boundingBox.width * 0.8,
        'cheekWidth': boundingBox.width * 0.9,
        'jawWidth': boundingBox.width * 0.7,
        'chinWidth': boundingBox.width * 0.5,
      };
    }

    // Calculate measurements
    final faceWidth = _calculateDistance(
      Offset(leftEar.x.toDouble(), leftEar.y.toDouble()),
      Offset(rightEar.x.toDouble(), rightEar.y.toDouble())
    );
    final faceLength = _calculateDistance(
      Offset((leftEye.x + rightEye.x) / 2.0, (leftEye.y + rightEye.y) / 2.0),
      bottomMouth != null 
        ? Offset(bottomMouth.x.toDouble(), bottomMouth.y.toDouble())
        : Offset(noseBase?.x.toDouble() ?? 0, noseBase?.y.toDouble() ?? 0),
    );
    
    final foreheadWidth = _calculateDistance(
      Offset(leftEye.x.toDouble(), leftEye.y.toDouble()),
      Offset(rightEye.x.toDouble(), rightEye.y.toDouble())
    ) * 1.2;
    final cheekWidth = leftCheek != null && rightCheek != null 
        ? _calculateDistance(
            Offset(leftCheek.x.toDouble(), leftCheek.y.toDouble()),
            Offset(rightCheek.x.toDouble(), rightCheek.y.toDouble())
          )
        : faceWidth * 0.9;
    final jawWidth = faceWidth * 0.7;
    final chinWidth = faceWidth * 0.5;

    return {
      'faceWidth': faceWidth,
      'faceLength': faceLength,
      'foreheadWidth': foreheadWidth,
      'cheekWidth': cheekWidth,
      'jawWidth': jawWidth,
      'chinWidth': chinWidth,
    };
  }

  // Calculate distance between two points
  static double _calculateDistance(Offset point1, Offset point2) {
    final dx = point1.dx - point2.dx;
    final dy = point1.dy - point2.dy;
    return sqrt(dx * dx + dy * dy);
  }

  // Generate face landmarks for visualization
  static List<Map<String, dynamic>> _generateFaceLandmarks(Face face) {
    final landmarks = <Map<String, dynamic>>[];
    final faceLandmarks = face.landmarks;

    // Add key landmarks for visualization
    for (final landmarkType in FaceLandmarkType.values) {
      final landmark = faceLandmarks[landmarkType];
      if (landmark != null) {
        landmarks.add({
          'type': landmarkType.toString(),
          'x': landmark.position.x.toDouble(),
          'y': landmark.position.y.toDouble(),
          'confidence': 0.8, // Default confidence since ML Kit doesn't provide landmark confidence
        });
      }
    }

    return landmarks;
  }

  // Calculate detection confidence
  static double _calculateConfidence(Face face) {
    // Base confidence on face detection quality
    double confidence = 0.8; // Base confidence
    
    // Adjust based on face size (larger faces are easier to analyze)
    final faceArea = face.boundingBox.width * face.boundingBox.height;
    if (faceArea > 50000) confidence += 0.1;
    if (faceArea > 100000) confidence += 0.1;
    
    // Adjust based on landmarks quality
    final landmarks = face.landmarks;
    int validLandmarks = 0;
    for (final landmark in landmarks.values) {
      if (landmark != null) validLandmarks++; // Count valid landmarks
    }
    
    if (validLandmarks > 10) confidence += 0.1;
    if (validLandmarks > 15) confidence += 0.1;
    
    return confidence.clamp(0.0, 1.0);
  }

  // Get face yoga recommendations based on detected shape
  static Map<String, dynamic> _getFaceYogaRecommendations(String faceShape) {
    final recommendations = <String>[];
    final exercises = <Map<String, dynamic>>[];

    switch (faceShape.toLowerCase()) {
      case 'round':
        recommendations.addAll([
          'Focus on jawline exercises to create definition',
          'Practice cheekbone lifting exercises',
          'Work on neck and jaw strengthening',
        ]);
        exercises.addAll([
          {
            'name': 'Jawline Definition',
            'description': 'Tilt head back, pucker lips, hold for 10 seconds',
            'reps': '10-15 times',
            'benefits': 'Strengthens jawline and reduces double chin',
          },
          {
            'name': 'Cheekbone Lift',
            'description': 'Smile wide, place fingers on cheekbones, lift up',
            'reps': '15-20 times',
            'benefits': 'Lifts and defines cheekbones',
          },
        ]);
        break;

      case 'square':
        recommendations.addAll([
          'Soften angular features with gentle exercises',
          'Focus on relaxation techniques',
          'Work on jaw tension release',
        ]);
        exercises.addAll([
          {
            'name': 'Jaw Relaxation',
            'description': 'Open mouth wide, then close slowly',
            'reps': '10 times',
            'benefits': 'Releases jaw tension and softens features',
          },
          {
            'name': 'Gentle Massage',
            'description': 'Circular motions on temples and jaw',
            'reps': '2-3 minutes',
            'benefits': 'Relaxes facial muscles',
          },
        ]);
        break;

      case 'heart':
        recommendations.addAll([
          'Balance forehead and chin proportions',
          'Focus on jawline strengthening',
          'Work on overall facial harmony',
        ]);
        exercises.addAll([
          {
            'name': 'Chin Strengthening',
            'description': 'Press tongue to roof of mouth, hold',
            'reps': '10-15 seconds',
            'benefits': 'Strengthens chin and jawline',
          },
          {
            'name': 'Forehead Relaxation',
            'description': 'Gentle upward strokes on forehead',
            'reps': '1-2 minutes',
            'benefits': 'Relaxes forehead muscles',
          },
        ]);
        break;

      case 'diamond':
        recommendations.addAll([
          'Soften angular cheekbones',
          'Focus on jawline exercises',
          'Work on overall facial balance',
        ]);
        exercises.addAll([
          {
            'name': 'Cheekbone Softening',
            'description': 'Gentle circular motions on cheekbones',
            'reps': '2-3 minutes',
            'benefits': 'Softens angular features',
          },
          {
            'name': 'Jawline Definition',
            'description': 'Tilt head back, pucker lips, hold',
            'reps': '10-15 times',
            'benefits': 'Defines jawline and chin',
          },
        ]);
        break;

      case 'oval':
        recommendations.addAll([
          'Maintain natural proportions',
          'Focus on overall facial health',
          'Work on muscle tone and circulation',
        ]);
        exercises.addAll([
          {
            'name': 'Full Face Massage',
            'description': 'Gentle upward strokes across entire face',
            'reps': '3-5 minutes',
            'benefits': 'Improves circulation and muscle tone',
          },
          {
            'name': 'Facial Yoga Flow',
            'description': 'Combination of gentle exercises',
            'reps': '10-15 minutes',
            'benefits': 'Maintains facial harmony and health',
          },
        ]);
        break;

      default:
        recommendations.addAll([
          'Focus on overall facial health',
          'Practice general face yoga exercises',
          'Work on muscle tone and circulation',
        ]);
        exercises.addAll([
          {
            'name': 'General Face Yoga',
            'description': 'Basic facial exercises for all shapes',
            'reps': '10-15 minutes daily',
            'benefits': 'Improves overall facial health',
          },
        ]);
    }

    return {
      'recommendations': recommendations,
      'exercises': exercises,
      'dailyRoutine': _getDailyRoutine(faceShape),
    };
  }

  // Get daily routine based on face shape
  static Map<String, dynamic> _getDailyRoutine(String faceShape) {
    return {
      'morning': [
        'Gentle facial massage (2-3 minutes)',
        'Basic face yoga exercises (5-10 minutes)',
        'Moisturize and apply sunscreen',
      ],
      'evening': [
        'Relaxing facial massage (3-5 minutes)',
        'Targeted exercises for your face shape (10-15 minutes)',
        'Gentle cleansing and moisturizing',
      ],
      'weekly': [
        'Deep facial massage (10-15 minutes)',
        'Advanced face yoga routine (20-30 minutes)',
        'Face mask and relaxation',
      ],
    };
  }
}
