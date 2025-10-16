import 'dart:io';
import 'dart:math';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;

class EnhancedFaceShapeService {
  /// Enhanced face shape detection using ML Kit with improved analysis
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

      // Initialize face detector with enhanced options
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
          'message': 'No face detected in the image.',
          'suggestion': 'Please ensure:\n• Your face is clearly visible\n• Good lighting conditions\n• Face is looking towards camera\n• Remove any obstructions',
          'validationCode': 'NO_FACE_DETECTED',
        };
      }

      // Get the first (largest) face
      final face = faces.first;
      
      // Validate face quality
      final validation = _validateFaceQuality(face);
      if (!validation['isValid']) {
        return {
          'success': false,
          'message': validation['message'],
          'suggestion': validation['suggestion'],
          'validationCode': validation['code'],
        };
      }
      
      // Enhanced face shape analysis
      final faceShape = _enhancedFaceShapeAnalysis(face);
      
      // Generate enhanced landmarks visualization
      final landmarks = _generateEnhancedLandmarks(face);
      
      return {
        'success': true,
        'faceShape': faceShape,
        'confidence': _calculateEnhancedConfidence(face),
        'landmarks': landmarks,
        'measurements': _getDetailedMeasurements(face),
        'recommendations': _getEnhancedFaceYogaRecommendations(faceShape),
        'analysisMethod': 'Enhanced ML Kit Detection',
        'faceObject': face, // Add face object for geometric overlay
      };
      
    } catch (e) {
      return {
        'success': false,
        'message': 'Enhanced face detection failed: $e',
      };
    }
  }

  /// Validate face quality for better detection
  static Map<String, dynamic> _validateFaceQuality(Face face) {
    final boundingBox = face.boundingBox;
    final landmarks = face.landmarks;
    
    // Check face size (too small)
    final faceArea = boundingBox.width * boundingBox.height;
    if (faceArea < 10000) {
      return {
        'isValid': false,
        'message': 'Face is too small in the image',
        'suggestion': 'Please:\n• Move closer to the camera\n• Crop the image to focus on your face\n• Use higher resolution image',
        'code': 'FACE_TOO_SMALL',
      };
    }
    
    // Check if face is too close to edges
    if (boundingBox.left < 10 || boundingBox.top < 10) {
      return {
        'isValid': false,
        'message': 'Face is too close to image edge',
        'suggestion': 'Please:\n• Center your face in the image\n• Ensure full face is visible\n• Leave some space around your face',
        'code': 'FACE_EDGE_TOO_CLOSE',
      };
    }
    
    // Check landmark quality
    int validLandmarks = 0;
    for (final landmark in landmarks.values) {
      if (landmark != null) validLandmarks++;
    }
    
    if (validLandmarks < 8) {
      return {
        'isValid': false,
        'message': 'Face landmarks not clear enough',
        'suggestion': 'Please:\n• Ensure good lighting\n• Face camera directly\n• Remove sunglasses or face coverings\n• Keep face expression neutral',
        'code': 'POOR_LANDMARK_QUALITY',
      };
    }
    
    // Check for face angle (using eye positions)
    final leftEye = landmarks[FaceLandmarkType.leftEye]?.position;
    final rightEye = landmarks[FaceLandmarkType.rightEye]?.position;
    
    if (leftEye != null && rightEye != null) {
      final eyeAngle = (leftEye.y - rightEye.y).abs();
      if (eyeAngle > 20) {
        return {
          'isValid': false,
          'message': 'Face is tilted too much',
          'suggestion': 'Please:\n• Hold your head straight\n• Keep both eyes level\n• Face the camera directly',
          'code': 'FACE_TOO_TILTED',
        };
      }
    }
    
    // Check face rotation (profile vs frontal)
    final noseBase = landmarks[FaceLandmarkType.noseBase]?.position;
    if (leftEye != null && rightEye != null && noseBase != null) {
      final eyeCenterX = (leftEye.x + rightEye.x) / 2;
      final noseOffsetRatio = (noseBase.x - eyeCenterX).abs() / boundingBox.width;
      
      if (noseOffsetRatio > 0.1) {
        return {
          'isValid': false,
          'message': 'Face is turned to the side',
          'suggestion': 'Please:\n• Face the camera directly\n• Look straight ahead\n• Avoid profile or side angles',
          'code': 'FACE_PROFILE_ANGLE',
        };
      }
    }
    
    return {
      'isValid': true,
      'message': 'Face quality is good',
      'code': 'VALIDATION_PASSED',
    };
  }

  /// Enhanced face shape analysis with more sophisticated algorithms
  static String _enhancedFaceShapeAnalysis(Face face) {
    final measurements = _getDetailedMeasurements(face);
    final contours = face.contours;
    
    // Advanced ratio calculations
    final faceLength = measurements['faceLength']!;
    final faceWidth = measurements['faceWidth']!;
    final jawWidth = measurements['jawWidth']!;
    final foreheadWidth = measurements['foreheadWidth']!;
    final cheekWidth = measurements['cheekWidth']!;
    
    final lengthToWidthRatio = faceLength / faceWidth;
    final jawToForeheadRatio = jawWidth / foreheadWidth;
    final cheekToJawRatio = cheekWidth / jawWidth;
    final widthToHeightRatio = faceWidth / faceLength;
    
    // Enhanced shape analysis using multiple factors
    final shapeScores = <String, double>{
      'Oval': _calculateOvalScore(lengthToWidthRatio, jawToForeheadRatio, cheekToJawRatio),
      'Round': _calculateRoundScore(lengthToWidthRatio, widthToHeightRatio, jawToForeheadRatio),
      'Square': _calculateSquareScore(lengthToWidthRatio, jawToForeheadRatio, contours),
      'Heart': _calculateHeartScore(jawToForeheadRatio, cheekToJawRatio, contours),
      'Diamond': _calculateDiamondScore(cheekToJawRatio, jawToForeheadRatio, foreheadWidth),
    };
    
    // Return the shape with the highest score
    return shapeScores.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  /// Calculate oval face score
  static double _calculateOvalScore(double lengthToWidth, double jawToForehead, double cheekToJaw) {
    double score = 0.0;
    
    // Ideal oval: length 1.5x width, jaw slightly narrower than forehead
    if (lengthToWidth >= 1.4 && lengthToWidth <= 1.7) score += 0.4;
    if (jawToForehead >= 0.8 && jawToForehead <= 1.0) score += 0.3;
    if (cheekToJaw >= 1.0 && cheekToJaw <= 1.2) score += 0.3;
    
    return score;
  }

  /// Calculate round face score
  static double _calculateRoundScore(double lengthToWidth, double widthToHeight, double jawToForehead) {
    double score = 0.0;
    
    // Round face: similar width and height, soft jawline
    if (lengthToWidth >= 0.9 && lengthToWidth <= 1.2) score += 0.4;
    if (widthToHeight >= 0.8 && widthToHeight <= 1.1) score += 0.3;
    if (jawToForehead >= 0.85 && jawToForehead <= 1.05) score += 0.3;
    
    return score;
  }

  /// Calculate square face score
  static double _calculateSquareScore(double lengthToWidth, double jawToForehead, Map<FaceContourType, FaceContour?> contours) {
    double score = 0.0;
    
    // Square face: similar width and height, strong jawline
    if (lengthToWidth >= 0.95 && lengthToWidth <= 1.15) score += 0.3;
    if (jawToForehead >= 0.9 && jawToForehead <= 1.1) score += 0.4;
    
    // Check for angular jawline using contours
    final jawContour = contours[FaceContourType.face];
    if (jawContour != null && _hasAngularJawline(jawContour)) {
      score += 0.3;
    }
    
    return score;
  }

  /// Calculate heart face score
  static double _calculateHeartScore(double jawToForehead, double cheekToJaw, Map<FaceContourType, FaceContour?> contours) {
    double score = 0.0;
    
    // Heart face: narrow jaw, wide forehead
    if (jawToForehead >= 0.5 && jawToForehead <= 0.8) score += 0.4;
    if (cheekToJaw >= 1.1 && cheekToJaw <= 1.4) score += 0.3;
    
    // Check for pointed chin using contours
    final jawContour = contours[FaceContourType.face];
    if (jawContour != null && _hasPointedChin(jawContour)) {
      score += 0.3;
    }
    
    return score;
  }

  /// Calculate diamond face score
  static double _calculateDiamondScore(double cheekToJaw, double jawToForehead, double foreheadWidth) {
    double score = 0.0;
    
    // Diamond face: wide cheeks, narrow forehead and jaw
    if (cheekToJaw >= 1.2 && cheekToJaw <= 1.5) score += 0.4;
    if (jawToForehead >= 0.7 && jawToForehead <= 0.9) score += 0.3;
    
    // Additional check for narrow forehead
    if (foreheadWidth < 100) score += 0.3; // Adjust threshold as needed
    
    return score;
  }

  /// Check if jawline is angular (for square faces)
  static bool _hasAngularJawline(FaceContour jawContour) {
    final points = jawContour.points;
    if (points.length < 10) return false;
    
    // Calculate angles between consecutive points
    double totalAngleVariation = 0.0;
    for (int i = 1; i < points.length - 1; i++) {
      final angle = _calculateAngle(points[i-1], points[i], points[i+1]);
      totalAngleVariation += angle.abs();
    }
    
    // Higher variation indicates more angular jawline
    return totalAngleVariation > 10.0; // Adjust threshold as needed
  }

  /// Check if chin is pointed (for heart faces)
  static bool _hasPointedChin(FaceContour jawContour) {
    final points = jawContour.points;
    if (points.length < 5) return false;
    
    // Find the bottom-most point (chin)
    Point<int> chinPoint = points[0];
    for (final point in points) {
      if (point.y > chinPoint.y) {
        chinPoint = point;
      }
    }
    
    // Check if chin point is significantly lower than surrounding points
    int nearbyPoints = 0;
    int lowerPoints = 0;
    
    for (final point in points) {
      final distance = sqrt(pow(point.x - chinPoint.x, 2) + pow(point.y - chinPoint.y, 2));
      if (distance < 50) { // Points near the chin
        nearbyPoints++;
        if (point.y < chinPoint.y - 10) lowerPoints++;
      }
    }
    
    return lowerPoints < nearbyPoints * 0.3; // Chin is pointed if few nearby points are lower
  }

  /// Calculate angle between three points
  static double _calculateAngle(Point<int> p1, Point<int> p2, Point<int> p3) {
    final v1 = Point(p1.x - p2.x, p1.y - p2.y);
    final v2 = Point(p3.x - p2.x, p3.y - p2.y);
    
    final dot = v1.x * v2.x + v1.y * v2.y;
    final cross = v1.x * v2.y - v1.y * v2.x;
    
    return atan2(cross, dot) * 180 / pi;
  }

  /// Get detailed face measurements
  static Map<String, double> _getDetailedMeasurements(Face face) {
    final landmarks = face.landmarks;
    final boundingBox = face.boundingBox;
    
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
      // Enhanced fallback measurements using bounding box
      return {
        'faceWidth': boundingBox.width.toDouble(),
        'faceLength': boundingBox.height.toDouble(),
        'foreheadWidth': boundingBox.width * 0.85,
        'cheekWidth': boundingBox.width * 0.95,
        'jawWidth': boundingBox.width * 0.75,
        'chinWidth': boundingBox.width * 0.55,
        'eyeDistance': boundingBox.width * 0.3,
        'noseWidth': boundingBox.width * 0.15,
      };
    }

    // Enhanced calculations
    final faceWidth = _calculateDistance(
      Point(leftEar.x.toDouble(), leftEar.y.toDouble()),
      Point(rightEar.x.toDouble(), rightEar.y.toDouble())
    );
    
    final eyeDistance = _calculateDistance(
      Point(leftEye.x.toDouble(), leftEye.y.toDouble()),
      Point(rightEye.x.toDouble(), rightEye.y.toDouble())
    );
    
    final faceLength = bottomMouth != null && leftEye != null 
        ? _calculateDistance(
            Point((leftEye.x + rightEye.x) / 2.0, (leftEye.y + rightEye.y) / 2.0),
            Point(bottomMouth.x.toDouble(), bottomMouth.y.toDouble()),
          ) * 2.0 // Estimate full face length
        : boundingBox.height.toDouble();
    
    final foreheadWidth = eyeDistance * 1.3;
    final cheekWidth = leftCheek != null && rightCheek != null 
        ? _calculateDistance(
            Point(leftCheek.x.toDouble(), leftCheek.y.toDouble()),
            Point(rightCheek.x.toDouble(), rightCheek.y.toDouble())
          )
        : faceWidth * 0.95;
    
    final jawWidth = faceWidth * 0.75;
    final chinWidth = faceWidth * 0.55;
    final noseWidth = noseBase != null ? faceWidth * 0.15 : faceWidth * 0.15;

    return {
      'faceWidth': faceWidth,
      'faceLength': faceLength,
      'foreheadWidth': foreheadWidth,
      'cheekWidth': cheekWidth,
      'jawWidth': jawWidth,
      'chinWidth': chinWidth,
      'eyeDistance': eyeDistance,
      'noseWidth': noseWidth,
    };
  }

  /// Calculate distance between two points
  static double _calculateDistance(Point<double> point1, Point<double> point2) {
    final dx = point1.x - point2.x;
    final dy = point1.y - point2.y;
    return sqrt(dx * dx + dy * dy);
  }

  /// Generate enhanced landmarks for visualization
  static List<Map<String, double>> _generateEnhancedLandmarks(Face face) {
    final landmarks = <Map<String, double>>[];
    final faceLandmarks = face.landmarks;
    final contours = face.contours;

    // Add facial landmarks
    for (final landmarkType in FaceLandmarkType.values) {
      final landmark = faceLandmarks[landmarkType];
      if (landmark != null) {
        landmarks.add({
          'x': landmark.position.x.toDouble(),
          'y': landmark.position.y.toDouble(),
          'confidence': 0.9,
          'type': landmarkType.index.toDouble(),
        });
      }
    }

    // Add contour points for enhanced visualization
    for (final contourType in FaceContourType.values) {
      final contour = contours[contourType];
      if (contour != null) {
        for (int i = 0; i < contour.points.length; i++) {
          final point = contour.points[i];
          landmarks.add({
            'x': point.x.toDouble(),
            'y': point.y.toDouble(),
            'confidence': 0.8,
            'type': (100 + contourType.index).toDouble(), // Offset to distinguish from landmarks
          });
        }
      }
    }

    return landmarks;
  }

  /// Calculate enhanced confidence
  static double _calculateEnhancedConfidence(Face face) {
    double confidence = 0.8; // Base confidence
    
    // Adjust based on face size
    final faceArea = face.boundingBox.width * face.boundingBox.height;
    if (faceArea > 50000) confidence += 0.1;
    if (faceArea > 100000) confidence += 0.1;
    
    // Adjust based on landmarks quality
    final landmarks = face.landmarks;
    int validLandmarks = 0;
    for (final landmark in landmarks.values) {
      if (landmark != null) validLandmarks++;
    }
    
    if (validLandmarks > 8) confidence += 0.1;
    if (validLandmarks > 12) confidence += 0.05;
    
    // Adjust based on contours availability
    final contours = face.contours;
    int validContours = 0;
    for (final contour in contours.values) {
      if (contour != null && contour.points.isNotEmpty) validContours++;
    }
    
    if (validContours > 5) confidence += 0.05;
    
    return confidence.clamp(0.0, 1.0);
  }

  /// Get enhanced face yoga recommendations
  static Map<String, dynamic> _getEnhancedFaceYogaRecommendations(String faceShape) {
    // This uses the same recommendations as the original service
    // but can be enhanced with more specific exercises
    return _getFaceYogaRecommendations(faceShape);
  }

  /// Get face yoga recommendations based on detected shape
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
            'name': 'Jawline Sculptor',
            'description': 'Tilt head back, pucker lips toward ceiling',
            'duration': '10 seconds',
            'reps': '15 times',
            'targetArea': 'Jawline',
            'steps': [
              'Sit or stand with spine straight',
              'Tilt your head back to look at ceiling',
              'Pucker your lips as if kissing',
              'Hold for 10 seconds',
              'Return to normal position and repeat'
            ],
            'benefits': 'Strengthens jawline and reduces double chin appearance',
          },
          {
            'name': 'Cheekbone Lift',
            'description': 'Smile wide while placing fingers on cheekbones',
            'duration': '5 seconds',
            'reps': '20 times',
            'targetArea': 'Cheekbones',
            'steps': [
              'Place middle fingers on cheekbones',
              'Smile as wide as possible',
              'Gently push cheekbones up with fingers',
              'Hold for 5 seconds',
              'Relax and repeat'
            ],
            'benefits': 'Lifts and defines cheekbones, creates more angular look',
          },
        ]);
        break;

      case 'square':
        recommendations.addAll([
          'Soften angular features with gentle exercises',
          'Focus on relaxation techniques for jaw',
          'Work on overall facial harmony',
        ]);
        exercises.addAll([
          {
            'name': 'Jaw Tension Release',
            'description': 'Gentle jaw massage and stretching',
            'duration': '3 minutes',
            'reps': 'Daily',
            'targetArea': 'Jaw',
            'steps': [
              'Place fingers on jaw muscles',
              'Make small circular motions',
              'Open mouth wide, then close slowly',
              'Repeat jaw opening 10 times',
              'Finish with gentle massage'
            ],
            'benefits': 'Releases jaw tension and softens angular features',
          },
        ]);
        break;

      case 'heart':
        recommendations.addAll([
          'Balance forehead and chin proportions',
          'Focus on jawline strengthening',
          'Work on lower face definition',
        ]);
        exercises.addAll([
          {
            'name': 'Chin Strengthening',
            'description': 'Press tongue to roof while tilting chin down',
            'duration': '15 seconds',
            'reps': '10 times',
            'targetArea': 'Chin & Jawline',
            'steps': [
              'Press tongue firmly to roof of mouth',
              'Tilt chin slightly downward',
              'Hold pressure for 15 seconds',
              'Relax and repeat',
              'Focus on feeling muscles under chin'
            ],
            'benefits': 'Strengthens chin area and defines lower face',
          },
        ]);
        break;

      case 'diamond':
        recommendations.addAll([
          'Soften angular cheekbones',
          'Balance narrow forehead and chin',
          'Focus on overall facial harmony',
        ]);
        exercises.addAll([
          {
            'name': 'Cheekbone Softening',
            'description': 'Gentle massage to relax prominent cheekbones',
            'duration': '3 minutes',
            'reps': 'Daily',
            'targetArea': 'Cheekbones',
            'steps': [
              'Use fingertips on cheekbones',
              'Make gentle circular motions',
              'Move from center outward',
              'Apply light pressure',
              'Focus on relaxation'
            ],
            'benefits': 'Softens angular cheekbone prominence',
          },
        ]);
        break;

      case 'oval':
        recommendations.addAll([
          'Maintain natural facial harmony',
          'Focus on overall muscle tone',
          'Work on anti-aging prevention',
        ]);
        exercises.addAll([
          {
            'name': 'Complete Face Yoga Flow',
            'description': 'Full facial workout for maintenance',
            'duration': '15 minutes',
            'reps': 'Daily',
            'targetArea': 'Full face',
            'steps': [
              'Start with gentle face massage',
              'Do 10 jawline exercises',
              'Practice 15 cheek lifts',
              'Finish with forehead smoothing',
              'End with relaxation'
            ],
            'benefits': 'Maintains facial harmony and prevents aging',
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
            'name': 'Universal Face Yoga',
            'description': 'Basic exercises suitable for all face shapes',
            'duration': '10 minutes',
            'reps': 'Daily',
            'targetArea': 'Full face',
            'steps': [
              'Begin with deep breathing',
              'Massage face gently',
              'Do basic facial expressions',
              'Include jaw and eye exercises',
              'End with relaxation'
            ],
            'benefits': 'Improves overall facial health and appearance',
          },
        ]);
    }

    return {
      'recommendations': recommendations,
      'exercises': exercises,
      'dailyRoutine': _getDailyRoutine(faceShape),
    };
  }

  /// Get daily routine recommendations
  static Map<String, dynamic> _getDailyRoutine(String faceShape) {
    return {
      'morning': [
        'Gentle facial massage (3-5 minutes)',
        'Basic face yoga exercises (5-10 minutes)',
        'Hydration and skincare routine',
      ],
      'evening': [
        'Relaxing facial massage (5-7 minutes)',
        'Targeted exercises for your face shape (10-15 minutes)',
        'Deep breathing and relaxation',
      ],
      'weekly': [
        'Extended face yoga session (20-30 minutes)',
        'Deep facial massage and self-care',
        'Progress tracking and photos',
      ],
    };
  }
}