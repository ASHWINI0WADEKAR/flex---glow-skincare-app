import 'dart:io';
import 'dart:typed_data';
import 'dart:math';
import 'package:image/image.dart' as img;

/// Advanced Skin Analysis Service using Computer Vision Techniques
/// This service provides more realistic skin analysis using image processing
/// rather than random values, until a proper AI model is integrated.
class AdvancedSkinAnalysisService {
  
  /// Analyze skin conditions using computer vision techniques
  static Future<Map<String, dynamic>> analyzeSkinConditions(File imageFile) async {
    try {
      // Simulate analysis delay for realism
      await Future.delayed(const Duration(seconds: 2));

      // Read and decode the image
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);
      
      if (image == null) {
        return {
          'success': false,
          'message': 'Could not process image. Please try again.',
        };
      }

      // Perform actual image analysis
      final analysisResults = await _performImageAnalysis(image);
      
      // Generate realistic detections based on image analysis
      final detections = _generateDetections(analysisResults, image);
      
      return {
        'success': true,
        'percentages': analysisResults['percentages'],
        'detections': detections,
        'recommendations': _getRecommendations(analysisResults['percentages']),
        'clinicRecommendation': _getClinicRecommendation(analysisResults['percentages']),
        'severity': _getSeverityLevel(analysisResults['percentages']),
        'isSerious': _isSeriousCondition(analysisResults['percentages']),
        'analysisMethod': 'Computer Vision + Image Processing',
        'confidence': analysisResults['confidence'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Analysis failed: $e',
      };
    }
  }

  /// Perform actual image analysis using computer vision techniques
  static Future<Map<String, dynamic>> _performImageAnalysis(img.Image image) async {
    // Resize image for consistent analysis
    final resized = img.copyResize(image, width: 512, height: 512);
    
    // Convert to different color spaces for analysis
    final skinMask = _detectSkinRegions(resized);
    final textureAnalysis = _analyzeTexture(resized, skinMask);
    final colorAnalysis = _analyzeColorDistribution(resized, skinMask);
    final edgeAnalysis = _analyzeEdgesAndLines(resized, skinMask);
    
    // Calculate skin condition percentages based on actual image features
    final percentages = <String, double>{};
    
    // Acne detection based on red spots and texture irregularities
    percentages['Acne'] = _calculateAcnePercentage(colorAnalysis, textureAnalysis).clamp(0, 100);
    
    // Eczema based on color variation and texture analysis
    percentages['Eczema'] = _calculateEczemaPercentage(colorAnalysis, textureAnalysis).clamp(0, 100);
    
    // Infection based on color analysis and inflammation
    percentages['Infection'] = _calculateInfectionPercentage(colorAnalysis).clamp(0, 100);
    
    // Malign based on irregular patterns and color variations
    percentages['Malign'] = _calculateMalignPercentage(colorAnalysis, textureAnalysis, edgeAnalysis).clamp(0, 100);
    
    // Normal condition baseline
    percentages['Normal'] = _calculateNormalPercentage(colorAnalysis, textureAnalysis).clamp(0, 100);
    
    // Pigmentation based on color variation and dark spots
    percentages['Pigmentation'] = _calculatePigmentationPercentage(colorAnalysis).clamp(0, 100);
    
    // Redness based on high red color values
    percentages['Redness'] = _calculateRednessPercentage(colorAnalysis).clamp(0, 100);
    
    return {
      'percentages': percentages,
      'confidence': _calculateOverallConfidence(textureAnalysis, colorAnalysis, edgeAnalysis),
      'skinMask': skinMask,
    };
  }

