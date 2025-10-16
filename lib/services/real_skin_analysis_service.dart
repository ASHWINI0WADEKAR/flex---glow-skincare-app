import 'dart:io';
import 'dart:typed_data';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class RealSkinAnalysisService {
  static Interpreter? _interpreter;
  static bool _isModelLoaded = false;
  static List<String> _labels = [
    'acne',
    'eczema', 
    'infection',
    'malign',
    'normal',
    'pigmentation',
    'redness'
  ];

  /// Initialize the TensorFlow Lite model
  static Future<bool> initializeModel() async {
    try {
      // Load the model from assets
      _interpreter = await Interpreter.fromAsset('assets/models/skin_model.tflite');
      _isModelLoaded = true;
      print('✅ Skin analysis model loaded successfully');
      return true;
    } catch (e) {
      print('❌ Error loading model: $e');
      _isModelLoaded = false;
      return false;
    }
  }

  /// Analyze skin conditions from an image file
  static Future<Map<String, dynamic>> analyzeSkin(File imageFile) async {
    try {
      // Check if model is loaded
      if (!_isModelLoaded) {
        return {
          'success': false,
          'message': 'Model not loaded. Please initialize the model first.',
        };
      }

      // Preprocess the image
      final preprocessedImage = await _preprocessImage(imageFile);
      if (preprocessedImage == null) {
        return {
          'success': false,
          'message': 'Failed to preprocess image',
        };
      }

      // Run inference
      final output = _runInference(preprocessedImage);
      
      // Post-process results
      final results = _postprocessResults(output);
      
      return {
        'success': true,
        'detections': results['detections'],
        'percentages': results['percentages'],
        'recommendations': results['recommendations'],
        'severity': results['severity'],
        'timestamp': DateTime.now().toIso8601String(),
      };

    } catch (e) {
      print('❌ Error during skin analysis: $e');
      return {
        'success': false,
        'message': 'Skin analysis failed: $e',
      };
    }
  }

  /// Preprocess image for model input
  static Future<List<List<List<List<double>>>>?> _preprocessImage(File imageFile) async {
    try {
      // Read image bytes
      final imageBytes = await imageFile.readAsBytes();
      
      // Decode image
      img.Image? image = img.decodeImage(imageBytes);
      if (image == null) return null;

      // Resize to model input size (224x224 for most models)
      image = img.copyResize(image, width: 224, height: 224);

      // Convert to RGB if not already
      if (image.numChannels != 3) {
        image = img.copyResize(image, width: 224, height: 224);
      }

      // Normalize pixel values to [0, 1]
      final input = List.generate(
        1, // batch size
        (b) => List.generate(
          224, // height
          (y) => List.generate(
            224, // width
            (x) => List.generate(
              3, // channels (RGB)
              (c) {
                final pixelColor = image!.getPixel(x, y);
                int pixel;
                if (c == 0) pixel = pixelColor.r.toInt();
                else if (c == 1) pixel = pixelColor.g.toInt();
                else pixel = pixelColor.b.toInt();
                
                return pixel / 255.0; // Normalize to [0, 1]
              },
            ),
          ),
        ),
      );

      return input;
    } catch (e) {
      print('❌ Error preprocessing image: $e');
      return null;
    }
  }

  /// Run model inference
  static List<double> _runInference(List<List<List<List<double>>>> input) {
    // Prepare output tensor
    final output = List.filled(_labels.length, 0.0);
    
    // Run inference
    _interpreter!.run(input, [output]);
    
    // Return the prediction
    return output;
  }

  /// Post-process model output
  static Map<String, dynamic> _postprocessResults(List<double> output) {
    final percentages = <String, double>{};
    final detections = <Map<String, dynamic>>[];
    final recommendations = <String>[];
    
    // Convert output to percentages and create detections
    for (int i = 0; i < _labels.length; i++) {
      final confidence = (output[i] * 100).clamp(0.0, 100.0);
      percentages[_labels[i]] = confidence;
      
      // Only include detections above threshold
      if (confidence > 30.0) {
        detections.add({
          'condition': _labels[i],
          'confidence': confidence,
          'severity': _getSeverity(confidence),
          'description': _getConditionDescription(_labels[i]),
        });
        
        // Add recommendations for detected conditions
        recommendations.addAll(_getRecommendations(_labels[i], confidence));
      }
    }
    
    // Sort detections by confidence
    detections.sort((a, b) => b['confidence'].compareTo(a['confidence']));
    
    return {
      'percentages': percentages,
      'detections': detections,
      'recommendations': recommendations,
      'severity': _getOverallSeverity(detections),
    };
  }

  /// Get severity level based on confidence
  static String _getSeverity(double confidence) {
    if (confidence > 80) return 'High';
    if (confidence > 60) return 'Medium';
    if (confidence > 30) return 'Low';
    return 'Minimal';
  }

  /// Get overall severity from all detections
  static String _getOverallSeverity(List<Map<String, dynamic>> detections) {
    if (detections.isEmpty) return 'None';
    
    final highCount = detections.where((d) => d['severity'] == 'High').length;
    final mediumCount = detections.where((d) => d['severity'] == 'Medium').length;
    
    if (highCount > 0) return 'High';
    if (mediumCount > 1) return 'Medium';
    if (mediumCount > 0 || detections.isNotEmpty) return 'Low';
    return 'None';
  }

  /// Get description for each condition
  static String _getConditionDescription(String condition) {
    switch (condition.toLowerCase()) {
      case 'acne':
        return 'Inflammatory skin condition with pimples and bumps';
      case 'eczema':
        return 'Chronic skin condition causing itchy, red, and dry skin';
      case 'infection':
        return 'Bacterial or fungal infection affecting the skin';
      case 'malign':
        return 'Potentially malignant skin condition requiring immediate attention';
      case 'normal':
        return 'Healthy skin condition with no significant issues';
      case 'pigmentation':
        return 'Uneven skin tone and dark spots';
      case 'redness':
        return 'Skin inflammation or irritation causing red appearance';
      default:
        return 'Skin condition detected';
    }
  }

  /// Get recommendations for each condition
  static List<String> _getRecommendations(String condition, double confidence) {
    final recommendations = <String>[];
    
    switch (condition.toLowerCase()) {
      case 'acne':
        recommendations.addAll([
          'Use gentle, non-comedogenic cleansers',
          'Apply salicylic acid or benzoyl peroxide',
          'Avoid touching or picking at acne',
          'Consider seeing a dermatologist for severe cases',
        ]);
        break;
      case 'eczema':
        recommendations.addAll([
          'Use fragrance-free, hypoallergenic moisturizers',
          'Avoid harsh soaps and detergents',
          'Apply topical corticosteroids as prescribed',
          'Identify and avoid triggers',
        ]);
        break;
      case 'infection':
        recommendations.addAll([
          'Consult a dermatologist immediately',
          'Keep the affected area clean and dry',
          'Avoid sharing personal items',
          'Follow prescribed antibiotic or antifungal treatment',
        ]);
        break;
      case 'malign':
        recommendations.addAll([
          'Seek immediate medical attention',
          'Do not attempt self-treatment',
          'Schedule an appointment with a dermatologist',
          'Avoid sun exposure on affected areas',
        ]);
        break;
      case 'normal':
        recommendations.addAll([
          'Maintain your current skincare routine',
          'Use sunscreen daily (SPF 30+)',
          'Stay hydrated and eat a balanced diet',
          'Continue regular skin monitoring',
        ]);
        break;
      case 'pigmentation':
        recommendations.addAll([
          'Use sunscreen daily (SPF 30+)',
          'Apply vitamin C serum in the morning',
          'Consider retinoid treatments',
          'Use gentle exfoliating acids',
        ]);
        break;
      case 'redness':
        recommendations.addAll([
          'Use gentle, anti-inflammatory skincare products',
          'Avoid harsh exfoliants and alcohol-based products',
          'Apply products with niacinamide or aloe vera',
          'Identify and avoid triggers causing redness',
        ]);
        break;
    }
    
    return recommendations;
  }

  /// Dispose of resources
  static void dispose() {
    _interpreter?.close();
    _isModelLoaded = false;
  }

  /// Check if model is ready
  static bool get isModelLoaded => _isModelLoaded;

  /// Get available labels
  static List<String> get labels => List.from(_labels);
}