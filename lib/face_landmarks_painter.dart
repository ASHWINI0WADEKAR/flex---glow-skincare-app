import 'package:flutter/material.dart';
import 'dart:math';

/// Custom painter to visualize ML Kit face landmarks on images
class MLKitLandmarksPainter extends CustomPainter {
  final List<Map<String, double>> landmarks;
  final double imageWidth;
  final double imageHeight;
  final Size displaySize;
  final bool showAllLandmarks;
  final bool showKeyPoints;
  final bool showFaceOutline;

  MLKitLandmarksPainter({
    required this.landmarks,
    required this.imageWidth,
    required this.imageHeight,
    required this.displaySize,
    this.showAllLandmarks = true,
    this.showKeyPoints = true,
    this.showFaceOutline = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (landmarks.isEmpty) return;

    // Define paint styles
    final landmarkPaint = Paint()
      ..color = Colors.red.withOpacity(0.8)
      ..strokeWidth = 3
      ..style = PaintingStyle.fill;

    final keyPointPaint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 4
      ..style = PaintingStyle.fill;

    final outlinePaint = Paint()
      ..color = Colors.green.withOpacity(0.7)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw all landmarks as dots
    if (showAllLandmarks) {
      for (int i = 0; i < landmarks.length; i++) {
        final landmark = landmarks[i];
        final x = landmark['x']! * size.width;
        final y = landmark['y']! * size.height;
        
        // Different colors for different landmark types
        Color pointColor = _getMLKitLandmarkColor(landmark['type']?.toInt() ?? 0);
        landmarkPaint.color = pointColor.withOpacity(0.9);
        
        canvas.drawCircle(Offset(x, y), 2.5, landmarkPaint);
      }
    }

    // Draw key points with labels
    if (showKeyPoints) {
      _drawMLKitKeyPoints(canvas, keyPointPaint, size);
    }

    // Draw connecting lines for face outline
    if (showFaceOutline) {
      _drawMLKitFaceOutline(canvas, outlinePaint, size);
    }
  }

  /// Get color for ML Kit landmark types
  Color _getMLKitLandmarkColor(int type) {
    // ML Kit landmark types
    switch (type) {
      case 0: case 1: // Eyes
        return Colors.blue;
      case 2: case 3: case 4: case 5: // Nose
        return Colors.orange;
      case 6: case 7: case 8: case 9: case 10: // Mouth
        return Colors.red;
      case 11: case 12: // Ears
        return Colors.purple;
      case 13: case 14: // Cheeks
        return Colors.pink;
      default:
        if (type >= 100) {
          // Contour points
          return Colors.green;
        }
        return Colors.grey;
    }
  }

  /// Draw key ML Kit points
  void _drawMLKitKeyPoints(Canvas canvas, Paint paint, Size size) {
    // Find landmarks by type (ML Kit landmark indices)
    final keyLandmarks = landmarks.where((landmark) {
      final type = landmark['type']?.toInt() ?? -1;
      return [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14].contains(type);
    }).toList();

    for (final landmark in keyLandmarks) {
      final x = landmark['x']! * size.width;
      final y = landmark['y']! * size.height;
      final type = landmark['type']?.toInt() ?? -1;
      
      paint.color = Colors.yellow;
      canvas.drawCircle(Offset(x, y), 4, paint);
      
      // Draw label
      final textPainter = TextPainter(
        text: TextSpan(
          text: _getMLKitLandmarkName(type),
          style: TextStyle(
            color: Colors.white,
            fontSize: 8,
            fontWeight: FontWeight.bold,
            shadows: [Shadow(color: Colors.black, blurRadius: 2)],
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x + 6, y - 4));
    }
  }

  /// Get ML Kit landmark name
  String _getMLKitLandmarkName(int type) {
    switch (type) {
      case 0: return 'L_EYE';
      case 1: return 'R_EYE';
      case 2: return 'L_EAR';
      case 3: return 'R_EAR';
      case 4: return 'L_CHEEK';
      case 5: return 'R_CHEEK';
      case 6: return 'NOSE_BASE';
      case 7: return 'NOSE_TIP';
      case 8: return 'L_MOUTH';
      case 9: return 'R_MOUTH';
      case 10: return 'B_MOUTH';
      default: return 'P$type';
    }
  }

  /// Draw ML Kit face outline
  void _drawMLKitFaceOutline(Canvas canvas, Paint paint, Size size) {
    // Group landmarks by type for outline drawing
    final contourPoints = landmarks.where((landmark) {
      final type = landmark['type']?.toInt() ?? -1;
      return type >= 100; // Contour points
    }).toList();

    if (contourPoints.length > 3) {
      final path = Path();
      bool firstPoint = true;
      
      for (final point in contourPoints) {
        final x = point['x']! * size.width;
        final y = point['y']! * size.height;
        
        if (firstPoint) {
          path.moveTo(x, y);
          firstPoint = false;
        } else {
          path.lineTo(x, y);
        }
      }
      
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return oldDelegate != this;
  }
}

/// Custom painter for drawing face shape visualization
class FaceShapePainter extends CustomPainter {
  final String faceShape;
  final Color color;

  FaceShapePainter(this.faceShape, {this.color = const Color(0xFF8B5A3C)});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 10;

    switch (faceShape.toLowerCase()) {
      case 'round':
        canvas.drawCircle(center, radius, paint);
        break;
      
      case 'oval':
        final rect = Rect.fromCenter(
          center: center,
          width: radius * 1.2,
          height: radius * 1.6,
        );
        canvas.drawOval(rect, paint);
        break;
      
      case 'square':
        final rect = Rect.fromCenter(
          center: center,
          width: radius * 1.4,
          height: radius * 1.4,
        );
        canvas.drawRect(rect, paint);
        break;
      
      case 'heart':
        final path = Path();
        // Draw heart shape (inverted triangle with curved top)
        path.moveTo(center.dx, center.dy + radius * 0.8);
        path.lineTo(center.dx - radius * 0.8, center.dy - radius * 0.2);
        path.quadraticBezierTo(
          center.dx - radius * 0.6, center.dy - radius * 0.8,
          center.dx, center.dy - radius * 0.6,
        );
        path.quadraticBezierTo(
          center.dx + radius * 0.6, center.dy - radius * 0.8,
          center.dx + radius * 0.8, center.dy - radius * 0.2,
        );
        path.close();
        canvas.drawPath(path, paint);
        break;
      
      case 'diamond':
        final path = Path();
        path.moveTo(center.dx, center.dy - radius);
        path.lineTo(center.dx + radius * 0.7, center.dy);
        path.lineTo(center.dx, center.dy + radius);
        path.lineTo(center.dx - radius * 0.7, center.dy);
        path.close();
        canvas.drawPath(path, paint);
        break;
      
      default:
        // Default to oval
        final rect = Rect.fromCenter(
          center: center,
          width: radius * 1.2,
          height: radius * 1.6,
        );
        canvas.drawOval(rect, paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return oldDelegate != this;
  }
}

/// Widget to display ML Kit face landmarks overlay
class MLKitLandmarksOverlay extends StatelessWidget {
  final List<Map<String, double>> landmarks;
  final double imageWidth;
  final double imageHeight;
  final Widget child;
  final bool showAllLandmarks;
  final bool showKeyPoints;
  final bool showFaceOutline;

  const MLKitLandmarksOverlay({
    Key? key,
    required this.landmarks,
    required this.imageWidth,
    required this.imageHeight,
    required this.child,
    this.showAllLandmarks = true,
    this.showKeyPoints = true,
    this.showFaceOutline = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (landmarks.isNotEmpty)
          Positioned.fill(
            child: CustomPaint(
              painter: MLKitLandmarksPainter(
                landmarks: landmarks,
                imageWidth: imageWidth,
                imageHeight: imageHeight,
                displaySize: Size(imageWidth, imageHeight),
                showAllLandmarks: showAllLandmarks,
                showKeyPoints: showKeyPoints,
                showFaceOutline: showFaceOutline,
              ),
            ),
          ),
      ],
    );
  }
}