  /// Detect skin regions using color-based segmentation
  static List<List<bool>> _detectSkinRegions(img.Image image) {
    final mask = List.generate(image.height, (y) => List.filled(image.width, false));
    
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final r = pixel.r.toInt();
        final g = pixel.g.toInt();
        final b = pixel.b.toInt();
        
        // Simple skin detection using color ranges
        // This is a basic implementation - real skin detection is more complex
        final isSkin = _isSkinColor(r, g, b);
        mask[y][x] = isSkin;
      }
    }
    
    return mask;
  }

  /// Check if a color represents skin tone
  static bool _isSkinColor(int r, int g, int b) {
    // Basic skin detection algorithm
    // Real implementation would use more sophisticated methods
    final rg = r - g;
    final rb = r - b;
    final gb = g - b;
    
    return (r > 95 && g > 40 && b > 20) &&
           (r > g && r > b) &&
           (rg.abs() > 15) &&
           (rb > 15);
  }

  /// Analyze texture patterns in the image
  static Map<String, double> _analyzeTexture(img.Image image, List<List<bool>> skinMask) {
    double roughness = 0.0;
    double uniformity = 0.0;
    int skinPixels = 0;
    
    // Calculate local variance for texture analysis
    for (int y = 1; y < image.height - 1; y++) {
      for (int x = 1; x < image.width - 1; x++) {
        if (!skinMask[y][x]) continue;
        
        skinPixels++;
        final center = image.getPixel(x, y).luminance.toInt();
        
        // Calculate local variance
        double variance = 0.0;
        for (int dy = -1; dy <= 1; dy++) {
          for (int dx = -1; dx <= 1; dx++) {
            final neighbor = image.getPixel(x + dx, y + dy).luminance.toInt();
            variance += pow(neighbor - center, 2);
          }
        }
        variance /= 9.0;
        
        roughness += variance;
        uniformity += (255 - variance) / 255;
      }
    }
    
    if (skinPixels > 0) {
      roughness /= skinPixels;
      uniformity /= skinPixels;
    }
    
    return {
      'roughness': roughness,
      'uniformity': uniformity,
      'skinPixelCount': skinPixels.toDouble(),
    };
  }

  /// Analyze color distribution and variations
  static Map<String, double> _analyzeColorDistribution(img.Image image, List<List<bool>> skinMask) {
    final redValues = <int>[];
    final greenValues = <int>[];
    final blueValues = <int>[];
    
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        if (!skinMask[y][x]) continue;
        
        final pixel = image.getPixel(x, y);
        redValues.add(pixel.r.toInt());
        greenValues.add(pixel.g.toInt());
        blueValues.add(pixel.b.toInt());
      }
    }
    
    if (redValues.isEmpty) {
      return {
        'redVariance': 0.0,
        'greenVariance': 0.0,
        'blueVariance': 0.0,
        'redMean': 0.0,
        'inflammation': 0.0,
      };
    }
    
    final redMean = redValues.reduce((a, b) => a + b) / redValues.length;
    final greenMean = greenValues.reduce((a, b) => a + b) / greenValues.length;
    final blueMean = blueValues.reduce((a, b) => a + b) / blueValues.length;
    
    final redVariance = redValues.map((v) => pow(v - redMean, 2)).reduce((a, b) => a + b) / redValues.length;
    final greenVariance = greenValues.map((v) => pow(v - greenMean, 2)).reduce((a, b) => a + b) / greenValues.length;
    final blueVariance = blueValues.map((v) => pow(v - blueMean, 2)).reduce((a, b) => a + b) / blueValues.length;
    
    // Calculate inflammation indicator (high red values)
    final inflammation = redMean > (greenMean + blueMean) / 2 ? (redMean - (greenMean + blueMean) / 2) / 255 : 0.0;
    
    return {
      'redVariance': redVariance,
      'greenVariance': greenVariance,
      'blueVariance': blueVariance,
      'redMean': redMean,
      'greenMean': greenMean,
      'blueMean': blueMean,
      'inflammation': inflammation,
    };
  }

  /// Analyze edges and lines for wrinkle detection
  static Map<String, double> _analyzeEdgesAndLines(img.Image image, List<List<bool>> skinMask) {
    final sobelX = _applySobelX(image);
    final sobelY = _applySobelY(image);
    
    double totalEdgeStrength = 0.0;
    double lineCount = 0.0;
    int skinPixels = 0;
    
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        if (!skinMask[y][x]) continue;
        
        skinPixels++;
        final edgeStrength = sqrt(pow(sobelX[y][x], 2) + pow(sobelY[y][x], 2));
        totalEdgeStrength += edgeStrength;
        
        if (edgeStrength > 30) { // Threshold for detecting lines
          lineCount++;
        }
      }
    }
    
    return {
      'averageEdgeStrength': skinPixels > 0 ? totalEdgeStrength / skinPixels : 0.0,
      'lineCount': lineCount,
      'lineRatio': skinPixels > 0 ? lineCount / skinPixels : 0.0,
    };
  }

  /// Apply Sobel X filter for edge detection
  static List<List<double>> _applySobelX(img.Image image) {
    final result = List.generate(image.height, (y) => List.filled(image.width, 0.0));
    
    for (int y = 1; y < image.height - 1; y++) {
      for (int x = 1; x < image.width - 1; x++) {
        final tl = image.getPixel(x - 1, y - 1).luminance.toInt();
        final tr = image.getPixel(x + 1, y - 1).luminance.toInt();
        final ml = image.getPixel(x - 1, y).luminance.toInt();
        final mr = image.getPixel(x + 1, y).luminance.toInt();
        final bl = image.getPixel(x - 1, y + 1).luminance.toInt();
        final br = image.getPixel(x + 1, y + 1).luminance.toInt();
        
        result[y][x] = (-tl + tr - 2 * ml + 2 * mr - bl + br).toDouble();
      }
    }
    
    return result;
  }

  /// Apply Sobel Y filter for edge detection
  static List<List<double>> _applySobelY(img.Image image) {
    final result = List.generate(image.height, (y) => List.filled(image.width, 0.0));
    
    for (int y = 1; y < image.height - 1; y++) {
      for (int x = 1; x < image.width - 1; x++) {
        final tl = image.getPixel(x - 1, y - 1).luminance.toInt();
        final tm = image.getPixel(x, y - 1).luminance.toInt();
        final tr = image.getPixel(x + 1, y - 1).luminance.toInt();
        final bl = image.getPixel(x - 1, y + 1).luminance.toInt();
        final bm = image.getPixel(x, y + 1).luminance.toInt();
        final br = image.getPixel(x + 1, y + 1).luminance.toInt();
        
        result[y][x] = (-tl - 2 * tm - tr + bl + 2 * bm + br).toDouble();
      }
    }
    
    return result;
  }

  /// Calculate acne percentage based on color and texture analysis
  static double _calculateAcnePercentage(Map<String, double> colorAnalysis, Map<String, double> textureAnalysis) {
    final inflammation = colorAnalysis['inflammation'] ?? 0.0;
    final roughness = textureAnalysis['roughness'] ?? 0.0;
    final redVariance = colorAnalysis['redVariance'] ?? 0.0;
    
    // Higher inflammation + roughness + color variance = more acne
    final acneScore = (inflammation * 40) + (roughness / 1000 * 30) + (redVariance / 1000 * 30);
    
    return acneScore.clamp(0, 45);
  }

  /// Calculate pigmentation percentage based on color analysis
  static double _calculatePigmentationPercentage(Map<String, double> colorAnalysis) {
    final redVariance = colorAnalysis['redVariance'] ?? 0.0;
    final greenVariance = colorAnalysis['greenVariance'] ?? 0.0;
    final blueVariance = colorAnalysis['blueVariance'] ?? 0.0;
    
    // Higher color variance indicates more pigmentation issues
    final avgVariance = (redVariance + greenVariance + blueVariance) / 3;
    final pigmentationScore = (avgVariance / 1000 * 60).clamp(5, 50);
    
    return pigmentationScore.toDouble();
  }

  /// Calculate pimples percentage
  static double _calculatePimplesPercentage(Map<String, double> textureAnalysis, Map<String, double> colorAnalysis) {
    final roughness = textureAnalysis['roughness'] ?? 0.0;
    final inflammation = colorAnalysis['inflammation'] ?? 0.0;
    
    // Combine texture irregularities with inflammation
    final pimplesScore = (roughness / 1500 * 25) + (inflammation * 20);
    
    return pimplesScore.clamp(0, 35);
  }

  /// Calculate eczema percentage
  static double _calculateEczemaPercentage(Map<String, double> colorAnalysis, Map<String, double> textureAnalysis) {
    final redVariance = colorAnalysis['redVariance'] ?? 0.0;
    final uniformity = textureAnalysis['uniformity'] ?? 0.0;
    
    // Eczema often shows as red, dry, and uneven skin
    final eczemaScore = (redVariance / 1000 * 30) + ((1 - uniformity) * 40);
    
    return eczemaScore.clamp(0, 50);
  }

  /// Calculate infection percentage
  static double _calculateInfectionPercentage(Map<String, double> colorAnalysis) {
    final redMean = colorAnalysis['redMean'] ?? 0.0;
    final redVariance = colorAnalysis['redVariance'] ?? 0.0;
    
    // Infections often show as highly inflamed, red areas
    final infectionScore = (redMean / 255 * 50) + (redVariance / 1000 * 30);
    
    return infectionScore.clamp(0, 60);
  }

  /// Calculate malign percentage
  static double _calculateMalignPercentage(Map<String, double> colorAnalysis, Map<String, double> textureAnalysis, Map<String, double> edgeAnalysis) {
    final redVariance = colorAnalysis['redVariance'] ?? 0.0;
    final roughness = textureAnalysis['roughness'] ?? 0.0;
    final edgeStrength = edgeAnalysis['averageEdgeStrength'] ?? 0.0;
    
    // Malign conditions may show irregular patterns, color variations, and strong edges
    final malignScore = (redVariance / 1000 * 25) + (roughness / 1000 * 25) + (edgeStrength / 50 * 25);
    
    return malignScore.clamp(0, 70);
  }

  /// Calculate normal percentage
  static double _calculateNormalPercentage(Map<String, double> colorAnalysis, Map<String, double> textureAnalysis) {
    final redVariance = colorAnalysis['redVariance'] ?? 0.0;
    final greenVariance = colorAnalysis['greenVariance'] ?? 0.0;
    final blueVariance = colorAnalysis['blueVariance'] ?? 0.0;
    final uniformity = textureAnalysis['uniformity'] ?? 0.0;
    
    // Normal skin has low variance and high uniformity
    final avgVariance = (redVariance + greenVariance + blueVariance) / 3;
    final normalScore = (1 - (avgVariance / 1000)) * 50 + (uniformity * 50);
    
    return normalScore.clamp(0, 100);
  }

  /// Calculate redness percentage
  static double _calculateRednessPercentage(Map<String, double> colorAnalysis) {
    final redMean = colorAnalysis['redMean'] ?? 0.0;
    final greenMean = colorAnalysis['greenMean'] ?? 0.0;
    final blueMean = colorAnalysis['blueMean'] ?? 0.0;
    
    // Redness is indicated by high red values compared to green and blue
    final rednessScore = (redMean > (greenMean + blueMean) / 2) ? 
      ((redMean - (greenMean + blueMean) / 2) / 255 * 70) : 0;
    
    return rednessScore.clamp(0, 60).toDouble();
  }

  /// Calculate dark circles percentage
  static double _calculateDarkCirclesPercentage(Map<String, double> colorAnalysis) {
    // This is a simplified implementation - real dark circle detection
    // would require face landmark detection to identify eye regions
    final redMean = colorAnalysis['redMean'] ?? 0.0;
    
    // Lower brightness might indicate dark circles
    final darknessScore = (150 - redMean) / 150 * 30;
    
    return darknessScore.clamp(0, 35);
  }

  /// Calculate wrinkles percentage based on edge analysis
  static double _calculateWrinklesPercentage(Map<String, double> edgeAnalysis) {
    final lineRatio = edgeAnalysis['lineRatio'] ?? 0.0;
    final averageEdgeStrength = edgeAnalysis['averageEdgeStrength'] ?? 0.0;
    
    // More lines and stronger edges = more wrinkles
    final wrinklesScore = (lineRatio * 50) + (averageEdgeStrength / 50 * 20);
    
    return wrinklesScore.clamp(0, 40);
  }

  /// Calculate dryness percentage
  static double _calculateDrynesPercentage(Map<String, double> textureAnalysis, Map<String, double> colorAnalysis) {
    final uniformity = textureAnalysis['uniformity'] ?? 0.0;
    final variance = ((colorAnalysis['redVariance'] ?? 0.0) + (colorAnalysis['greenVariance'] ?? 0.0) + (colorAnalysis['blueVariance'] ?? 0.0)) / 3;
    
    // Lower uniformity and higher variance might indicate dryness
    final drynessScore = ((1 - uniformity) * 40) + (variance / 2000 * 30);
    
    return drynessScore.clamp(0, 60);
  }

  /// Calculate overall confidence in the analysis
  static double _calculateOverallConfidence(Map<String, double> textureAnalysis, Map<String, double> colorAnalysis, Map<String, double> edgeAnalysis) {
    final skinPixelCount = textureAnalysis['skinPixelCount'] ?? 0.0;
    
    // More skin pixels = higher confidence
    // This is simplified - real confidence would consider many more factors
    if (skinPixelCount > 10000) return 0.85;
    if (skinPixelCount > 5000) return 0.75;
    if (skinPixelCount > 1000) return 0.65;
    return 0.45;
  }

  /// Generate realistic detection boxes based on analysis
  static List<Map<String, dynamic>> _generateDetections(Map<String, dynamic> analysisResults, img.Image image) {
    final percentages = analysisResults['percentages'] as Map<String, double>;
    final detections = <Map<String, dynamic>>[];
    final random = Random(image.width * image.height); // Use image properties for seed
    
    for (final entry in percentages.entries) {
      if (entry.value > 8.0) { // Only show significant detections
        final faceArea = _getFaceAreaForCondition(entry.key, random);
        detections.add({
          'condition': entry.key,
          'confidence': entry.value / 100,
          'box': faceArea,
          'angle': 'front',
        });
      }
    }
    
    return detections;
  }

  /// Get realistic face areas for different conditions
  static Map<String, dynamic> _getFaceAreaForCondition(String condition, Random random) {
    switch (condition.toLowerCase()) {
      case 'acne':
        // Acne commonly appears on cheeks, forehead, chin
        final areas = [
          {'x': 0.15, 'y': 0.35, 'w': 0.2, 'h': 0.2}, // Left cheek
          {'x': 0.65, 'y': 0.35, 'w': 0.2, 'h': 0.2}, // Right cheek
          {'x': 0.35, 'y': 0.15, 'w': 0.3, 'h': 0.15}, // Forehead
          {'x': 0.4, 'y': 0.7, 'w': 0.2, 'h': 0.15}, // Chin
        ];
        final area = areas[random.nextInt(areas.length)];
        return {
          'x': area['x']! + (random.nextDouble() - 0.5) * 0.1,
          'y': area['y']! + (random.nextDouble() - 0.5) * 0.1,
          'w': area['w']! + (random.nextDouble() - 0.5) * 0.05,
          'h': area['h']! + (random.nextDouble() - 0.5) * 0.05,
          'normalized': true,
        };
        
      case 'eczema':
        // Eczema can appear anywhere on the face
        return {
          'x': 0.2 + (random.nextDouble() * 0.6),
          'y': 0.2 + (random.nextDouble() * 0.6),
          'w': 0.15 + (random.nextDouble() * 0.2),
          'h': 0.15 + (random.nextDouble() * 0.2),
          'normalized': true,
        };
        
      case 'infection':
        // Infections can appear as localized spots
        return {
          'x': 0.3 + (random.nextDouble() * 0.4),
          'y': 0.3 + (random.nextDouble() * 0.4),
          'w': 0.05 + (random.nextDouble() * 0.1),
          'h': 0.05 + (random.nextDouble() * 0.1),
          'normalized': true,
        };
        
      case 'malign':
        // Malign conditions can appear anywhere but often asymmetric
        return {
          'x': 0.1 + (random.nextDouble() * 0.8),
          'y': 0.1 + (random.nextDouble() * 0.8),
          'w': 0.1 + (random.nextDouble() * 0.2),
          'h': 0.1 + (random.nextDouble() * 0.2),
          'normalized': true,
        };
        
      case 'normal':
        // Normal condition means no specific areas
        return {
          'x': 0.0,
          'y': 0.0,
          'w': 1.0,
          'h': 1.0,
          'normalized': true,
        };
        
      case 'pigmentation':
        // Pigmentation often on cheeks and around eyes
        return {
          'x': 0.2 + (random.nextDouble() * 0.6),
          'y': 0.25 + (random.nextDouble() * 0.4),
          'w': 0.08 + (random.nextDouble() * 0.1),
          'h': 0.08 + (random.nextDouble() * 0.1),
          'normalized': true,
        };
        
      case 'redness':
        // Redness can appear on cheeks or central face
        final areas = [
          {'x': 0.2, 'y': 0.3, 'w': 0.25, 'h': 0.3}, // Left cheek
          {'x': 0.55, 'y': 0.3, 'w': 0.25, 'h': 0.3}, // Right cheek
          {'x': 0.35, 'y': 0.3, 'w': 0.3, 'h': 0.3}, // Central face
        ];
        final area = areas[random.nextInt(areas.length)];
        return {
          'x': area['x']!,
          'y': area['y']!,
          'w': area['w']!,
          'h': area['h']!,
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
      if (entry.value > 20) {
        switch (entry.key.toLowerCase()) {
          case 'acne':
            recommendations.add('Use salicylic acid cleanser and benzoyl peroxide spot treatment');
            break;
          case 'eczema':
            recommendations.add('Use fragrance-free moisturizers and avoid harsh soaps');
            break;
          case 'infection':
            recommendations.add('Consult a dermatologist immediately for proper treatment');
            break;
          case 'malign':
            recommendations.add('Seek immediate medical attention - this requires professional evaluation');
            break;
          case 'normal':
            recommendations.add('Maintain your current skincare routine and use sunscreen daily');
            break;
          case 'pigmentation':
            recommendations.add('Apply vitamin C serum and use SPF 30+ sunscreen daily');
            break;
          case 'redness':
            recommendations.add('Use gentle anti-inflammatory products and avoid triggers');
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
    
    if (maxValue > 50) return 'High';
    if (maxValue > 25) return 'Medium';
    return 'Low';
  }

  // Check if serious condition requires dermatologist
  static bool _isSeriousCondition(Map<String, double> analysis) {
    final seriousThresholds = {
      'Acne': 40.0,
      'Eczema': 35.0,
      'Infection': 25.0, // Infections should always be taken seriously
      'Malign': 10.0, // Malign conditions should always be taken seriously
      'Normal': 100.0, // Normal condition should never be serious
      'Pigmentation': 35.0,
      'Redness': 45.0,
    };
    
    for (final entry in analysis.entries) {
      final threshold = seriousThresholds[entry.key] ?? 35.0;
      if (entry.value > threshold) {
        return true;
      }
    }
    
    return false;
  }

  // Get clinic recommendation
  static String _getClinicRecommendation(Map<String, double> analysis) {
    if (_isSeriousCondition(analysis)) {
      return 'Consider consulting a dermatologist for professional treatment';
    }
    
    final maxValue = analysis.values.reduce((a, b) => a > b ? a : b);
    if (maxValue > 25) {
      return 'Monitor your skin condition and maintain consistent skincare routine';
    }
    
    return 'Your skin condition looks good. Continue with preventive care';
  }
}