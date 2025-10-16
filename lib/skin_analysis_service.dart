import 'dart:io';
import 'dart:math';

class SkinAnalysisService {
  static Future<Map<String, dynamic>> analyzeSkinConditions(File imageFile) async {
    try {
      // Simulate a delay for analysis
      await Future.delayed(const Duration(seconds: 2));

      // In a real application, this would involve:
      // 1. Sending the image to a local ML model (e.g., TensorFlow Lite)
      // 2. Processing the image to detect various skin conditions
      // 3. Returning actual detection results and percentages

      // For now, we'll use mock data based on a random seed
      final random = Random(imageFile.lengthSync()); // Seed with image size for some variation

      // Simulate detection of various skin conditions with more realistic variations
      final Map<String, double> percentages = {
        'Acne': (random.nextDouble() * 50).clamp(0, 50), // 0-50%
        'Pigmentation': (random.nextDouble() * 40).clamp(0, 40), // 0-40%
        'Pimples': (random.nextDouble() * 35).clamp(0, 35), // 0-35%
        'Dark Circles': (random.nextDouble() * 45).clamp(0, 45), // 0-45%
        'Wrinkles': (random.nextDouble() * 30).clamp(0, 30), // 0-30%
        'Dryness': (random.nextDouble() * 60).clamp(0, 60), // 0-60%
        'Oiliness': (random.nextDouble() * 55).clamp(0, 55), // 0-55%
        'Redness': (random.nextDouble() * 40).clamp(0, 40), // 0-40%
      };

      // Simulate bounding box detections (for visual overlays)
      final List<Map<String, dynamic>> detections = [];
      
      // Generate detections for each condition
      for (final entry in percentages.entries) {
        if (entry.value > 3.0) { // Only show significant detections (>3%)
          final faceArea = _getFaceAreaForCondition(entry.key);
          detections.add({
            'condition': entry.key,
            'confidence': entry.value / 100,
            'box': faceArea,
            'angle': 'front',
          });
        }
      }

      return {
        'success': true,
        'percentages': percentages,
        'detections': detections,
        'recommendations': _getRecommendations(percentages),
        'clinicRecommendation': _getClinicRecommendation(percentages),
        'severity': _getSeverityLevel(percentages),
        'isSerious': _isSeriousCondition(percentages),
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Analysis failed: $e',
      };
    }
  }

  // Map skin conditions to specific face areas
  static Map<String, dynamic> _getFaceAreaForCondition(String condition) {
    final random = Random();
    switch (condition.toLowerCase()) {
      case 'acne':
        return {
          'x': 0.3 + (random.nextDouble() * 0.4), // Cheek area
          'y': 0.4 + (random.nextDouble() * 0.3),
          'w': 0.08 + (random.nextDouble() * 0.12),
          'h': 0.08 + (random.nextDouble() * 0.12),
          'normalized': true,
        };
      case 'pimples':
        return {
          'x': 0.25 + (random.nextDouble() * 0.5), // Forehead and cheek area
          'y': 0.3 + (random.nextDouble() * 0.4),
          'w': 0.06 + (random.nextDouble() * 0.08),
          'h': 0.06 + (random.nextDouble() * 0.08),
          'normalized': true,
        };
      case 'dark circles':
        return {
          'x': 0.35 + (random.nextDouble() * 0.3), // Under-eye area
          'y': 0.25 + (random.nextDouble() * 0.15),
          'w': 0.15 + (random.nextDouble() * 0.1),
          'h': 0.08 + (random.nextDouble() * 0.05),
          'normalized': true,
        };
      case 'pigmentation':
        return {
          'x': 0.2 + (random.nextDouble() * 0.6), // Cheek and forehead
          'y': 0.35 + (random.nextDouble() * 0.4),
          'w': 0.1 + (random.nextDouble() * 0.15),
          'h': 0.1 + (random.nextDouble() * 0.15),
          'normalized': true,
        };
      case 'wrinkles':
        return {
          'x': 0.4 + (random.nextDouble() * 0.2), // Forehead and eye area
          'y': 0.2 + (random.nextDouble() * 0.3),
          'w': 0.12 + (random.nextDouble() * 0.08),
          'h': 0.05 + (random.nextDouble() * 0.05),
          'normalized': true,
        };
      case 'dryness':
        return {
          'x': 0.3 + (random.nextDouble() * 0.4), // Cheek area
          'y': 0.4 + (random.nextDouble() * 0.3),
          'w': 0.1 + (random.nextDouble() * 0.1),
          'h': 0.1 + (random.nextDouble() * 0.1),
          'normalized': true,
        };
      case 'oiliness':
        return {
          'x': 0.35 + (random.nextDouble() * 0.3), // T-zone
          'y': 0.3 + (random.nextDouble() * 0.4),
          'w': 0.15 + (random.nextDouble() * 0.1),
          'h': 0.15 + (random.nextDouble() * 0.1),
          'normalized': true,
        };
      case 'redness':
        return {
          'x': 0.25 + (random.nextDouble() * 0.5), // Cheek and nose area
          'y': 0.35 + (random.nextDouble() * 0.3),
          'w': 0.12 + (random.nextDouble() * 0.15),
          'h': 0.12 + (random.nextDouble() * 0.15),
          'normalized': true,
        };
      default:
        return {
          'x': 0.3 + (random.nextDouble() * 0.4),
          'y': 0.3 + (random.nextDouble() * 0.4),
          'w': 0.1,
          'h': 0.1,
          'normalized': true,
        };
    }
  }

