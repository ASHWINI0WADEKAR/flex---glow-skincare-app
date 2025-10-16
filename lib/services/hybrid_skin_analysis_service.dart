import 'dart:io';
import 'package:flex_glow/services/advanced_skin_analysis_service.dart';
import 'package:flex_glow/services/real_skin_analysis_service.dart';

/// Hybrid Skin Analysis Service that combines multiple analysis methods
/// for the most accurate and reliable skin condition detection
class HybridSkinAnalysisService {
  
  /// Main analysis method that tries real AI first, falls back to advanced CV
  static Future<Map<String, dynamic>> analyzeSkinConditions(File imageFile) async {
    try {
      // First, try to use real AI model if available
      if (RealSkinAnalysisService.isModelLoaded) {
        print('🤖 Using Real AI Model for skin analysis...');
        final aiResult = await RealSkinAnalysisService.analyzeSkin(imageFile);
        
        if (aiResult['success'] == true) {
          // Add metadata about analysis method
          aiResult['analysisMethod'] = 'Real AI Model (TensorFlow Lite)';
          aiResult['isRealAI'] = true;
          return aiResult;
        }
      }
      
      // Fallback to advanced computer vision analysis
      print('🔬 Using Advanced Computer Vision for skin analysis...');
      final cvResult = await AdvancedSkinAnalysisService.analyzeSkinConditions(imageFile);
      
      if (cvResult['success'] == true) {
        cvResult['analysisMethod'] = 'Computer Vision + Image Processing';
        cvResult['isRealAI'] = false;
        cvResult['note'] = 'Using advanced image analysis. For even better accuracy, consider training a custom AI model.';
        return cvResult;
      }
      
      // If both fail, return error
      return {
        'success': false,
        'message': 'All analysis methods failed. Please try with a clearer image.',
        'analysisMethod': 'None',
        'isRealAI': false,
      };
      
    } catch (e) {
      return {
        'success': false,
        'message': 'Analysis error: $e',
        'analysisMethod': 'Error',
        'isRealAI': false,
      };
    }
  }

  /// Initialize AI models (call this during app startup)
  static Future<bool> initializeAIModels() async {
    try {
      print('🚀 Initializing AI models...');
      final success = await RealSkinAnalysisService.initializeModel();
      
      if (success) {
        print('✅ Real AI model loaded successfully');
        return true;
      } else {
        print('⚠️ Real AI model not available, will use computer vision analysis');
        return false;
      }
    } catch (e) {
      print('❌ Failed to initialize AI models: $e');
      return false;
    }
  }

  /// Get information about the current analysis capabilities
  static Map<String, dynamic> getAnalysisCapabilities() {
    return {
      'hasRealAI': RealSkinAnalysisService.isModelLoaded,
      'hasComputerVision': true,
      'supportedConditions': [
        'acne',
        'pigmentation',
        'pimples', 
        'dark_circles',
        'wrinkles',
        'dryness'
      ],
      'aiModelPath': RealSkinAnalysisService.isModelLoaded 
          ? 'assets/models/skin_model.tflite'
          : 'Not loaded',
      'fallbackMethod': 'Advanced Computer Vision Analysis',
    };
  }

  /// Check if real AI detection is available
  static bool get hasRealAI => RealSkinAnalysisService.isModelLoaded;

  /// Check analysis method used in last analysis
  static String getCurrentAnalysisMethod() {
    if (RealSkinAnalysisService.isModelLoaded) {
      return 'Real AI Model';
    } else {
      return 'Computer Vision Analysis';
    }
  }

  /// Dispose of resources
  static void dispose() {
    RealSkinAnalysisService.dispose();
  }
}