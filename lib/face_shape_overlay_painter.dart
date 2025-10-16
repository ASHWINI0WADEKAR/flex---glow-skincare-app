import 'package:flutter/material.dart';
import 'dart:math';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

/// Custom painter that draws geometric face shape lines on photos
class FaceShapeOverlayPainter extends CustomPainter {
  final Face face;
  final String detectedShape;
  final Size imageSize;
  final bool showShapeLines;

  FaceShapeOverlayPainter({
    required this.face,
    required this.detectedShape,
    required this.imageSize,
    this.showShapeLines = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (!showShapeLines) return;

    // Make lines more visible with brighter colors and thicker strokes
    final paint = Paint()
      ..color = Colors.cyan // Bright cyan for visibility
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    final shadowPaint = Paint()
      ..color = Colors.black87
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;

    // Add a debug rectangle to confirm painting is working
    final debugPaint = Paint()
      ..color = Colors.red
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    // Draw debug border around the entire canvas
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), debugPaint);

    // Use the actual canvas size for scaling
    final landmarks = face.landmarks;
    final boundingBox = face.boundingBox;

    // Draw geometric lines based on detected face shape
    switch (detectedShape.toLowerCase()) {
      case 'oval':
        _drawOvalShapeLines(canvas, paint, shadowPaint, landmarks, boundingBox, size);
        break;
      case 'round':
        _drawRoundShapeLines(canvas, paint, shadowPaint, landmarks, boundingBox, size);
        break;
      case 'square':
        _drawSquareShapeLines(canvas, paint, shadowPaint, landmarks, boundingBox, size);
        break;
      case 'heart':
        _drawHeartShapeLines(canvas, paint, shadowPaint, landmarks, boundingBox, size);
        break;
      case 'diamond':
        _drawDiamondShapeLines(canvas, paint, shadowPaint, landmarks, boundingBox, size);
        break;
      default:
        _drawDefaultShapeLines(canvas, paint, shadowPaint, landmarks, boundingBox, size);
    }
  }

  /// Draw oval shape analysis lines
  void _drawOvalShapeLines(Canvas canvas, Paint paint, Paint shadowPaint, 
      Map<FaceLandmarkType, FaceLandmark?> landmarks, Rect boundingBox, Size canvasSize) {
    
    // Use bounding box coordinates directly
    final centerX = boundingBox.center.dx;
    final centerY = boundingBox.center.dy;
    final faceWidth = boundingBox.width;
    final faceHeight = boundingBox.height;
    
    // Draw oval outline that matches face
    final ovalRect = Rect.fromCenter(
      center: Offset(centerX, centerY),
      width: faceWidth * 0.9,
      height: faceHeight * 1.1,
    );
    
    // Draw shadow first, then main line
    canvas.drawOval(ovalRect, shadowPaint);
    canvas.drawOval(ovalRect, paint);
    
    // Draw measurement lines
    _drawMeasurementLines(canvas, paint, shadowPaint, ovalRect.center, faceWidth, faceHeight);
    
    // Add text label for debugging
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'OVAL DETECTED',
        style: TextStyle(
          color: Colors.yellow,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(centerX - textPainter.width / 2, centerY + faceHeight * 0.6));
  }

  /// Draw round shape analysis lines
  void _drawRoundShapeLines(Canvas canvas, Paint paint, Paint shadowPaint,
      Map<FaceLandmarkType, FaceLandmark?> landmarks, Rect boundingBox, Size canvasSize) {
    
    final centerX = boundingBox.center.dx;
    final centerY = boundingBox.center.dy;
    final radius = min(boundingBox.width, boundingBox.height) * 0.45;
    
    // Draw circular outline
    final center = Offset(centerX, centerY);
    canvas.drawCircle(center, radius, shadowPaint);
    canvas.drawCircle(center, radius, paint);
    
    // Draw diameter lines
    _drawCircleMeasurementLines(canvas, paint, shadowPaint, center, radius);
  }

  /// Draw square shape analysis lines
  void _drawSquareShapeLines(Canvas canvas, Paint paint, Paint shadowPaint,
      Map<FaceLandmarkType, FaceLandmark?> landmarks, Rect boundingBox, Size canvasSize) {
    
    final centerX = boundingBox.center.dx;
    final centerY = boundingBox.center.dy;
    final squareSize = max(boundingBox.width, boundingBox.height) * 0.8;
    
    // Draw square outline
    final squareRect = Rect.fromCenter(
      center: Offset(centerX, centerY),
      width: squareSize,
      height: squareSize,
    );
    
    canvas.drawRect(squareRect, shadowPaint);
    canvas.drawRect(squareRect, paint);
    
    // Draw corner to corner lines to show square properties
    _drawSquareMeasurementLines(canvas, paint, shadowPaint, squareRect);
  }

  /// Draw heart shape analysis lines
  void _drawHeartShapeLines(Canvas canvas, Paint paint, Paint shadowPaint,
      Map<FaceLandmarkType, FaceLandmark?> landmarks, Rect boundingBox, Size canvasSize) {
    
    final centerX = boundingBox.center.dx;
    final foreheadWidth = boundingBox.width * 0.8;
    final topY = boundingBox.top;
    final chinY = boundingBox.bottom;
    
    // Draw heart shape outline
    final path = Path();
    
    // Wide forehead
    path.moveTo(centerX - foreheadWidth / 2, topY);
    path.lineTo(centerX + foreheadWidth / 2, topY);
    
    // Tapering to narrow chin
    path.lineTo(centerX + foreheadWidth * 0.2, (topY + chinY) / 2);
    path.lineTo(centerX, chinY); // Pointed chin
    path.lineTo(centerX - foreheadWidth * 0.2, (topY + chinY) / 2);
    path.close();
    
    canvas.drawPath(path, shadowPaint);
    canvas.drawPath(path, paint);
    
    // Draw measurement lines for heart shape
    _drawHeartMeasurementLines(canvas, paint, shadowPaint, centerX, topY, chinY, foreheadWidth);
  }

  /// Draw diamond shape analysis lines
  void _drawDiamondShapeLines(Canvas canvas, Paint paint, Paint shadowPaint,
      Map<FaceLandmarkType, FaceLandmark?> landmarks, Rect boundingBox, Size canvasSize) {
    
    final centerX = boundingBox.center.dx;
    final centerY = boundingBox.center.dy;
    final cheekWidth = boundingBox.width * 0.9;
    final faceHeight = boundingBox.height;
    
    // Draw diamond shape
    final path = Path();
    path.moveTo(centerX, boundingBox.top); // Top
    path.lineTo(centerX + cheekWidth * 0.5, centerY); // Right (widest)
    path.lineTo(centerX, boundingBox.bottom); // Bottom
    path.lineTo(centerX - cheekWidth * 0.5, centerY); // Left (widest)
    path.close();
    
    canvas.drawPath(path, shadowPaint);
    canvas.drawPath(path, paint);
    
    // Draw measurement lines for diamond
    _drawDiamondMeasurementLines(canvas, paint, shadowPaint, centerX, centerY, cheekWidth, faceHeight);
  }

  /// Draw default shape analysis lines
  void _drawDefaultShapeLines(Canvas canvas, Paint paint, Paint shadowPaint,
      Map<FaceLandmarkType, FaceLandmark?> landmarks, Rect boundingBox, Size canvasSize) {
    // Fallback to basic face outline
    canvas.drawRect(boundingBox, shadowPaint);
    canvas.drawRect(boundingBox, paint);
  }

  /// Draw measurement lines for oval faces
  void _drawMeasurementLines(Canvas canvas, Paint paint, Paint shadowPaint, 
      Offset center, double width, double height) {
    // Vertical line (length)
    canvas.drawLine(
      Offset(center.dx, center.dy - height * 0.45),
      Offset(center.dx, center.dy + height * 0.45),
      shadowPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - height * 0.45),
      Offset(center.dx, center.dy + height * 0.45),
      paint,
    );
    
    // Horizontal line (width)
    canvas.drawLine(
      Offset(center.dx - width * 0.42, center.dy),
      Offset(center.dx + width * 0.42, center.dy),
      shadowPaint,
    );
    canvas.drawLine(
      Offset(center.dx - width * 0.42, center.dy),
      Offset(center.dx + width * 0.42, center.dy),
      paint,
    );
  }

  /// Draw measurement lines for circular faces
  void _drawCircleMeasurementLines(Canvas canvas, Paint paint, Paint shadowPaint,
      Offset center, double radius) {
    // Horizontal diameter
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      shadowPaint,
    );
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      paint,
    );
    
    // Vertical diameter
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      shadowPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      paint,
    );
  }

  /// Draw measurement lines for square faces
  void _drawSquareMeasurementLines(Canvas canvas, Paint paint, Paint shadowPaint, Rect rect) {
    // Diagonal lines to emphasize square properties
    canvas.drawLine(rect.topLeft, rect.bottomRight, shadowPaint);
    canvas.drawLine(rect.topLeft, rect.bottomRight, paint);
    
    canvas.drawLine(rect.topRight, rect.bottomLeft, shadowPaint);
    canvas.drawLine(rect.topRight, rect.bottomLeft, paint);
  }

  /// Draw measurement lines for heart faces
  void _drawHeartMeasurementLines(Canvas canvas, Paint paint, Paint shadowPaint,
      double centerX, double topY, double chinY, double foreheadWidth) {
    // Forehead width line
    canvas.drawLine(
      Offset(centerX - foreheadWidth / 2, topY),
      Offset(centerX + foreheadWidth / 2, topY),
      shadowPaint,
    );
    canvas.drawLine(
      Offset(centerX - foreheadWidth / 2, topY),
      Offset(centerX + foreheadWidth / 2, topY),
      paint,
    );
    
    // Center line to show tapering
    canvas.drawLine(
      Offset(centerX, topY),
      Offset(centerX, chinY),
      shadowPaint,
    );
    canvas.drawLine(
      Offset(centerX, topY),
      Offset(centerX, chinY),
      paint,
    );
  }

  /// Draw measurement lines for diamond faces
  void _drawDiamondMeasurementLines(Canvas canvas, Paint paint, Paint shadowPaint,
      double centerX, double centerY, double cheekWidth, double faceHeight) {
    // Widest point (cheekbones)
    canvas.drawLine(
      Offset(centerX - cheekWidth * 0.5, centerY),
      Offset(centerX + cheekWidth * 0.5, centerY),
      shadowPaint,
    );
    canvas.drawLine(
      Offset(centerX - cheekWidth * 0.5, centerY),
      Offset(centerX + cheekWidth * 0.5, centerY),
      paint,
    );
    
    // Vertical center line
    canvas.drawLine(
      Offset(centerX, centerY - faceHeight * 0.4),
      Offset(centerX, centerY + faceHeight * 0.4),
      shadowPaint,
    );
    canvas.drawLine(
      Offset(centerX, centerY - faceHeight * 0.4),
      Offset(centerX, centerY + faceHeight * 0.4),
      paint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return oldDelegate != this;
  }
}

/// Widget that overlays face shape analysis lines on an image
class FaceShapeAnalysisOverlay extends StatelessWidget {
  final Face face;
  final String detectedShape;
  final Widget child;
  final bool showAnalysisLines;

  const FaceShapeAnalysisOverlay({
    Key? key,
    required this.face,
    required this.detectedShape,
    required this.child,
    this.showAnalysisLines = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (showAnalysisLines)
          Positioned.fill(
            child: CustomPaint(
              painter: FaceShapeOverlayPainter(
                face: face,
                detectedShape: detectedShape,
                imageSize: Size(400, 400),
                showShapeLines: showAnalysisLines,
              ),
            ),
          ),
        // Debug overlay to verify it's working
        if (showAnalysisLines)
          Positioned(
            top: 10,
            left: 10,
            child: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Shape: ${detectedShape.toUpperCase()}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}