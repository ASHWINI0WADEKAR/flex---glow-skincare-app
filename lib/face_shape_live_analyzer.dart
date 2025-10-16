import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'face_yoga_service.dart';

class FaceShapeLiveAnalyzerPage extends StatefulWidget {
  const FaceShapeLiveAnalyzerPage({super.key});

  @override
  State<FaceShapeLiveAnalyzerPage> createState() => _FaceShapeLiveAnalyzerPageState();
}

class _FaceShapeLiveAnalyzerPageState extends State<FaceShapeLiveAnalyzerPage> {
  CameraController? _controller;
  Future<void>? _initFuture;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _initFuture = _initCamera();
  }

  Future<void> _initCamera() async {
    final cams = await availableCameras();
    // Prefer front camera
    final front = cams.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cams.first,
    );
    _controller = CameraController(front, ResolutionPreset.medium, enableAudio: false);
    await _controller!.initialize();
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _captureAndAnalyze() async {
    if (_controller == null || !_controller!.value.isInitialized || _isBusy) return;
    try {
      setState(() => _isBusy = true);
      final file = await _controller!.takePicture();
      final res = await FaceYogaService.analyzeFaceShape(File(file.path));
      if (!mounted) return;
      Navigator.pop(context, res);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Capture failed: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder(
          future: _initFuture,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (_controller == null || !_controller!.value.isInitialized) {
              return const Center(child: Text('Camera not available'));
            }
            return Stack(
              children: [
                Positioned.fill(child: CameraPreview(_controller!)),
                // Overlay guide
                Positioned.fill(child: CustomPaint(painter: _GuideOverlayPainter())),
                // Top bar
                Positioned(
                  top: 12,
                  left: 12,
                  child: IconButton(
                    style: IconButton.styleFrom(backgroundColor: Colors.black26),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                // Capture button
                Positioned(
                  bottom: 28,
                  left: 0,
                  right: 0,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black45,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Align your face within the guide and tap Capture',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: _isBusy ? null : _captureAndAnalyze,
                        icon: _isBusy
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.camera_alt),
                        label: Text(_isBusy ? 'Analyzing...' : 'Capture'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8B5A3C),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GuideOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white70
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw a simple face shape guide: horizontal width line and diamond
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h * 0.42;
    final halfWidth = w * 0.32;
    final top = Offset(cx, cy - halfWidth * 1.1);
    final bottom = Offset(cx, cy + halfWidth * 1.3);
    final left = Offset(cx - halfWidth, cy);
    final right = Offset(cx + halfWidth, cy);

    final path = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(right.dx, right.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(left.dx, left.dy)
      ..close();

    canvas.drawPath(path, paint);
    canvas.drawLine(Offset(left.dx, left.dy), Offset(right.dx, right.dy), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
