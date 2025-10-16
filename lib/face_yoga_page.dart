import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'face_yoga_service.dart';
import 'face_shape_detection_service.dart';
import 'enhanced_face_shape_service.dart';
import 'face_landmarks_painter.dart';
import 'face_shape_guide_widget.dart';
import 'face_shape_overlay_painter.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'face_yoga_detail_page.dart';
import 'package:permission_handler/permission_handler.dart';

class FaceYogaPage extends StatefulWidget {
  @override
  _FaceYogaPageState createState() => _FaceYogaPageState();
}

class _FaceYogaPageState extends State<FaceYogaPage> {
  File? _selectedImage;
  Map<String, dynamic>? _analysisResult;
  bool _isAnalyzing = false;
  final ImagePicker _picker = ImagePicker();
  String? _savedFaceShape;
  String? _manualShape; // user-chosen shape for manual recommendations
  String? _detectedFaceShape;
  double? _detectionConfidence;
  List<Map<String, double>>? _faceLandmarks;
  Face? _detectedFace;
  bool _showLandmarks = false;
  bool _showShapeAnalysis = false;
  bool _useEnhancedDetection = true;

  @override
  void initState() {
    super.initState();
    _loadSavedFaceShape();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      if (source == ImageSource.camera) {
        final status = await Permission.camera.status;
        if (!status.isGranted) {
          final res = await Permission.camera.request();
          if (!res.isGranted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Camera permission is required'), backgroundColor: Colors.red),
            );
            return;
          }
        }
      }

      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _analysisResult = null;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _saveFaceShape(String shape) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('face_shape', shape);
    setState(() => _savedFaceShape = shape);
  }

  Future<void> _loadSavedFaceShape() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _savedFaceShape = prefs.getString('face_shape'));
  }

  Future<void> _launchVideo(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open video'), backgroundColor: Colors.red),
      );
    }
  }

  void _showPracticeSheet(Map<String, dynamic> exercise) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        final steps = (exercise['steps'] as List).cast<String>();
        return StatefulBuilder(
          builder: (context, setModalState) {
            int current = 0;
            bool anim = true;
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(height: 4, width: 40, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(height: 12),
                  Text(exercise['name'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF6F4E37))),
                  const SizedBox(height: 12),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeInOut,
                    width: anim ? 160 : 200,
                    height: anim ? 160 : 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF8B5A3C).withOpacity(0.15),
                      border: Border.all(color: const Color(0xFF8B5A3C), width: 2),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          steps[current],
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFF6F4E37)),
                        ),
                      ),
                    ),
                    onEnd: () => setModalState(() => anim = !anim),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${current + 1}/${steps.length}', style: const TextStyle(color: Color(0xFF8B5A3C))),
                      Row(children: [
                        IconButton(
                          onPressed: () => setModalState(() => current = (current - 1) < 0 ? 0 : current - 1),
                          icon: const Icon(Icons.chevron_left),
                        ),
                        IconButton(
                          onPressed: () => setModalState(() => current = (current + 1) % steps.length),
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ])
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.check),
                      label: const Text('Done'),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8B5A3C), foregroundColor: Colors.white),
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _analyzeFace() async {
    if (_selectedImage == null) return;

    setState(() {
      _isAnalyzing = true;
    });

    try {
      Map<String, dynamic> result;
      
      if (_useEnhancedDetection) {
        // Use enhanced ML Kit detection with advanced analysis
        result = await EnhancedFaceShapeService.detectFaceShape(_selectedImage!);
      } else {
        // Use original ML Kit detection
        result = await FaceShapeDetectionService.detectFaceShape(_selectedImage!);
      }
      
      if (result['success'] == true) {
        setState(() {
          _analysisResult = result;
          _detectedFaceShape = result['faceShape'];
          _detectionConfidence = result['confidence'];
          _faceLandmarks = result['landmarks']?.cast<Map<String, double>>();
          _detectedFace = result['faceObject']; // Store face object for overlay
        });
        
        // Save the detected face shape
        if (result['faceShape'] != null) {
          await _saveFaceShape(result['faceShape']);
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Face shape detected: ${result['faceShape']} (${(result['confidence'] * 100).toStringAsFixed(1)}% confidence)'
            ),
            backgroundColor: Color(0xFF8B5A3C),
            action: SnackBarAction(
              label: 'Show Landmarks',
              textColor: Colors.white,
              onPressed: () {
                setState(() {
                  _showLandmarks = !_showLandmarks;
                });
              },
            ),
          ),
        );
        
        // Show visual confirmation dialog
        _showShapeConfirmationDialog(
          result['faceShape'],
          result['confidence'],
        );
      } else {
        _showPhotoValidationDialog(
          result['message'] ?? 'Face detection failed',
          result['suggestion'] ?? 'Please try again with a better photo.',
          result['validationCode'] ?? 'UNKNOWN_ERROR',
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Face detection failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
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
                      "Face Yoga AI",
                      style: TextStyle(
                        color: Color(0xFF6F4E37),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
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
                      // Image Selection Card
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
                          children: [
                            Row(
                              children: [
                                Icon(Icons.face_retouching_natural, color: Color(0xFF8B5A3C), size: 28),
                                const SizedBox(width: 12),
                                Text(
                                  "Face Shape Analysis",
                                  style: TextStyle(
                                    color: Color(0xFF6F4E37),
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            
                            if (_selectedImage == null) ...[
                              Container(
                                height: 200,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Color(0xFF8B5A3C).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Color(0xFF8B5A3C).withOpacity(0.3),
                                    style: BorderStyle.solid,
                                    width: 2,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_a_photo,
                                      size: 60,
                                      color: Color(0xFF8B5A3C).withOpacity(0.7),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      "Upload Your Photo",
                                      style: TextStyle(
                                        color: Color(0xFF6F4E37),
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      "Take a clear front-facing photo for best results",
                                      style: TextStyle(
                                        color: Color(0xFF8B5A3C),
                                        fontSize: 14,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ] else ...[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Color(0xFF8B5A3C),
                                      width: 3,
                                    ),
                                  ),
                                  child: _showShapeAnalysis && _detectedFace != null && _detectedFaceShape != null
                                      ? FaceShapeAnalysisOverlay(
                                          face: _detectedFace!,
                                          detectedShape: _detectedFaceShape!,
                                          showAnalysisLines: true,
                                          child: _showLandmarks && _faceLandmarks != null
                                              ? MLKitLandmarksOverlay(
                                                  landmarks: _faceLandmarks!,
                                                  imageWidth: 400,
                                                  imageHeight: 400,
                                                  showAllLandmarks: true,
                                                  showKeyPoints: false,
                                                  showFaceOutline: false,
                                                  child: Image.file(
                                                    _selectedImage!,
                                                    height: 200,
                                                    width: double.infinity,
                                                    fit: BoxFit.cover,
                                                  ),
                                                )
                                              : Image.file(
                                                  _selectedImage!,
                                                  height: 200,
                                                  width: double.infinity,
                                                  fit: BoxFit.cover,
                                                ),
                                        )
                                      : _showLandmarks && _faceLandmarks != null
                                          ? MLKitLandmarksOverlay(
                                              landmarks: _faceLandmarks!,
                                              imageWidth: 400,
                                              imageHeight: 400,
                                              showAllLandmarks: true,
                                              showKeyPoints: true,
                                              showFaceOutline: true,
                                              child: Image.file(
                                                _selectedImage!,
                                                height: 200,
                                                width: double.infinity,
                                                fit: BoxFit.cover,
                                              ),
                                            )
                                      : Image.file(
                                          _selectedImage!,
                                          height: 200,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                        ),
                                ),
                              ),
                              if (_faceLandmarks != null) ...[
                                const SizedBox(height: 8),
                                Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Landmarks: ${_faceLandmarks!.length}',
                                          style: TextStyle(
                                            color: Color(0xFF8B5A3C),
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _showLandmarks = !_showLandmarks;
                                            });
                                          },
                                          child: Container(
                                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: _showLandmarks ? Color(0xFF8B5A3C) : Colors.transparent,
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: Color(0xFF8B5A3C)),
                                            ),
                                            child: Text(
                                              _showLandmarks ? 'Hide Landmarks' : 'Show Landmarks',
                                              style: TextStyle(
                                                color: _showLandmarks ? Colors.white : Color(0xFF8B5A3C),
                                                fontSize: 10,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (_detectedFace != null && _detectedFaceShape != null) ...[
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Shape Analysis:',
                                            style: TextStyle(
                                              color: Color(0xFF8B5A3C),
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                _showShapeAnalysis = !_showShapeAnalysis;
                                              });
                                            },
                                            child: Container(
                                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: _showShapeAnalysis ? Colors.green : Colors.transparent,
                                                borderRadius: BorderRadius.circular(12),
                                                border: Border.all(color: Colors.green),
                                              ),
                                              child: Text(
                                                _showShapeAnalysis ? 'Hide Analysis' : 'Show Analysis',
                                                style: TextStyle(
                                                  color: _showShapeAnalysis ? Colors.white : Colors.green,
                                                  fontSize: 10,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ],
                            
                            const SizedBox(height: 20),
                            
                            // Camera Buttons
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () => _pickImage(ImageSource.camera),
                                    icon: Icon(Icons.camera_alt),
                                    label: Text("Camera"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Color(0xFF8B5A3C),
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _pickImage(ImageSource.gallery),
                                    icon: Icon(Icons.photo_library),
                                    label: Text("Gallery"),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Color(0xFF8B5A3C),
                                      padding: EdgeInsets.symmetric(vertical: 12),
                                      side: BorderSide(color: Color(0xFF8B5A3C)),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            
                            // Manual Face Shape Selection (no photo needed)
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "I know my face shape",
                                style: TextStyle(
                                  color: Color(0xFF6F4E37),
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final s in ['Round','Oval','Square','Heart','Diamond'])
                                  ChoiceChip(
                                    label: Text(s),
                                    selected: _manualShape == s,
                                    selectedColor: const Color(0xFF8B5A3C).withOpacity(0.2),
                                    labelStyle: TextStyle(
                                      color: _manualShape == s ? const Color(0xFF6F4E37) : const Color(0xFF8B5A3C),
                                      fontWeight: FontWeight.w600,
                                    ),
                                    onSelected: (v) {
                                      setState(() {
                                        _manualShape = v ? s : null;
                                      });
                                    },
                                  ),
                              ],
                            ),

                            if (_selectedImage != null) ...[
                              const SizedBox(height: 16),
                              // Detection method toggle
                              Row(
                                children: [
                                  Text(
                                    'Enhanced Detection:',
                                    style: TextStyle(
                                      color: Color(0xFF6F4E37),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Switch(
                                    value: _useEnhancedDetection,
                                    onChanged: (value) {
                                      setState(() {
                                        _useEnhancedDetection = value;
                                      });
                                    },
                                    activeColor: Color(0xFF8B5A3C),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _useEnhancedDetection ? 'Enhanced ML Kit' : 'Basic Detection',
                                    style: TextStyle(
                                      color: Color(0xFF8B5A3C),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _isAnalyzing ? null : _analyzeFace,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Color(0xFF8B5A3C),
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: _isAnalyzing
                                      ? Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Text("Analyzing Face..."),
                                          ],
                                        )
                                      : Text(
                                          _useEnhancedDetection 
                                            ? "Analyze with Enhanced Detection" 
                                            : "Analyze Face Shape",
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Analysis Results
                      if (_manualShape != null) ...[
                        const SizedBox(height: 20),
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
                                  Icon(Icons.playlist_add_check, color: Color(0xFF8B5A3C), size: 24),
                                  const SizedBox(width: 12),
                                  Text(
                                    "Exercises for $_manualShape",
                                    style: TextStyle(
                                      color: Color(0xFF6F4E37),
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              ...FaceYogaService.getExercisesForFaceShape(_manualShape!)
                                  .map((e) => _buildExerciseCard(e))
                                  .toList(),
                            ],
                          ),
                        ),
                      ],

                      // Analysis Results
                      if (_analysisResult != null) ...[
                        const SizedBox(height: 20),
                        
                        if (_analysisResult!['success']) ...[
                          // Face Shape Result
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
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.face, color: Color(0xFF8B5A3C), size: 24),
                                    const SizedBox(width: 12),
                                    Text(
                                      "Your Face Shape",
                                      style: TextStyle(
                                        color: Color(0xFF6F4E37),
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                
                                Container(
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Color(0xFF8B5A3C).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Color(0xFF8B5A3C),
                                      width: 2,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      // Face shape visualization
                                      if (_detectedFaceShape != null) ...[
                                        _buildFaceShapeVisual(_detectedFaceShape!),
                                        const SizedBox(height: 16),
                                      ],
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.verified, color: Color(0xFF8B5A3C), size: 32),
                                          const SizedBox(width: 12),
                                          Column(
                                            children: [
                                              Text(
                                                _analysisResult!['faceShape'],
                                                style: TextStyle(
                                                  color: Color(0xFF6F4E37),
                                                  fontSize: 24,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                "Confidence: ${_analysisResult!['confidence']}",
                                                style: TextStyle(
                                                  color: Color(0xFF8B5A3C),
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      // Visual representation of face shape
                                      _buildFaceShapeVisual(_analysisResult!['faceShape']),
                                      const SizedBox(height: 12),
                                      // Geometric explanation
                                      Container(
                                        padding: EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: Color(0xFF8B5A3C).withOpacity(0.5),
                                          ),
                                        ),
                                        child: Text(
                                          _getFaceShapeDescription(_detectedFaceShape!),
                                          style: TextStyle(
                                            color: Color(0xFF6F4E37),
                                            fontSize: 12,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                if (_savedFaceShape != null)
                                  Text('Last saved shape: $_savedFaceShape', style: const TextStyle(color: Color(0xFF8B5A3C), fontSize: 12)),
                              ],
                            ),
                          ),
                          
                          // Visual Face Shape Guide
                          if (_detectedFaceShape != null) ...[
                            const SizedBox(height: 20),
                            FaceShapeGuideWidget(
                              detectedShape: _detectedFaceShape,
                              onShapeConfirmed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Face shape confirmed: $_detectedFaceShape'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              },
                              onShapeSelected: (newShape) {
                                setState(() {
                                  _detectedFaceShape = newShape;
                                  _analysisResult = {
                                    ..._analysisResult!,
                                    'faceShape': newShape,
                                  };
                                });
                                _saveFaceShape(newShape);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Face shape updated to: $newShape'),
                                    backgroundColor: Color(0xFF8B5A3C),
                                  ),
                                );
                              },
                            ),
                          ],
                          
                          const SizedBox(height: 20),
                          
                          // Recommended Exercises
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
                                    Icon(Icons.fitness_center, color: Color(0xFF8B5A3C), size: 24),
                                    const SizedBox(width: 12),
                                    Text(
                                      "Recommended Exercises",
                                      style: TextStyle(
                                        color: Color(0xFF6F4E37),
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                
                                ...((_analysisResult!['recommendations']['exercises'] as List? ?? []).cast<Map<String, dynamic>>()).map((exercise) {
                                  return _buildExerciseCard(exercise);
                                }).toList(),
                              ],
                            ),
                          ),
                        ] else ...[
                          // Error Message
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.red.withOpacity(0.3)),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.error_outline, color: Colors.red, size: 32),
                                const SizedBox(height: 12),
                                Text(
                                  _analysisResult!['message'],
                                  style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontSize: 16,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                      
                      // Face Yoga Exercises for Detected Shape
                      if (_detectedFaceShape != null && _analysisResult != null) ...[
                        const SizedBox(height: 20),
                        _buildFaceYogaExercises(),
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
                                  "Photo Tips for Best Results",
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
                              "• Take photo in good lighting\n• Face the camera directly\n• Keep a neutral expression\n• Remove hair from face\n• Ensure face fills most of the frame",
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

  Widget _buildExerciseCard(Map<String, dynamic> exercise) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FaceYogaDetailPage(exercise: exercise),
          ),
        );
      },
      child: Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(0xFFCB997E).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Color(0xFF8B5A3C).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.self_improvement,
                  color: Color(0xFF8B5A3C),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise['name'],
                      style: TextStyle(
                        color: Color(0xFF6F4E37),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      exercise['description'],
                      style: TextStyle(
                        color: Color(0xFF8B5A3C),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Color(0xFF8B5A3C).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  exercise['targetArea'],
                  style: TextStyle(
                    color: Color(0xFF8B5A3C),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  exercise['duration'],
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          ExpansionTile(
            title: Text(
              "View Steps",
              style: TextStyle(
                color: Color(0xFF8B5A3C),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Color(0xFFF8F3ED),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...(exercise['steps'] as List<String>).asMap().entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          "${entry.key + 1}. ${entry.value}",
                          style: TextStyle(
                            color: Color(0xFF6F4E37),
                            fontSize: 12,
                          ),
                        ),
                      );
                    }).toList(),
                    const SizedBox(height: 8),
                    Text(
                      "Benefits: ${exercise['benefits']}",
                      style: TextStyle(
                        color: Color(0xFF8B5A3C),
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildFaceShapeVisual(String faceShape) {
    return Container(
      height: 80,
      width: 80,
      child: CustomPaint(
        painter: FaceShapePainter(faceShape),
      ),
    );
  }

  String _getFaceShapeDescription(String faceShape) {
    switch (faceShape.toLowerCase()) {
      case 'oval':
        return 'Oval faces are longer than they are wide with gently curved sides. This shape is considered the ideal face shape for most hairstyles and makeup looks.';
      case 'round':
        return 'Round faces have similar width and length with soft, curved lines. The face appears as wide as it is long with a rounded jawline.';
      case 'square':
        return 'Square faces have a strong, angular jawline with a forehead, cheekbones, and jawline of similar width. The face length and width are approximately equal.';
      case 'heart':
        return 'Heart-shaped faces are wider at the forehead and temples, with a narrow, pointed chin. The cheekbones are often the widest part of the face.';
      case 'diamond':
        return 'Diamond faces are narrow at the forehead and jawline with wide cheekbones. This is the rarest face shape and is characterized by its angular features.';
      case 'oblong':
        return 'Oblong faces are longer than they are wide with a straight cheek line. The face length is about one and a half times greater than the width.';
      default:
        return 'This face shape has balanced proportions that work well with many different hairstyles and facial exercises.';
    }
  }

  /// Show shape confirmation dialog with visual guide
  void _showShapeConfirmationDialog(String detectedShape, double confidence) {
    showDialog(
      context: context,
      builder: (context) => FaceShapeConfirmationDialog(
        detectedShape: detectedShape,
        confidence: confidence,
        onConfirm: () {
          // User confirmed the detected shape
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Face shape confirmed: $detectedShape'),
              backgroundColor: Colors.green,
            ),
          );
        },
        onChangeShape: (newShape) {
          // User selected a different shape
          setState(() {
            _detectedFaceShape = newShape;
            _analysisResult = {
              ..._analysisResult!,
              'faceShape': newShape,
            };
          });
          _saveFaceShape(newShape);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Face shape updated to: $newShape'),
              backgroundColor: Color(0xFF8B5A3C),
            ),
          );
        },
      ),
    );
  }

  /// Show photo validation dialog with specific suggestions
  void _showPhotoValidationDialog(String message, String suggestion, String validationCode) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber, color: Colors.orange, size: 28),
            const SizedBox(width: 12),
            Text(
              'Photo Issue Detected',
              style: TextStyle(
                color: Color(0xFF6F4E37),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: TextStyle(
                color: Color(0xFF6F4E37),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Suggestions:',
                    style: TextStyle(
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    suggestion,
                    style: TextStyle(
                      color: Colors.blue.shade700,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            if (validationCode == 'NO_FACE_DETECTED') ...[
              const SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb, color: Colors.amber.shade700, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tip: You can also manually select your face shape below',
                        style: TextStyle(
                          color: Colors.amber.shade700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Try Again',
              style: TextStyle(color: Color(0xFF8B5A3C)),
            ),
          ),
          if (validationCode == 'NO_FACE_DETECTED')
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                // Scroll to manual selection
                // You can add scroll controller here if needed
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF8B5A3C),
                foregroundColor: Colors.white,
              ),
              child: Text('Manual Selection'),
            ),
        ],
      ),
    );
  }

  // Build face yoga exercises based on detected shape
  Widget _buildFaceYogaExercises() {
    if (_detectedFaceShape == null) return SizedBox.shrink();
    
    final recommendations = _analysisResult?['recommendations'];
    if (recommendations == null) return SizedBox.shrink();
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color(0xFFF8F3ED),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Color(0xFF8B5A3C).withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.fitness_center, color: Color(0xFF8B5A3C), size: 24),
              const SizedBox(width: 8),
              Text(
                "Face Yoga for $_detectedFaceShape Shape",
                style: TextStyle(
                  color: Color(0xFF6F4E37),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Recommendations
          if (recommendations['recommendations'] != null) ...[
            Text(
              "Key Focus Areas:",
              style: TextStyle(
                color: Color(0xFF6F4E37),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            ...(recommendations['recommendations'] as List).map((rec) => 
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle, color: Color(0xFF8B5A3C), size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        rec,
                        style: TextStyle(
                          color: Color(0xFF6F4E37),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ).toList(),
            const SizedBox(height: 16),
          ],
          
          // Exercises
          if (recommendations['exercises'] != null) ...[
            Text(
              "Recommended Exercises:",
              style: TextStyle(
                color: Color(0xFF6F4E37),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ...(recommendations['exercises'] as List).map((exercise) => 
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Color(0xFF8B5A3C).withOpacity(0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise['name'],
                      style: TextStyle(
                        color: Color(0xFF6F4E37),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      exercise['description'],
                      style: TextStyle(
                        color: Color(0xFF8B5A3C),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.repeat, color: Color(0xFF8B5A3C), size: 14),
                        const SizedBox(width: 4),
                        Text(
                          exercise['reps'],
                          style: TextStyle(
                            color: Color(0xFF8B5A3C),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ).toList(),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    FaceYogaService.dispose();
    super.dispose();
  }
}

class FaceShapePainter extends CustomPainter {
  final String faceShape;

  FaceShapePainter(this.faceShape);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Color(0xFF8B5A3C)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    switch (faceShape.toLowerCase()) {
      case 'round':
        canvas.drawCircle(center, radius, paint);
        break;
      case 'oval':
        canvas.drawOval(Rect.fromCenter(center: center, width: radius * 2, height: radius * 2.5), paint);
        break;
      case 'square':
        canvas.drawRect(Rect.fromCenter(center: center, width: radius * 2, height: radius * 2), paint);
        break;
      case 'heart':
        _drawHeartShape(canvas, center, radius, paint);
        break;
      case 'diamond':
        _drawDiamondShape(canvas, center, radius, paint);
        break;
      case 'oblong':
        canvas.drawOval(Rect.fromCenter(center: center, width: radius * 2, height: radius * 3), paint);
        break;
      default:
        canvas.drawOval(Rect.fromCenter(center: center, width: radius * 2, height: radius * 2.5), paint);
    }
  }

  void _drawHeartShape(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    final width = radius * 2;
    final height = radius * 2.2;
    
    // Heart shape approximation
    path.moveTo(center.dx, center.dy + height * 0.3);
    path.quadraticBezierTo(center.dx - width * 0.5, center.dy - height * 0.2, center.dx - width * 0.2, center.dy - height * 0.1);
    path.quadraticBezierTo(center.dx, center.dy - height * 0.3, center.dx + width * 0.2, center.dy - height * 0.1);
    path.quadraticBezierTo(center.dx + width * 0.5, center.dy - height * 0.2, center.dx, center.dy + height * 0.3);
    path.close();
    
    canvas.drawPath(path, paint);
  }

  void _drawDiamondShape(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    final width = radius * 2;
    final height = radius * 2.2;
    
    path.moveTo(center.dx, center.dy - height * 0.4); // Top
    path.lineTo(center.dx + width * 0.3, center.dy); // Right
    path.lineTo(center.dx, center.dy + height * 0.4); // Bottom
    path.lineTo(center.dx - width * 0.3, center.dy); // Left
    path.close();
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