  // Get recommendations based on analysis
  static Map<String, dynamic> _getRecommendations(Map<String, double> analysis) {
    final recommendations = <String>[];
    
    for (final entry in analysis.entries) {
      if (entry.value > 15) { // Only recommend for conditions > 15%
        switch (entry.key.toLowerCase()) {
          case 'acne':
            recommendations.add('Use salicylic acid cleanser and benzoyl peroxide spot treatment');
            break;
          case 'pigmentation':
            recommendations.add('Apply vitamin C serum and use SPF 30+ sunscreen daily');
            break;
          case 'pimples':
            recommendations.add('Avoid touching your face and use gentle, non-comedogenic products');
            break;
          case 'dark circles':
            recommendations.add('Get 7-8 hours of sleep and use caffeine eye cream');
            break;
          case 'wrinkles':
            recommendations.add('Use retinol products and maintain consistent skincare routine');
            break;
          case 'dryness':
            recommendations.add('Use hydrating moisturizer with hyaluronic acid and ceramides');
            break;
          case 'oiliness':
            recommendations.add('Use oil-free moisturizer and clay masks 1-2 times per week');
            break;
          case 'redness':
            recommendations.add('Use anti-inflammatory products with niacinamide and avoid harsh scrubs');
            break;
        }
      }
    }
    
    if (recommendations.isEmpty) {
      recommendations.add('Maintain your current skincare routine and use sunscreen daily');
    }
    
    return {
      'general': recommendations,
      'severity': _getSeverityLevel(analysis),
    };
  }

  // Get overall severity level
  static String _getSeverityLevel(Map<String, double> analysis) {
    final maxValue = analysis.values.reduce((a, b) => a > b ? a : b);
    
    if (maxValue > 40) return 'High';
    if (maxValue > 20) return 'Medium';
    return 'Low';
  }

  // Check if serious condition requires dermatologist
  static bool _isSeriousCondition(Map<String, double> analysis) {
    // Serious conditions that need immediate attention
    final seriousThresholds = {
      'Acne': 45.0,
      'Pigmentation': 40.0,
      'Pimples': 35.0,
      'Dark Circles': 30.0,
      'Wrinkles': 35.0,
      'Dryness': 50.0,
      'Oiliness': 45.0,
      'Redness': 35.0,
    };
    
    for (final entry in analysis.entries) {
      final threshold = seriousThresholds[entry.key] ?? 0.0;
      if (entry.value > threshold) {
        return true;
      }
    }
    
    return false;
  }

  // Get clinic recommendation based on severity
  static Map<String, dynamic> _getClinicRecommendation(Map<String, double> analysis) {
    final isSerious = _isSeriousCondition(analysis);
    final severity = _getSeverityLevel(analysis);
    
    if (isSerious || severity == 'High') {
      return {
        'needsDermatologist': true,
        'urgency': 'High',
        'message': 'Your skin analysis shows serious conditions that require professional medical attention. Please consult a dermatologist within 48 hours.',
        'recommendations': [
          'Stop using all skincare products except gentle cleanser',
          'Avoid sun exposure',
          'Don\'t pick or squeeze any lesions',
          'Use the "Find Clinics" feature to locate nearby dermatologists',
          'Consider emergency care if severe reaction occurs'
        ],
      };
    } else if (severity == 'Medium') {
      return {
        'needsDermatologist': false,
        'urgency': 'Medium',
        'message': 'Your skin shows moderate concerns. Consider consulting a dermatologist for personalized treatment.',
        'recommendations': [
          'Follow the recommended skincare routine',
          'Monitor your skin condition',
          'Consider professional consultation if no improvement in 2-3 weeks',
          'Use gentle, non-irritating products'
        ],
      };
    } else {
      return {
        'needsDermatologist': false,
        'urgency': 'Low',
        'message': 'Your skin is in good condition. Continue with your current routine and maintain healthy habits.',
        'recommendations': [
          'Maintain your current skincare routine',
          'Use sunscreen daily',
          'Stay hydrated and get adequate sleep',
          'Regular skin check-ups are recommended'
        ],
      };
    }
  }
}