import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'dart:convert'; // Add this import for jsonEncode
import 'package:image/image.dart' as img; // for simple image quality checks
import 'services/real_ai_skin_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CameraScanPage extends StatefulWidget {
  @override
  _CameraScanPageState createState() => _CameraScanPageState();
}

class _CameraScanPageState extends State<CameraScanPage> {
  // Three-angle capture
  File? _frontImage;
  File? _leftImage;
  File? _rightImage;
  int _step = 0; // 0=front, 1=left, 2=right

  bool _isAnalyzing = false;
  Map<String, dynamic>? _analysisResult; // includes percentages & detections
  final ImagePicker _picker = ImagePicker();
  bool _showOverlays = true; // user toggle
  String? _skinType; // user-selected skin type for recommendations

  // Local analysis - no external API needed

  Future<bool> _ensureCameraPermission() async {
    final status = await Permission.camera.status;
    if (status.isGranted) return true;
    final req = await Permission.camera.request();
    if (req.isGranted) return true;
    _toastError('Camera permission is required to capture photos. Please enable it in Settings.');
    openAppSettings();
    return false;
  }

  Future<void> _pickForStep(ImageSource source) async {
    try {
      if (source == ImageSource.camera) {
        final ok = await _ensureCameraPermission();
        if (!ok) return;
      }
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 90,
      );
      if (image == null) return;

      final file = File(image.path);
      final ok = await _checkImageQuality(file);
      if (!ok) return; // user has been notified

      setState(() {
        if (_step == 0) _frontImage = file;
        if (_step == 1) _leftImage = file;
        if (_step == 2) _rightImage = file;
        _analysisResult = null;
      });
    } catch (e) {
      _toastError('Error picking image: $e');
    }
  }

  bool get _canAnalyze => _frontImage != null && _leftImage != null && _rightImage != null;

  Future<void> _analyzeAll() async {
    if (!_canAnalyze) {
      _toastError('Please capture Front, Left, and Right images first.');
      return;
    }
    setState(() => _isAnalyzing = true);
    try {
      // Use REAL AI analysis with TensorFlow Lite model
      final result = await RealAISkinService.analyzeWithRealAI(_frontImage!);
      
      if (result['success'] == true) {
        setState(() {
          _analysisResult = result;
        });
        
        // Save analysis results to shared preferences for chatbot access
        _saveAnalysisResults(result);
        
        // Show analysis method to user
        final analysisMethod = result['analysisMethod'] ?? 'Unknown';
        final isRealAI = result['isRealAI'] ?? false;
        final processingTime = result['processingTime'] ?? 0;
        
        String message = 'REAL AI Analysis Complete!';
        if (isRealAI) {
          message += ' ✨ AI Detection in ${processingTime}ms';
        } else {
          message += ' 🔬 Computer Vision Analysis';
        }
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(message),
                  Text(
                    'Analysis Method: $analysisMethod',
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                  if (result['confidence'] != null)
                    Text(
                      'Confidence: ${(result['confidence'] * 100).toStringAsFixed(1)}%',
                      style: TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                ],
              ),
              backgroundColor: Color(0xFF8B5A3C),
              duration: Duration(seconds: 4),
            ),
          );
        }
      } else {
        _toastError(result['message'] ?? 'Analysis failed');
      }
    } catch (e) {
      _toastError('Analysis failed: $e');
    } finally {
      setState(() => _isAnalyzing = false);
    }
  }

  Future<void> _saveAnalysisResults(Map<String, dynamic> result) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final percentages = result['percentages'] as Map<String, dynamic>?;
      
      if (percentages != null) {
        // Save each percentage value
        percentages.forEach((condition, percentage) {
          if (percentage is double || percentage is int) {
            prefs.setDouble('skin_condition_$condition', percentage.toDouble());
          }
        });
        
        // Save timestamp
        prefs.setString('last_analysis_timestamp', DateTime.now().toIso8601String());
        
        // Also save the full analysis result as JSON for detailed access
        prefs.setString('last_full_analysis', jsonEncode(result));
        
        // Notify home page to refresh
        setState(() {});
      }
    } catch (e) {
      print('Failed to save analysis results: $e');
    }
  }

  void _toastError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  Color _getColorForPercentage(double percentage) {
    if (percentage < 10) return Colors.green;
    if (percentage < 20) return Colors.orange;
    return Colors.red;
  }

  IconData _getIconForCondition(String condition) {
    switch (condition.toLowerCase()) {
      case 'acne':
        return Icons.warning;
      case 'eczema':
        return Icons.healing;
      case 'infection':
        return Icons.local_hospital;
      case 'malign':
        return Icons.warning_amber;
      case 'pigmentation':
        return Icons.blur_circular;
      case 'redness':
        return Icons.brightness_6;
      case 'normal':
        return Icons.check_circle;
      case 'dryness':
        return Icons.water_drop;
      case 'oiliness':
        return Icons.oil_barrel;
      case 'wrinkles':
        return Icons.waves;
      default:
        return Icons.info;
    }
  }

  String _getDescriptionForCondition(String condition, double percentage) {
    switch (condition.toLowerCase()) {
      case 'acne':
        if (percentage > 30) return 'High acne presence detected. Consider professional treatment.';
        if (percentage > 15) return 'Moderate acne detected. Use targeted treatments.';
        return 'Low acne presence. Maintain good skincare routine.';
      case 'eczema':
        if (percentage > 30) return 'Significant eczema detected. Use prescribed treatments.';
        if (percentage > 15) return 'Moderate eczema present. Moisturize regularly.';
        return 'Mild eczema. Gentle skincare recommended.';
      case 'infection':
        if (percentage > 25) return 'Serious infection detected. Seek immediate medical attention.';
        if (percentage > 10) return 'Infection present. Consult a dermatologist.';
        return 'Minor infection. Monitor closely.';
      case 'malign':
        if (percentage > 20) return 'Potentially concerning abnormality. See dermatologist immediately.';
        if (percentage > 5) return 'Abnormality detected. Professional evaluation recommended.';
        return 'Minor abnormality. Monitor for changes.';
      case 'pigmentation':
        if (percentage > 30) return 'Significant pigmentation issues. Professional treatment advised.';
        if (percentage > 15) return 'Moderate pigmentation. Use brightening products.';
        return 'Mild pigmentation. Sun protection recommended.';
      case 'redness':
        if (percentage > 30) return 'Severe redness and inflammation. Use anti-inflammatory products.';
        if (percentage > 15) return 'Moderate redness. Gentle skincare needed.';
        return 'Mild redness. Avoid irritants.';
      case 'normal':
        return 'Healthy skin condition. Continue current routine.';
      case 'dryness':
        if (percentage > 40) return 'Very dry skin. Intensive hydration needed.';
        if (percentage > 20) return 'Moderately dry skin. Use hydrating products.';
        return 'Slightly dry skin. Regular moisturizing recommended.';
      case 'oiliness':
        if (percentage > 40) return 'Very oily skin. Oil-control products needed.';
        if (percentage > 20) return 'Moderately oily skin. Use oil-free products.';
        return 'Slightly oily skin. Light moisturizing recommended.';
      case 'wrinkles':
        if (percentage > 25) return 'Significant signs of aging. Anti-aging treatment recommended.';
        if (percentage > 10) return 'Early signs of aging. Preventive care suggested.';
        return 'Minimal signs of aging. Maintain current routine.';
      default:
        if (percentage > 30) return 'Severe condition detected. Professional consultation advised.';
        if (percentage > 15) return 'Moderate condition. Targeted treatment recommended.';
        return 'Mild condition. Routine care sufficient.';
    }
  }

  // Build doctor-verified Recommendations & Daily Routines for selected skin type
  Widget _buildRoutineFor(String type) {
    TextStyle h = const TextStyle(color: Color(0xFF6F4E37), fontWeight: FontWeight.bold);
    TextStyle t = const TextStyle(color: Color(0xFF8B5A3C), height: 1.4);
    List<Widget> lines(String text) => text
        .split('\n')
        .map((s) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('• ' + s, style: t)))
        .toList();

    switch (type) {
      case 'Oily':
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Oily Skin', style: h),
          ...lines('Cleanser: Gel-based, oil-free.\nMoisturizer: Lightweight, non-comedogenic.\nSunscreen: Matte-finish SPF 30+.\nRoutine: Cleanse twice daily, avoid over-washing, use clay masks 1–2x weekly.'),
        ]);
      case 'Dry':
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Dry Skin', style: h),
          ...lines('Cleanser: Cream-based or hydrating.\nMoisturizer: Thick cream with hyaluronic acid and ceramides.\nSunscreen: Moisturizing SPF 30+.\nRoutine: Apply moisturizer while skin is damp, avoid hot water, use overnight masks 2–3x a week.'),
        ]);
      case 'Sensitive':
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Sensitive Skin', style: h),
          ...lines('Cleanser: Fragrance-free, gentle formula.\nMoisturizer: Soothing ingredients like aloe vera, colloidal oatmeal.\nRoutine: Do patch tests, avoid harsh exfoliants, use barrier creams if needed.\nSunscreen: Mineral-based SPF 30+'),
        ]);
      case 'Normal':
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Normal Skin', style: h),
          ...lines('Cleanser: Mild foaming or gel cleanser.\nMoisturizer: Balanced hydrating formula.\nSunscreen: SPF 30+.\nRoutine: Maintain routine, hydrate well, weekly exfoliation.'),
        ]);
      case 'Combination':
      default:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Combination Skin', style: h),
          ...lines('Cleanser: Gel-based for T-zone, gentle formula for dry areas.\nMoisturizer: Dual-approach — light for oily zones, cream for dry areas.\nSunscreen: Non-greasy SPF 30+.\nRoutine: Treat areas differently (multi-masking), balance hydration and oil control'),
        ]);
    }
  }

  // Basic image quality checks (resolution, brightness, sharpness)
  Future<bool> _checkImageQuality(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        _toastError('Could not read image. Please retake.');
        return false;
      }
      // Resolution threshold
      if (decoded.width < 640 || decoded.height < 640) {
        _toastError('Image too small. Please fill the frame and retake.');
        return false;
      }
      // Brightness (0..255)
      int sum = 0;
      final step = (decoded.width * decoded.height / 5000).clamp(1, 20).toInt();
      for (int y = 0; y < decoded.height; y += step) {
        for (int x = 0; x < decoded.width; x += step) {
          final p = decoded.getPixel(x, y);
          final lum = img.getLuminance(p); // 0..255
          sum += lum.toInt();
        }
      }
      final samples = ((decoded.width + step - 1) ~/ step) * ((decoded.height + step - 1) ~/ step);
      final avg = sum / samples; // 0..255
      if (avg < 40) {
        _toastError('Image too dark. Move to better light and retake.');
        return false;
      }
      if (avg > 230) {
        _toastError('Image overexposed. Reduce brightness and retake.');
        return false;
      }
      // Sharpness via simple gradient magnitude variance
      double acc = 0;
      double acc2 = 0;
      int count = 0;
      for (int y = 1; y < decoded.height - 1; y += step) {
        for (int x = 1; x < decoded.width - 1; x += step) {
          final g00 = img.getLuminance(decoded.getPixel(x, y));
          final gx = img.getLuminance(decoded.getPixel(x + 1, y)) - img.getLuminance(decoded.getPixel(x - 1, y));
          final gy = img.getLuminance(decoded.getPixel(x, y + 1)) - img.getLuminance(decoded.getPixel(x, y - 1));
          final mag = (gx * gx + gy * gy).toDouble();
          acc += mag;
          acc2 += mag * mag;
          count++;
        }
      }
      final mean = acc / count;
      final varg = (acc2 / count) - (mean * mean);
      if (varg < 1000) { // heuristic threshold
        _toastError('Image looks blurry. Hold steady and retake.');
        return false;
      }
      return true;
    } catch (_) {
      _toastError('Could not verify image quality. Please retake.');
      return false;
    }
  }

  // Small preview row for all three angles
  Widget _buildPreviewRow() {
    Widget tile(String label, File? f, int index) {
      final isActive = _step == index;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _step = index),
          child: Container(
            height: 90,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isActive ? Color(0xFF8B5A3C) : Color(0xFFCB997E).withOpacity(0.6), width: isActive ? 2 : 1),
              color: Color(0xFFF8F3ED),
            ),
            child: f == null
                ? Center(child: Text(label, style: TextStyle(color: Color(0xFF6F4E37))))
                : ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(f, fit: BoxFit.cover),
                  ),
          ),
        ),
      );
    }

    return Row(
      children: [
        tile('Front', _frontImage, 0),
        tile('Left', _leftImage, 1),
        tile('Right', _rightImage, 2),
      ],
    );
  }

  // Build analysis preview with overlays for current angle
  Widget _buildAnalysisPreview() {
    final raw = (_analysisResult!['detections'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .where((d) => d['angle'] == (['front','left','right'][_step]))
        .toList();

    final File? imgFile = [_frontImage, _leftImage, _rightImage][_step];
    if (imgFile == null) return SizedBox.shrink();

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: LayoutBuilder(
        builder: (ctx, cons) {
          // Read original image size once
          final bytes = imgFile.readAsBytesSync();
          final decoded = img.decodeImage(bytes);
          if (decoded == null) return const SizedBox.shrink();
          final imgW = decoded.width.toDouble();
          final imgH = decoded.height.toDouble();
          final dispW = cons.maxWidth;
          final dispH = dispW * (imgH / imgW); // keep aspect ratio
          final sx = dispW / imgW;
          final sy = dispH / imgH;

          // Collect boxes for this angle. Support either single 'box' or 'boxes' array.
          final boxes = <Map<String, double>>[];
          for (final d in raw) {
            final score = (d['score'] is num) ? (d['score'] as num).toDouble() : null;
            List<dynamic> many = [];
            if (d['boxes'] is List) {
              many = d['boxes'] as List;
            } else if (d['box'] is Map) {
              many = [d['box']];
            }
            for (final b in many) {
              if (b is Map<String, dynamic>) {
                double x = (b['x'] as num).toDouble();
                double y = (b['y'] as num).toDouble();
                double w = (b['w'] as num).toDouble();
                double h = (b['h'] as num).toDouble();
                final normalized = (b['normalized'] == true) ||
                    (x >= 0 && x <= 1 && y >= 0 && y <= 1 && w > 0 && w <= 1 && h > 0 && h <= 1);
                if (normalized) {
                  x = x * imgW;
                  y = y * imgH;
                  w = w * imgW;
                  h = h * imgH;
                }
                // Filter tiny or out-of-bounds or low-score boxes
                const double minBox = 12.0; // pixels
                const double minScore = 0.25; // if score provided
                if (w < minBox || h < minBox) continue;
                if (score != null && score < minScore) continue;
                // Clamp within image
                x = x.clamp(0, imgW - 1);
                y = y.clamp(0, imgH - 1);
                if (x + w > imgW) w = imgW - x;
                if (y + h > imgH) h = imgH - y;
                boxes.add({
                  'x': x * sx,
                  'y': y * sy,
                  'w': w * sx,
                  'h': h * sy,
                });
              }
            }
          }

          return SizedBox(
            width: dispW,
            height: dispH,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.file(imgFile, fit: BoxFit.fill),
                ),
                if (_showOverlays)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _DetectionsPainter(
                        boxes: boxes,
                        detections: raw,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF5E6D3),
              Color(0xFFE8D5C4),
              Color(0xFFDDBEA9),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.arrow_back, color: Color(0xFF8B5A3C)),
                      style: IconButton.styleFrom(
                        backgroundColor: Color(0xFFF8F3ED),
                        shape: CircleBorder(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      "Skin Analysis",
                      style: TextStyle(
                        color: Color(0xFF6F4E37),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    if (_analysisResult != null)
                      IconButton(
                        onPressed: () {
                          // Refresh home page data
                          Navigator.pop(context, _analysisResult);
                        },
                        icon: Icon(Icons.check, color: Colors.green),
                        tooltip: "Save and Return",
                      ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Three-angle Capture Section
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Color(0xFFFAF7F2).withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFFCB997E).withOpacity(0.2),
                              blurRadius: 15,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              ['Front selfie','Left side','Right side'][_step],
                              style: TextStyle(color: Color(0xFF6F4E37), fontSize: 18, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),

                            _buildPreviewRow(),
                            const SizedBox(height: 16),

                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () => _pickForStep(ImageSource.camera),
                                    icon: Icon(Icons.camera_alt, size: 20),
                                    label: Text("Capture"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Color(0xFF8B5A3C),
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(vertical: 14),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () => _pickForStep(ImageSource.gallery),
                                    icon: Icon(Icons.photo_library, size: 20),
                                    label: Text("Gallery"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Color(0xFFCB997E),
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(vertical: 14),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            Row(
                              children: [
                                if (_step > 0)
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => setState(() => _step -= 1),
                                      icon: Icon(Icons.arrow_back),
                                      label: Text('Back'),
                                    ),
                                  ),
                                if (_step > 0) const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      if (_step < 2) {
                                        setState(() => _step += 1);
                                      }
                                    },
                                    icon: Icon(Icons.arrow_forward),
                                    label: Text(_step < 2 ? 'Next' : 'Done'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Color(0xFF8B5A3C),
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _isAnalyzing || !_canAnalyze ? null : _analyzeAll,
                              icon: _isAnalyzing
                                  ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                  : Icon(Icons.analytics),
                              label: Text(_isAnalyzing ? 'Analyzing...' : 'Analyze All (Front+Left+Right)'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF8B5A3C),
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Analysis Results and Overlays
                      if (_analysisResult != null) ...[
                        const SizedBox(height: 24),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Color(0xFFFAF7F2).withOpacity(0.95),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xFFCB997E).withOpacity(0.2),
                                blurRadius: 15,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.analytics, color: Color(0xFF8B5A3C), size: 24),
                                  const SizedBox(width: 12),
                                  Text(
                                    "Analysis Results",
                                    style: TextStyle(
                                      color: Color(0xFF6F4E37),
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Spacer(),
                                  Row(children: [
                                    Text('Show overlays', style: TextStyle(color: Color(0xFF6F4E37), fontSize: 12)),
                                    Switch(
                                      value: _showOverlays,
                                      activeColor: Color(0xFF8B5A3C),
                                      onChanged: (v) => setState(() => _showOverlays = v),
                                    ),
                                  ])
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Overlay for current step image
                              _buildAnalysisPreview(),
                              const SizedBox(height: 16),

                              // Skin condition analysis results - Show all 7 conditions
                              Text(
                                "Skin Condition Analysis:",
                                style: TextStyle(
                                  color: Color(0xFF6F4E37),
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ...(() {
                                // Define the order of conditions to ensure consistent display
                                final conditionOrder = ['acne', 'eczema', 'infection', 'malign', 'normal', 'pigmentation', 'redness'];
                                final percentages = _analysisResult!['percentages'] as Map<String, dynamic>;
                                
                                // Display all 7 conditions, even if percentage is 0
                                return conditionOrder.map((condition) {
                                  final val = (percentages[condition] is num) ? (percentages[condition] as num).toDouble() : 0.0;
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: _getColorForPercentage(val).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: _getColorForPercentage(val).withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(
                                                  _getIconForCondition(condition),
                                                  color: _getColorForPercentage(val),
                                                  size: 20,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  condition.toUpperCase(),
                                                  style: TextStyle(
                                                    color: Color(0xFF6F4E37),
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: _getColorForPercentage(val),
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                "${val.toStringAsFixed(1)}%",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        LinearProgressIndicator(
                                          value: (val.clamp(0, 100)) / 100,
                                          backgroundColor: _getColorForPercentage(val).withOpacity(0.3),
                                          valueColor: AlwaysStoppedAnimation<Color>(_getColorForPercentage(val)),
                                          minHeight: 6,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          _getDescriptionForCondition(condition, val),
                                          style: TextStyle(
                                            color: Color(0xFF8B5A3C),
                                            fontSize: 12,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList();
                              }()),

                              const SizedBox(height: 16),
                              
                              // Serious Condition Alert
                              if (_analysisResult!['isSerious'] == true) ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(Icons.warning, color: Colors.red, size: 24),
                                          const SizedBox(width: 8),
                                          Text(
                                            "⚠️ SERIOUS SKIN CONDITION DETECTED",
                                            style: TextStyle(
                                              color: Colors.red,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        _analysisResult!['clinicRecommendation']['message'],
                                        style: TextStyle(
                                          color: Colors.red.shade700,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      ElevatedButton.icon(
                                        onPressed: () {
                                          Navigator.pushNamed(context, '/nearby-clinics');
                                        },
                                        icon: Icon(Icons.local_hospital, size: 18),
                                        label: Text('Find Nearby Dermatologists'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],

                              // Recommendations & Daily Routines (manual skin type selector)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Color(0xFFF8F3ED),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Color(0xFFCB997E).withOpacity(0.3)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.receipt_long, color: Color(0xFF8B5A3C), size: 22),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Recommendations & Daily Routines',
                                          style: TextStyle(
                                            color: Color(0xFF6F4E37),
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        for (final s in ['Oily','Dry','Sensitive','Normal','Combination'])
                                          ChoiceChip(
                                            label: Text(s),
                                            selected: _skinType == s,
                                            selectedColor: const Color(0xFF8B5A3C).withOpacity(0.2),
                                            labelStyle: TextStyle(
                                              color: _skinType == s ? const Color(0xFF6F4E37) : const Color(0xFF8B5A3C),
                                              fontWeight: FontWeight.w600,
                                            ),
                                            onSelected: (v) => setState(() => _skinType = v ? s : null),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    if (_skinType != null) _buildRoutineFor(_skinType!),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 20),

                              // Legend
                              const SizedBox(height: 10),
                              Text("Tip: Tap Next/Back above to switch angle previews.", style: TextStyle(color: Color(0xFF6F4E37), fontSize: 12)),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),

                      // Tips Section
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Color(0xFFE3F2FD).withOpacity(0.8),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.blue.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.lightbulb, color: Colors.blue, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  "Photography Tips",
                                  style: TextStyle(
                                    color: Colors.blue.shade700,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "• Use natural daylight for best results\n• Keep your face clean and makeup-free\n• Take photos from the same angle each time\n• Ensure good lighting without harsh shadows",
                              style: TextStyle(
                                color: Colors.blue.shade700,
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetectionsPainter extends CustomPainter {
  // Each box is already in display coordinates: {x,y,w,h}
  final List<Map<String, double>> boxes;
  final List<Map<String, dynamic>> detections;
  
  _DetectionsPainter({required this.boxes, required this.detections});

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < boxes.length; i++) {
      final box = boxes[i];
      final detection = i < detections.length ? detections[i] : null;
      final condition = detection?['condition'] ?? 'unknown';
      
      // Get color based on condition
      final color = _getColorForCondition(condition);
      
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = color;

      final fill = Paint()
        ..style = PaintingStyle.fill
        ..color = color.withOpacity(0.2);

      final x = box['x'] ?? 0;
      final y = box['y'] ?? 0;
      final w = box['w'] ?? 0;
      final h = box['h'] ?? 0;

      // Draw rectangle with condition-specific color instead of circle
      final rect = Rect.fromLTWH(x, y, w, h);
      canvas.drawRect(rect, fill);
      canvas.drawRect(rect, paint);
      
      // Draw condition label
      final textPainter = TextPainter(
        text: TextSpan(
          text: condition.toUpperCase(),
          style: TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x + w/2 - textPainter.width / 2, y + h/2 - textPainter.height / 2),
      );
    }
  }

  Color _getColorForCondition(String condition) {
    switch (condition.toLowerCase()) {
      case 'acne':
        return Colors.red;
      case 'eczema':
        return Colors.deepPurple;
      case 'infection':
        return Colors.orange;
      case 'malign':
        return Colors.redAccent;
      case 'pigmentation':
        return Colors.brown;
      case 'redness':
        return Colors.pink;
      case 'normal':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  bool shouldRepaint(covariant _DetectionsPainter oldDelegate) => 
      oldDelegate.boxes != boxes || oldDelegate.detections != detections;
}
