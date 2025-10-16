import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:math' show Point, sqrt, pow;

class FaceYogaService {
  static final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableContours: true,
      enableClassification: true,
      enableLandmarks: true,
      enableTracking: false,
    ),
  );

  static Future<Map<String, dynamic>> analyzeFaceShape(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final faces = await _faceDetector.processImage(inputImage);
      
      if (faces.isEmpty) {
        return {
          'success': false,
          'message': 'No face detected. Please try again with a clear face photo.',
        };
      }

      final face = faces.first;
      final faceShape = _determineFaceShape(face);
      final exercises = _getExercisesForFaceShape(faceShape);
      
      return {
        'success': true,
        'faceShape': faceShape,
        'exercises': exercises,
        'confidence': face.headEulerAngleY != null ? 'High' : 'Medium',
      };
    } catch (e) {
      print('Face analysis error: $e');
      return {
        'success': false,
        'message': 'Error analyzing face. Please try again.',
      };
    }
  }

  static String _determineFaceShape(Face face) {
    final boundingBox = face.boundingBox;
    final width = boundingBox.width;
    final height = boundingBox.height;
    final ratio = width / height;

    // Get face contours if available
    final faceContour = face.contours[FaceContourType.face];
    
    if (faceContour != null && faceContour.points.length > 10) {
      final points = faceContour.points;
      
      // Calculate key measurements with improved accuracy
      final jawWidth = _calculateJawWidth(points);
      final foreheadWidth = _calculateForeheadWidth(points);
      final cheekWidth = _calculateCheekWidth(points);
      final faceLength = _calculateFaceLength(points);
      
      // Calculate ratios with better precision
      final jawToForeheadRatio = jawWidth / foreheadWidth;
      final cheekToJawRatio = cheekWidth / jawWidth;
      final cheekToForeheadRatio = cheekWidth / foreheadWidth;
      final widthToLengthRatio = width / faceLength;
      
      print('Face Analysis:');
      print('Width/Height Ratio: $ratio');
      print('Jaw/Forehead Ratio: $jawToForeheadRatio');
      print('Cheek/Jaw Ratio: $cheekToJawRatio');
      print('Cheek/Forehead Ratio: $cheekToForeheadRatio');
      print('Width/Length Ratio: $widthToLengthRatio');
      
      // More precise face shape detection with better thresholds
      // Diamond: Wide cheeks, narrow forehead and jaw
      if (cheekToForeheadRatio > 1.1 && cheekToJawRatio > 1.1 && 
          jawToForeheadRatio < 0.9 && widthToLengthRatio > 0.7) {
        return 'Diamond';
      }
      
      // Heart: Wide forehead, narrow jaw
      if (jawToForeheadRatio < 0.85 && widthToLengthRatio > 0.8) {
        return 'Heart';
      }
      
      // Square: Similar width measurements, more angular
      if (jawToForeheadRatio >= 0.9 && jawToForeheadRatio <= 1.1 && 
          widthToLengthRatio > 0.85 && ratio >= 0.95 && ratio <= 1.05) {
        return 'Square';
      }
      
      // Round: Similar width and height, softer angles
      if (ratio >= 0.95 && ratio <= 1.05 && widthToLengthRatio > 0.8) {
        return 'Round';
      }
      
      // Oblong: Much taller than wide
      if (widthToLengthRatio < 0.75) {
        return 'Oblong';
      }
      
      // Oval: Balanced proportions (default)
      return 'Oval';
    }
    
    // Fallback to basic ratio analysis with refined thresholds
    if (ratio > 1.1) return 'Round';
    if (ratio < 0.8) return 'Oblong';
    if (ratio >= 0.9 && ratio <= 1.1) return 'Square';
    return 'Oval';
  }

  static double _calculateJawWidth(List<Point<int>> points) {
    if (points.length < 10) return 0.0;
    // Use points from the lower part of the face contour for jaw
    final jawStart = (points.length * 0.6).round();
    final jawEnd = (points.length * 0.9).round();
    final leftJaw = points[jawStart];
    final rightJaw = points[jawEnd];
    return sqrt(pow(rightJaw.x - leftJaw.x, 2) + pow(rightJaw.y - leftJaw.y, 2));
  }

  static double _calculateForeheadWidth(List<Point<int>> points) {
    if (points.length < 10) return 0.0;
    // Use points from the upper part of the face contour for forehead
    final foreheadStart = (points.length * 0.1).round();
    final foreheadEnd = (points.length * 0.4).round();
    final leftForehead = points[foreheadStart];
    final rightForehead = points[foreheadEnd];
    return sqrt(pow(rightForehead.x - leftForehead.x, 2) + pow(rightForehead.y - leftForehead.y, 2));
  }

  static double _calculateCheekWidth(List<Point<int>> points) {
    if (points.length < 10) return 0.0;
    // Use points from the middle part of the face contour for cheeks
    final cheekStart = (points.length * 0.3).round();
    final cheekEnd = (points.length * 0.7).round();
    final leftCheek = points[cheekStart];
    final rightCheek = points[cheekEnd];
    return sqrt(pow(rightCheek.x - leftCheek.x, 2) + pow(rightCheek.y - leftCheek.y, 2));
  }

  static double _calculateFaceLength(List<Point<int>> points) {
    if (points.length < 10) return 0.0;
    // Calculate from forehead to chin
    final foreheadPoint = points[(points.length * 0.1).round()];
    final chinPoint = points[(points.length * 0.9).round()];
    return sqrt(pow(chinPoint.x - foreheadPoint.x, 2) + pow(chinPoint.y - foreheadPoint.y, 2));
  }

  static List<Map<String, dynamic>> _getExercisesForFaceShape(String faceShape) {
    final allExercises = {
      'Round': [
        {
          'name': 'Cheek Lift',
          'description': 'Lift your cheeks to create definition',
          'steps': [
            'Smile widely without showing teeth',
            'Place fingers on cheeks',
            'Lift cheeks upward',
            'Hold for 10 seconds',
            'Repeat 10 times'
          ],
          'targetArea': 'Cheeks',
          'duration': '2 minutes',
          'benefits': 'Defines cheekbones and reduces roundness',
          'videoUrl': 'https://www.youtube.com/watch?v=4hZJ0y3m2mA'
        },
        {
          'name': 'Fish Face',
          'description': 'Suck in cheeks to create hollow cheeks',
          'steps': [
            'Suck in your cheeks and lips',
            'Make a fish face',
            'Hold for 5 seconds',
            'Relax and repeat',
            'Do 15 repetitions'
          ],
          'targetArea': 'Cheeks',
          'duration': '2 minutes',
          'benefits': 'Tones cheek muscles and creates definition',
          'videoUrl': 'https://www.youtube.com/watch?v=5Hj3yKJ8L2k'
        },
        {
          'name': 'Jaw Release',
          'description': 'Define the jawline',
          'steps': [
            'Move jaw as if chewing',
            'Keep lips closed',
            'Breathe in deeply',
            'Breathe out while humming',
            'Repeat 10 times'
          ],
          'targetArea': 'Jawline',
          'duration': '3 minutes',
          'benefits': 'Strengthens jaw muscles and defines jawline',
          'videoUrl': 'https://www.youtube.com/watch?v=Ffoqv7p5u3U'
        }
      ],
      'Square': [
        {
          'name': 'Lip Circles',
          'description': 'Soften angular features',
          'steps': [
            'Purse lips into an O shape',
            'Move lips in circular motions',
            'Do 10 circles clockwise',
            'Do 10 circles counterclockwise',
            'Relax and repeat'
          ],
          'targetArea': 'Lips and Jaw',
          'duration': '2 minutes',
          'benefits': 'Softens harsh jawline angles',
          'videoUrl': 'https://www.youtube.com/watch?v=3l9zA1fP9i8'
        },
        {
          'name': 'Cheek Puff',
          'description': 'Add softness to angular features',
          'steps': [
            'Fill cheeks with air',
            'Transfer air from left to right',
            'Hold for 5 seconds each side',
            'Release air slowly',
            'Repeat 10 times'
          ],
          'targetArea': 'Cheeks',
          'duration': '3 minutes',
          'benefits': 'Adds volume and softness to cheeks',
          'videoUrl': 'https://www.youtube.com/watch?v=9yq0KQx_L1c'
        }
      ],
      'Oval': [
        {
          'name': 'Forehead Smoother',
          'description': 'Maintain smooth forehead',
          'steps': [
            'Place palms on forehead',
            'Apply gentle pressure',
            'Slide hands outward',
            'Repeat motion 10 times',
            'Focus on smoothing lines'
          ],
          'targetArea': 'Forehead',
          'duration': '2 minutes',
          'benefits': 'Prevents and reduces forehead lines',
          'videoUrl': 'https://www.youtube.com/watch?v=Yc8qZ9HztZk'
        },
        {
          'name': 'Eye Firming',
          'description': 'Maintain youthful eye area',
          'steps': [
            'Place fingers around eyes',
            'Gently pull skin taut',
            'Blink rapidly 20 times',
            'Close eyes tightly for 5 seconds',
            'Repeat sequence 5 times'
          ],
          'targetArea': 'Eye Area',
          'duration': '3 minutes',
          'benefits': 'Firms eye area and reduces crow\'s feet',
          'videoUrl': 'https://www.youtube.com/watch?v=R2n2pXwGmNQ'
        }
      ],
      'Heart': [
        {
          'name': 'Jaw Strengthener',
          'description': 'Balance narrow jawline',
          'steps': [
            'Jut lower jaw forward',
            'Lift lower lip over upper lip',
            'Hold for 10 seconds',
            'Relax and repeat',
            'Do 10 repetitions'
          ],
          'targetArea': 'Jawline',
          'duration': '3 minutes',
          'benefits': 'Strengthens and widens jawline appearance',
          'videoUrl': 'https://www.youtube.com/watch?v=2y2YlVgJjWw'
        },
        {
          'name': 'Chin Lift',
          'description': 'Define the chin area',
          'steps': [
            'Tilt head back slightly',
            'Push lower jaw forward',
            'Feel stretch under chin',
            'Hold for 10 seconds',
            'Return to normal position'
          ],
          'targetArea': 'Chin and Neck',
          'duration': '2 minutes',
          'benefits': 'Defines chin and reduces double chin',
          'videoUrl': 'https://www.youtube.com/watch?v=0aC0l0u8bvk'
        }
      ],
      'Diamond': [
        {
          'name': 'Jawline Shaper',
          'description': 'Strengthen and define the jawline',
          'steps': [
            'Jut jaw forward and hold',
            'Relax and repeat slowly',
            'Keep neck long and shoulders down'
          ],
          'targetArea': 'Jawline',
          'duration': '2 minutes',
          'benefits': 'Sharpens jawline and reduces jaw sag',
          'videoUrl': 'https://youtube.com/shorts/Pofg8Fuvef0?si=VfQdXRA8oHnrMph3'
        },
        {
          'name': 'Eye Lift Taps',
          'description': 'Lift and refresh eye area',
          'steps': [
            'Place fingers near outer eyes',
            'Lift gently and blink 10 times',
            'Relax and repeat'
          ],
          'targetArea': 'Eye Area',
          'duration': '1 minute',
          'benefits': 'Helps with droopiness and puffiness',
          'videoUrl': 'https://youtube.com/shorts/LtkHn_f4tiA?si=mQsaxcCFz-jSFKD9'
        },
        {
          'name': 'Eye Focus Pulses',
          'description': 'Firm under-eye and brow',
          'steps': [
            'Gently press and lift brow',
            'Hold 5 seconds and release',
            'Repeat 10 times'
          ],
          'targetArea': 'Eye Area',
          'duration': '1 minute',
          'benefits': 'Firms eye muscles',
          'videoUrl': 'https://youtube.com/shorts/rDjjtUAio0A?si=YK3-RQ62O8sBTq5N'
        },
        {
          'name': 'Cheek Puff',
          'description': 'Add softness and volume to cheeks',
          'steps': [
            'Fill cheeks with air',
            'Shift air left and right',
            'Hold for 5 seconds each side'
          ],
          'targetArea': 'Cheeks',
          'duration': '2 minutes',
          'benefits': 'Softens sharp angles for diamond shape',
          'videoUrl': 'https://youtube.com/shorts/EJEZCcNUaiQ?si=gbyuf9kk52REJibe'
        },
        {
          'name': 'Forehead Smoother',
          'description': 'Relax forehead tension',
          'steps': [
            'Place palms on forehead',
            'Slide outward with light pressure',
            'Repeat 10 times'
          ],
          'targetArea': 'Forehead',
          'duration': '1 minute',
          'benefits': 'Smooths lines and lifts forehead',
          'videoUrl': 'https://youtube.com/shorts/MVnk3y0a8o0?si=MsPqJDulUb7NSWYq'
        },
        {
          'name': 'Double Chin Reducer',
          'description': 'Tone under-chin area',
          'steps': [
            'Tilt head back slightly',
            'Push lower jaw forward',
            'Hold 10 seconds and repeat'
          ],
          'targetArea': 'Chin and Neck',
          'duration': '2 minutes',
          'benefits': 'Reduces appearance of double chin',
          'videoUrl': 'https://youtube.com/shorts/oABw2D0UriM?si=A74JLLfw3jZIipAn'
        },
        {
          'name': 'Mixed Face Toning',
          'description': 'Quick combo for overall toning',
          'steps': [
            'Perform cheek lift 10x',
            'Do jaw jut 10x',
            'Relax with deep breathing'
          ],
          'targetArea': 'Full Face',
          'duration': '2 minutes',
          'benefits': 'All-round toning routine',
          'videoUrl': 'https://youtube.com/shorts/uqI4qQMc7ZI?si=YwBl-xzXiKGGTFQr'
        },
      ],
      'Oblong': [
        {
          'name': 'Cheek Builder',
          'description': 'Add width to narrow face',
          'steps': [
            'Smile as wide as possible',
            'Place fingers on cheeks',
            'Push cheeks up while smiling',
            'Hold for 15 seconds',
            'Repeat 8 times'
          ],
          'targetArea': 'Cheeks',
          'duration': '3 minutes',
          'benefits': 'Adds width and volume to cheeks',
          'videoUrl': 'https://www.youtube.com/watch?v=W5H9m4mC2t4'
        },
        {
          'name': 'Horizontal Stretch',
          'description': 'Widen facial appearance',
          'steps': [
            'Open mouth in O shape',
            'Stretch corners of mouth outward',
            'Hold for 10 seconds',
            'Relax and repeat',
            'Do 12 repetitions'
          ],
          'targetArea': 'Mouth and Cheeks',
          'duration': '2 minutes',
          'benefits': 'Creates illusion of wider face',
          'videoUrl': 'https://www.youtube.com/watch?v=zHf0D7t8o8o'
        }
      ]
    };

    final defaultLottie = 'https://assets9.lottiefiles.com/packages/lf20_q5pk6p1k.json';
    final list = List<Map<String, dynamic>>.from(allExercises[faceShape] ?? allExercises['Oval']!);
    // Ensure every exercise has a lottieUrl so the detail page can render an animation
    return list
        .map((e) => {
              ...e,
              'lottieUrl': e['lottieUrl'] ?? defaultLottie,
            })
        .toList();
  }

  // Public helper so UI can fetch exercises for a user-selected shape
  static List<Map<String, dynamic>> getExercisesForFaceShape(String shape) {
    final s = (shape.trim().toLowerCase());
    String key;
    if (s.startsWith('rou')) key = 'Round';
    else if (s.startsWith('ova')) key = 'Oval';
    else if (s.startsWith('squ')) key = 'Square';
    else if (s.startsWith('hea')) key = 'Heart';
    else if (s.startsWith('dia')) key = 'Diamond';
    else if (s.startsWith('obl') || s.startsWith('rec') || s.startsWith('long')) key = 'Oblong';
    else key = 'Oval';
    return _getExercisesForFaceShape(key);
  }

  static void dispose() {
    _faceDetector.close();
  }
}