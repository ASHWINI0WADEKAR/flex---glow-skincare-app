import 'package:flutter/material.dart';

/// Widget that shows visual guide for all face shapes
class FaceShapeGuideWidget extends StatelessWidget {
  final String? detectedShape;
  final VoidCallback? onShapeConfirmed;
  final Function(String)? onShapeSelected;

  const FaceShapeGuideWidget({
    Key? key,
    this.detectedShape,
    this.onShapeConfirmed,
    this.onShapeSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(Icons.face, color: Color(0xFF8B5A3C), size: 24),
              const SizedBox(width: 12),
              Text(
                "Face Shape Guide",
                style: TextStyle(
                  color: Color(0xFF6F4E37),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          
          if (detectedShape != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color(0xFF8B5A3C).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFF8B5A3C)),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Color(0xFF8B5A3C)),
                  const SizedBox(width: 8),
                  Text(
                    'Detected: $detectedShape',
                    style: TextStyle(
                      color: Color(0xFF6F4E37),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
          
          const SizedBox(height: 20),
          
          // Face shapes grid
          GridView.count(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.8,
            children: [
              _buildShapeCard('Rectangle', 'RECTANGLE'),
              _buildShapeCard('Heart', 'HEART'),
              _buildShapeCard('Diamond', 'DIAMOND'),
              _buildShapeCard('Oval', 'OVAL'),
              _buildShapeCard('Square', 'SQUARE'),
              _buildShapeCard('Round', 'ROUND'),
            ],
          ),
          
          if (detectedShape != null) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      if (onShapeSelected != null) {
                        _showShapeSelection(context);
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Color(0xFF8B5A3C),
                      side: BorderSide(color: Color(0xFF8B5A3C)),
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text('Choose Different'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onShapeConfirmed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF8B5A3C),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text('Confirm $detectedShape'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildShapeCard(String shapeName, String shapeType) {
    final isDetected = detectedShape?.toLowerCase() == shapeName.toLowerCase();
    
    return GestureDetector(
      onTap: () {
        if (onShapeSelected != null) {
          onShapeSelected!(shapeName);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDetected ? Color(0xFF8B5A3C).withOpacity(0.1) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDetected ? Color(0xFF8B5A3C) : Colors.grey.shade300,
            width: isDetected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Face shape illustration
            Container(
              width: 60,
              height: 60,
              child: CustomPaint(
                painter: FaceShapeIllustrationPainter(
                  shapeType,
                  color: isDetected ? Color(0xFF8B5A3C) : Colors.grey.shade600,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              shapeName.toUpperCase(),
              style: TextStyle(
                color: isDetected ? Color(0xFF6F4E37) : Colors.grey.shade700,
                fontSize: 12,
                fontWeight: isDetected ? FontWeight.bold : FontWeight.w600,
              ),
            ),
            if (isDetected) ...[
              const SizedBox(height: 4),
              Icon(
                Icons.check_circle,
                color: Color(0xFF8B5A3C),
                size: 16,
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showShapeSelection(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Select Your Face Shape',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6F4E37),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: ['Oval', 'Round', 'Square', 'Heart', 'Diamond', 'Rectangle']
                  .map((shape) => GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          if (onShapeSelected != null) {
                            onShapeSelected!(shape);
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Color(0xFF8B5A3C).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Color(0xFF8B5A3C)),
                          ),
                          child: Text(
                            shape,
                            style: TextStyle(
                              color: Color(0xFF6F4E37),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

/// Custom painter for face shape illustrations
class FaceShapeIllustrationPainter extends CustomPainter {
  final String shapeType;
  final Color color;

  FaceShapeIllustrationPainter(this.shapeType, {this.color = Colors.grey});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 5;

    switch (shapeType.toUpperCase()) {
      case 'ROUND':
        canvas.drawCircle(center, radius * 0.8, paint);
        break;
        
      case 'OVAL':
        final rect = Rect.fromCenter(
          center: center,
          width: radius * 1.2,
          height: radius * 1.6,
        );
        canvas.drawOval(rect, paint);
        break;
        
      case 'SQUARE':
      case 'RECTANGLE':
        final rect = Rect.fromCenter(
          center: center,
          width: radius * 1.4,
          height: radius * 1.4,
        );
        canvas.drawRect(rect, paint);
        break;
        
      case 'HEART':
        final path = Path();
        // Draw heart shape (inverted triangle with curved top)
        path.moveTo(center.dx, center.dy + radius * 0.6);
        path.lineTo(center.dx - radius * 0.6, center.dy - radius * 0.2);
        path.quadraticBezierTo(
          center.dx - radius * 0.4, center.dy - radius * 0.6,
          center.dx, center.dy - radius * 0.4,
        );
        path.quadraticBezierTo(
          center.dx + radius * 0.4, center.dy - radius * 0.6,
          center.dx + radius * 0.6, center.dy - radius * 0.2,
        );
        path.close();
        canvas.drawPath(path, paint);
        break;
        
      case 'DIAMOND':
        final path = Path();
        path.moveTo(center.dx, center.dy - radius * 0.8);
        path.lineTo(center.dx + radius * 0.6, center.dy);
        path.lineTo(center.dx, center.dy + radius * 0.8);
        path.lineTo(center.dx - radius * 0.6, center.dy);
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

    // Draw basic facial features
    final featurePaint = Paint()
      ..color = color.withOpacity(0.6)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Eyes
    canvas.drawCircle(Offset(center.dx - radius * 0.3, center.dy - radius * 0.2), 3, featurePaint);
    canvas.drawCircle(Offset(center.dx + radius * 0.3, center.dy - radius * 0.2), 3, featurePaint);
    
    // Nose
    canvas.drawLine(
      Offset(center.dx, center.dy - radius * 0.1),
      Offset(center.dx, center.dy + radius * 0.1),
      featurePaint,
    );
    
    // Mouth
    final mouthPath = Path();
    mouthPath.moveTo(center.dx - radius * 0.2, center.dy + radius * 0.3);
    mouthPath.quadraticBezierTo(
      center.dx, center.dy + radius * 0.4,
      center.dx + radius * 0.2, center.dy + radius * 0.3,
    );
    canvas.drawPath(mouthPath, featurePaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return oldDelegate != this;
  }
}

/// Dialog to show shape confirmation with visual guide
class FaceShapeConfirmationDialog extends StatelessWidget {
  final String detectedShape;
  final double confidence;
  final VoidCallback onConfirm;
  final Function(String) onChangeShape;

  const FaceShapeConfirmationDialog({
    Key? key,
    required this.detectedShape,
    required this.confidence,
    required this.onConfirm,
    required this.onChangeShape,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.face,
              size: 48,
              color: Color(0xFF8B5A3C),
            ),
            const SizedBox(height: 16),
            Text(
              'Face Shape Detected',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6F4E37),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFF8B5A3C).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    child: CustomPaint(
                      painter: FaceShapeIllustrationPainter(
                        detectedShape.toUpperCase(),
                        color: Color(0xFF8B5A3C),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    detectedShape.toUpperCase(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6F4E37),
                    ),
                  ),
                  Text(
                    '${(confidence * 100).toStringAsFixed(1)}% confidence',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF8B5A3C),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Does this look correct?',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF6F4E37),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _showShapeSelection(context);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Color(0xFF8B5A3C),
                      side: BorderSide(color: Color(0xFF8B5A3C)),
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text('Choose Different'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onConfirm();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF8B5A3C),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text('Yes, Correct'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showShapeSelection(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Select Your Face Shape',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6F4E37),
              ),
            ),
            const SizedBox(height: 20),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.8,
              children: ['Oval', 'Round', 'Square', 'Heart', 'Diamond']
                  .map((shape) => GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          onChangeShape(shape);
                        },
                        child: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Color(0xFF8B5A3C).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Color(0xFF8B5A3C)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                child: CustomPaint(
                                  painter: FaceShapeIllustrationPainter(
                                    shape.toUpperCase(),
                                    color: Color(0xFF8B5A3C),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                shape,
                                style: TextStyle(
                                  color: Color(0xFF6F4E37),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}