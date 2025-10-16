import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatbotPage extends StatefulWidget {
  @override
  _ChatbotPageState createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<ChatMessage> _messages = [];
  String? _userSkinType;
  Map<String, double> _skinAnalysisResults = {};

  @override
  void initState() {
    super.initState();
    // Add welcome message
    _messages.add(ChatMessage(
      text: "Hello! I'm your AI Skin Assistant. I can help you with:\n\n• Skincare advice based on your analysis\n• Product recommendations\n• Home remedies and natural treatments\n• Find nearby dermatology clinics\n\nWhat would you like to know about your skin today?",
      isUser: false,
      timestamp: DateTime.now(),
    ));
    
    // Load user skin type and analysis results
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userSkinType = prefs.getString('skin_type') ?? 'Unknown';
    });
    
    // Load skin analysis results
    await _loadAnalysisResults();
  }

  Future<void> _loadAnalysisResults() async {
    final prefs = await SharedPreferences.getInstance();
    final analysisResults = <String, double>{};
    
    // Load all skin condition percentages
    final keys = prefs.getKeys();
    for (final key in keys) {
      if (key.startsWith('skin_condition_')) {
        final value = prefs.getDouble(key);
        if (value != null) {
          final condition = key.replaceFirst('skin_condition_', '');
          analysisResults[condition] = value;
        }
      }
    }
    
    setState(() {
      _skinAnalysisResults = analysisResults;
    });
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final userMessage = _messageController.text.trim();
    setState(() {
      _messages.add(ChatMessage(
        text: userMessage,
        isUser: true,
        timestamp: DateTime.now(),
      ));
    });

    _messageController.clear();
    _scrollToBottom();

    // Simulate AI response (replace with actual AI integration)
    Future.delayed(Duration(seconds: 1), () {
      setState(() {
        _messages.add(ChatMessage(
          text: _generateAIResponse(userMessage),
          isUser: false,
          timestamp: DateTime.now(),
        ));
      });
      _scrollToBottom();
    });
  }

  String _generateAIResponse(String userMessage) {
    final message = userMessage.toLowerCase();
    
    // Enhanced AI responses with doctor-verified routines based on skin type and analysis
    if (message.contains('acne') || message.contains('pimple')) {
      return _generateAcneResponse();
    } else if (message.contains('pigment') || message.contains('dark spot')) {
      return _generatePigmentationResponse();
    } else if (message.contains('oily') || message.contains('greasy')) {
      return _generateOilySkinResponse();
    } else if (message.contains('dry') || message.contains('moisture')) {
      return _generateDrySkinResponse();
    } else if (message.contains('sensitive') || message.contains('irritation')) {
      return _generateSensitiveSkinResponse();
    } else if (message.contains('normal') || message.contains('balanced')) {
      return _generateNormalSkinResponse();
    } else if (message.contains('combination') || message.contains('mixed')) {
      return _generateCombinationSkinResponse();
    } else if (message.contains('dark circles') || message.contains('under eye')) {
      return _generateDarkCirclesResponse();
    } else if (message.contains('wrinkle') || message.contains('aging')) {
      return _generateAgingResponse();
    } else if (message.contains('routine') || message.contains('skincare')) {
      return _generateRoutineResponse();
    } else if (message.contains('analysis') || message.contains('scan') || message.contains('problem')) {
      return _generateAnalysisBasedResponse();
    } else if (message.contains('serious') || message.contains('severe') || message.contains('urgent')) {
      return "🚨 **SERIOUS SKIN CONDITION DETECTED**\n\n**⚠️ IMMEDIATE ACTION REQUIRED:**\n\n1. **Stop using all products** except gentle cleanser\n2. **See a dermatologist within 48 hours**\n3. **Avoid sun exposure**\n4. **Don't pick or squeeze** any lesions\n\n**Find nearby dermatology clinics:**\n• Use the 'Find Clinics' feature in the app\n• Search for 'dermatologist near me'\n• Call emergency if severe reaction\n\n**This is not a substitute for professional medical advice!**\n\nWould you like me to help you find nearby clinics?";
    } else if (message.contains('help') || message.contains('advice')) {
      return "🤖 **AI SKIN ASSISTANT - HERE TO HELP!**\n\nI can assist with:\n\n**📋 Doctor-Verified Routines:**\n• Oily, Dry, Combination, Sensitive, Normal skin\n• Morning & evening routines\n• Weekly treatments\n\n**🛍️ Product Recommendations:**\n• Based on your skin type\n• Budget-friendly options\n• Professional-grade products\n\n**🏠 Home Remedies:**\n• Natural treatments\n• DIY masks\n• Lifestyle tips\n\n**🏥 Serious Conditions:**\n• When to see a dermatologist\n• Find nearby clinics\n• Emergency guidance\n\n**What's your main skin concern today?**";
    } else if (message.contains('product') || message.contains('skincare product') || message.contains('brand')) {
      return _generateProductRecommendations();
    } else if (message.contains('home') || message.contains('natural') || message.contains('remed')) {
      return _generateHomeRemedies();
    } else {
      return "🤔 **I understand you're asking about \"${userMessage}\"**\n\nI can help with:\n\n**Skin Types:** Oily, Dry, Combination, Sensitive, Normal\n**Skin Concerns:** Acne, Aging, Pigmentation, Dark Circles, Wrinkles\n**Routines:** Morning, Evening, Weekly treatments\n**Products:** Cleansers, Moisturizers, Serums, Sunscreens\n**Home Remedies:** Natural treatments and DIY solutions\n\n**Please be more specific about your skin concern, and I'll give you doctor-verified advice!";
    }
  }

  String _generateAcneResponse() {
    String response = "🔴 **ACNE TREATMENT - DOCTOR VERIFIED ROUTINE**\n\n";
    
    // Add personalized recommendations based on skin type
    if (_userSkinType != null && _userSkinType != 'Unknown') {
      response += "**Based on your ${_userSkinType} skin type:**\n";
    }
    
    response += "**Morning Routine:**\n• Gentle gel cleanser\n• Salicylic acid toner (2-3x/week)\n• Niacinamide serum\n• Oil-free moisturizer\n• SPF 30+ sunscreen\n\n**Evening Routine:**\n• Gentle cleanser\n• Benzoyl peroxide spot treatment\n• Lightweight moisturizer\n\n**Weekly:** Clay mask 1-2x\n";
    
    // Add home remedies
    response += "\n**HomeAs Remedies:**\n• Honey and cinnamon mask (anti-bacterial)\n• Green tea compress (anti-inflammatory)\n• Aloe vera gel (soothing)\n• Ice cube massage (reduces swelling)\n\n";
    
    // Add budget-friendly product suggestions
    response += "**Budget-Friendly Products:**\n• CeraVe Foaming Cleanser (~\$12)\n• The Ordinary Niacinamide 10% + Zinc 1% (~\$6)\n• Neutrogena Rapid Clear Stubborn Acne Daily Leave-On Mask (~\$8)\n\n";
    
    response += "**⚠️ Serious acne?** I recommend seeing a dermatologist immediately!\n\nWould you like product recommendations for your skin type?";
    
    return response;
  }

  String _generatePigmentationResponse() {
    String response = "🌞 **PIGMENTATION - DOCTOR VERIFIED TREATMENT**\n\n";
    
    // Add personalized recommendations based on skin type
    if (_userSkinType != null && _userSkinType != 'Unknown') {
      response += "**Based on your ${_userSkinType} skin type:**\n";
    }
    
    response += "**Morning Routine:**\n• Gentle cleanser\n• Vitamin C serum\n• Moisturizer\n• SPF 30+ sunscreen (MOST IMPORTANT!)\n\n**Evening Routine:**\n• Gentle cleanser\n• Niacinamide serum\n• Moisturizer\n\n**Weekly:** Gentle exfoliation (1-2x)\n\n";
    
    // Add home remedies
    response += "**Home Remedies:**\n• Lemon juice (diluted, patch test first)\n• Aloe vera gel\n• Green tea extract\n• Turmeric and honey mask\n\n";
    
    // Add budget-friendly product suggestions
    response += "**Budget-Friendly Products:**\n• The Ordinary Vitamin C Suspension 23% + HA Spheres 2% (~\$7)\n• CeraVe AM Facial Moisturizing Lotion (~\$15)\n• Neutrogena Ultra Sheer Dry-Touch Sunscreen (~\$10)\n\n";
    
    response += "**⚠️ Severe pigmentation?** Consider professional treatments like chemical peels or laser therapy.\n\nAre you using sunscreen daily?";
    
    return response;
  }

  String _generateAnalysisBasedResponse() {
    String response = "📊 **YOUR SKIN ANALYSIS RESULTS**\n\n";
    
    // Add skin type information
    if (_userSkinType != null && _userSkinType != 'Unknown') {
      response += "**Skin Type:** ${_userSkinType}\n\n";
    }
    
    // Add analysis results if available
    if (_skinAnalysisResults.isNotEmpty) {
      response += "**Detected Skin Conditions:**\n";
      final sortedResults = _skinAnalysisResults.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value)); // Sort by percentage (highest first)
      
      for (final entry in sortedResults) {
        final condition = entry.key;
        final percentage = entry.value;
        response += "• ${_formatConditionName(condition)}: ${percentage.toStringAsFixed(1)}%\n";
      }
      response += "\n";
    }
    
    response += "**Personalized Recommendations Based on Your Analysis:**\n\n";
    
    // Add product recommendations based on detected conditions
    if (_skinAnalysisResults.isNotEmpty) {
      response += "🛍️ **PRODUCT RECOMMENDATIONS:**\n";
      
      // Recommend products for the highest scoring conditions
      final sortedResults = _skinAnalysisResults.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      
      for (final entry in sortedResults.take(3)) {
        final condition = entry.key;
        final percentage = entry.value;
        if (percentage > 10) { // Only recommend for conditions with >10% confidence
          response += _getProductRecommendationsForCondition(condition);
        }
      }
      
      response += "\n";
    }
    
    // Add general advice based on common skin concerns
    response += "🧴 **GENERAL SKINCARE TIPS:**\n• Cleanse twice daily with a gentle cleanser\n• Apply sunscreen every morning (SPF 30+)\n• Stay hydrated (8+ glasses of water daily)\n• Get 7-8 hours of sleep\n• Eat a balanced diet rich in antioxidants\n\n";
    
    // Add home remedies section
    response += "🏠 **HOME REMEDIES FOR ALL SKIN TYPES:**\n• Oatmeal face mask (soothing for all skin types)\n• Green tea toner (antioxidant properties)\n• Honey mask (natural antibacterial)\n• Cucumber slices (hydrating for eyes)\n• Coconut oil (for very dry skin - patch test first)\n\n";
    
    response += "Would you like:\n• 🛍️ Product recommendations for these conditions?\n• 🏠 Home remedies and natural treatments?\n• 📋 A personalized skincare routine?";
    
    return response;
  }

  String _formatConditionName(String condition) {
    // Format condition names to be more readable
    switch (condition.toLowerCase()) {
      case 'acne':
        return 'Acne';
      case 'eczema':
        return 'Eczema';
      case 'infection':
        return 'Infection';
      case 'malign':
        return 'Abnormality';
      case 'normal':
        return 'Normal';
      case 'pigmentation':
        return 'Pigmentation';
      case 'redness':
        return 'Redness';
      default:
        return condition[0].toUpperCase() + condition.substring(1);
    }
  }

  String _getProductRecommendationsForCondition(String condition) {
    switch (condition.toLowerCase()) {
      case 'acne':
        return "\n**For Acne (${_skinAnalysisResults[condition]?.toStringAsFixed(1)}%):**\n• CeraVe Foaming Cleanser (~\$12)\n• The Ordinary Niacinamide 10% + Zinc 1% (~\$6)\n• Neutrogena Rapid Clear Stubborn Acne Daily Leave-On Mask (~\$8)\n• Differin Gel Adapalene Gel 0.1% (~\$15)\n";
      case 'pigmentation':
        return "\n**For Pigmentation (${_skinAnalysisResults[condition]?.toStringAsFixed(1)}%):**\n• The Ordinary Vitamin C Suspension 23% + HA Spheres 2% (~\$7)\n• CeraVe AM Facial Moisturizing Lotion (~\$15)\n• Neutrogena Ultra Sheer Dry-Touch Sunscreen (~\$10)\n• The Ordinary Alpha Arbutin 2% + HA (~\$9)\n";
      case 'redness':
        return "\n**For Redness (${_skinAnalysisResults[condition]?.toStringAsFixed(1)}%):**\n• La Roche-Posay Toleriane Double Repair Face Moisturizer (~\$20)\n• Aveeno Ultra-Calming Foaming Cleanser (~\$10)\n• The Ordinary Azelaic Acid Suspension 10% (~\$8)\n• Cetaphil Redness Relieving Night Moisturizer (~\$18)\n";
      case 'dryness':
        return "\n**For Dryness (${_skinAnalysisResults[condition]?.toStringAsFixed(1)}%):**\n• CeraVe Moisturizing Cream (~\$15)\n• The Ordinary Hyaluronic Acid 2% + B5 (~\$8)\n• Vaseline Intensive Care Advanced Repair Lotion (~\$6)\n• Neutrogena Hydro Boost Water Gel (~\$18)\n";
      case 'wrinkles':
        return "\n**For Wrinkles (${_skinAnalysisResults[condition]?.toStringAsFixed(1)}%):**\n• The Ordinary Retinol 0.2% in Squalane (~\$6)\n• Olay Regenerist Micro-Sculpting Cream (~\$25)\n• Neutrogena Rapid Wrinkle Repair Serum (~\$20)\n• CeraVe Skin Renewing Night Cream (~\$18)\n";
      case 'dark_circles':
        return "\n**For Dark Circles (${_skinAnalysisResults[condition]?.toStringAsFixed(1)}%):**\n• The Ordinary Caffeine Solution 5% + EGCG (~\$6)\n• Kiehl's Creamy Eye Treatment with Avocado (~\$35)\n• Olay Eyes Ultimate Eye Cream (~\$25)\n• Neutrogena Hydro Boost Eye Gel-Cream (~\$18)\n";
      default:
        return "\n**For ${_formatConditionName(condition)} (${_skinAnalysisResults[condition]?.toStringAsFixed(1)}%):**\n• Gentle cleanser suitable for your skin type\n• Moisturizer with SPF\n• Consult with a dermatologist for specific treatments\n";
    }
  }

  String _generateOilySkinResponse() {
    return "🟡 **OILY SKIN - DOCTOR VERIFIED ROUTINE**\n\n**Cleanser:** Gel-based, oil-free\n**Moisturizer:** Lightweight, non-comedogenic\n**Sunscreen:** Matte-finish SPF 30+\n**Routine:** Cleanse twice daily, avoid over-washing, use clay masks 1-2x weekly\n\n**Product Suggestions:**\n• CeraVe Foaming Facial Cleanser\n• The Ordinary Niacinamide 10% + Zinc 1%\n• Neutrogena Oil-Free Moisturizer\n\n**Home Remedies:**\n• Green tea toner\n• Honey mask weekly\n• Ice cube massage for pores\n\nNeed specific product recommendations?";
  }

  String _generateDrySkinResponse() {
    return "🔵 **DRY SKIN - DOCTOR VERIFIED ROUTINE**\n\n**Cleanser:** Cream-based or hydrating\n**Moisturizer:** Thick cream with hyaluronic acid and ceramides\n**Sunscreen:** Moisturizing SPF 30+\n**Routine:** Apply moisturizer while skin is damp, avoid hot water, use overnight masks 2-3x a week\n\n**Product Suggestions:**\n• CeraVe Hydrating Cleanser\n• The Ordinary Hyaluronic Acid 2% + B5\n• La Roche-Posay Toleriane Double Repair\n\n**Home Remedies:**\n• Oatmeal face mask\n• Coconut oil (patch test first)\n• Humidifier in bedroom\n\nWhat's your current hydration routine?";
  }

  String _generateSensitiveSkinResponse() {
    return "🟢 **SENSITIVE SKIN - DOCTOR VERIFIED ROUTINE**\n\n**Cleanser:** Fragrance-free, gentle formula\n**Moisturizer:** Soothing ingredients like aloe vera, colloidal oatmeal\n**Sunscreen:** Mineral-based SPF 30+\n**Routine:** Do patch tests, avoid harsh exfoliants, use barrier creams if needed\n\n**Product Suggestions:**\n• Vanicream Gentle Facial Cleanser\n• Aveeno Calm + Restore Oat Gel Moisturizer\n• EltaMD UV Clear Broad-Spectrum SPF 46\n\n**Home Remedies:**\n• Aloe vera gel\n• Chamomile tea compress\n• Oatmeal bath\n\n**⚠️ Severe irritation?** Consider seeing a dermatologist!\n\nWhat's causing your sensitivity?";
  }

  String _generateNormalSkinResponse() {
    return "🟣 **NORMAL SKIN - DOCTOR VERIFIED ROUTINE**\n\n**Cleanser:** Mild foaming or gel cleanser\n**Moisturizer:** Balanced hydrating formula\n**Sunscreen:** SPF 30+\n**Routine:** Maintain routine, hydrate well, weekly exfoliation\n\n**Product Suggestions:**\n• Cetaphil Daily Facial Cleanser\n• Olay Regenerist Micro-Sculpting Cream\n• EltaMD UV Daily Broad-Spectrum SPF 40\n\n**Home Remedies:**\n• Green tea toner\n• Honey and yogurt mask\n• Rose water mist\n\nYou're lucky to have normal skin! Focus on prevention and maintenance.";
  }

  String _generateCombinationSkinResponse() {
    return "🟠 **COMBINATION SKIN - DOCTOR VERIFIED ROUTINE**\n\n**Cleanser:** Gel-based for T-zone, gentle formula for dry areas\n**Moisturizer:** Dual-approach — light for oily zones, cream for dry areas\n**Sunscreen:** Non-greasy SPF 30+\n**Routine:** Treat areas differently (multi-masking), balance hydration and oil control\n\n**Product Suggestions:**\n• CeraVe Foaming Facial Cleanser (T-zone)\n• CeraVe Hydrating Cleanser (dry areas)\n• The Ordinary Niacinamide 10% + Zinc 1%\n\n**Home Remedies:**\n• Clay mask on T-zone\n• Hydrating mask on cheeks\n• Green tea toner\n\nThis is the most common skin type! Need help with multi-masking?";
  }

  String _generateDarkCirclesResponse() {
    return "👁️ **DARK CIRCLES - DOCTOR VERIFIED TREATMENT**\n\n**Causes:** Genetics, lack of sleep, allergies, sun exposure\n\n**Treatment Routine:**\n• Caffeine eye cream (morning)\n• Retinol eye cream (evening)\n• SPF 30+ eye cream\n• Cold compress daily\n\n**Home Remedies:**\n• Cucumber slices (10 minutes)\n• Cold tea bags\n• Almond oil massage\n• 7-8 hours sleep\n\n**⚠️ Persistent dark circles?** May need dermatologist consultation for professional treatments like fillers or laser therapy.\n\nHow many hours of sleep do you get?";
  }

  String _generateAgingResponse() {
    return "⏰ **ANTI-AGING - DOCTOR VERIFIED ROUTINE**\n\n**Morning Routine:**\n• Gentle cleanser\n• Vitamin C serum\n• Eye cream\n• Moisturizer\n• SPF 30+ sunscreen\n\n**Evening Routine:**\n• Gentle cleanser\n• Retinol (start slowly)\n• Eye cream\n• Night moisturizer\n\n**Weekly:** Gentle exfoliation\n\n**Home Remedies:**\n• Green tea toner\n• Rosehip oil\n• Face massage\n• Stay hydrated\n\n**⚠️ Deep wrinkles?** Consider professional treatments like Botox, fillers, or laser therapy.\n\nWhat's your current age range?";
  }

  String _generateRoutineResponse() {
    String response = "💆‍♀️ **PERSONALIZED SKINCARE ROUTINE**\n\n";
    
    if (_userSkinType != null && _userSkinType != 'Unknown') {
      response += "Based on your ${_userSkinType} skin type:\n\n";
    }
    
    response += "I can create a custom routine based on your:\n• Skin type (oily, dry, combination, sensitive, normal)\n• Skin concerns (acne, aging, pigmentation, etc.)\n• Budget and preferences\n\n**Basic Routine for Everyone:**\n1. Cleanser (morning & evening)\n2. Moisturizer (morning & evening)\n3. Sunscreen (morning)\n\n**Tell me your skin type and main concerns, and I'll give you a doctor-verified routine!";
    
    return response;
  }

  String _generateProductRecommendations() {
    String response = "🛍️ **SKIN CARE PRODUCT RECOMMENDATIONS**\n\n";
    
    response += "I can recommend products based on:\n• Your skin type (${_userSkinType ?? 'not specified'})\n• Your specific skin concerns\n• Your budget\n\n**Popular Categories:**\n• Cleansers\n• Toners\n• Serums\n• Moisturizers\n• Sunscreens\n• Treatments\n\n**Budget Options:**\n• Drugstore brands (CeraVe, Cetaphil, Neutrogena)\n• Mid-range (The Ordinary, Paula's Choice)\n• Luxury (La Mer, SK-II, Dr. Dennis Gross)\n\n**What specific product category are you looking for?**";
    
    return response;
  }

  String _generateHomeRemedies() {
    String response = "🏠 **NATURAL HOME REMEDIES**\n\n";
    
    response += "Try these doctor-approved natural remedies:\n\n**Universal Remedies:**\n• Aloe vera gel (soothing for all skin types)\n• Honey mask (natural antibacterial)\n• Oatmeal face mask (gentle exfoliation)\n• Green tea toner (antioxidant properties)\n• Cucumber slices (hydrating for eyes)\n\n**For Specific Concerns:**\n• **Acne:** Tea tree oil (diluted), turmeric mask\n• **Dryness:** Coconut oil (patch test first), avocado mask\n• **Aging:** Egg white mask, vitamin E oil\n• **Pigmentation:** Lemon juice (diluted), potato slices\n\n**⚠️ Always do a patch test before trying new remedies!**\n\n**Which skin concern would you like home remedies for?**";
    
    return response;
  }

  void _scrollToBottom() {
    Future.delayed(Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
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
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF8B5A3C), Color(0xFFCB997E)],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.smart_toy, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      "AI Skin Assistant",
                      style: TextStyle(
                        color: Color(0xFF6F4E37),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Chat Messages
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      return _buildMessageBubble(_messages[index]);
                    },
                  ),
                ),
              ),

              // Message Input
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFFFAF7F2).withOpacity(0.95),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(color: Color(0xFFCB997E).withOpacity(0.3)),
                        ),
                        child: TextField(
                          controller: _messageController,
                          decoration: InputDecoration(
                            hintText: "Ask me about skincare...",
                            hintStyle: TextStyle(color: Color(0xFF8B5A3C).withOpacity(0.6)),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                          style: TextStyle(color: Color(0xFF6F4E37)),
                          maxLines: null,
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF8B5A3C), Color(0xFFCB997E)],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        onPressed: _sendMessage,
                        icon: Icon(Icons.send, color: Colors.white),
                        style: IconButton.styleFrom(
                          padding: EdgeInsets.all(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF8B5A3C), Color(0xFFCB997E)],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.smart_toy, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: message.isUser 
                    ? Color(0xFF8B5A3C) 
                    : Color(0xFFFAF7F2).withOpacity(0.95),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                  bottomLeft: message.isUser ? Radius.circular(16) : Radius.circular(4),
                  bottomRight: message.isUser ? Radius.circular(4) : Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFFCB997E).withOpacity(0.2),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: TextStyle(
                      color: message.isUser ? Colors.white : Color(0xFF6F4E37),
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${message.timestamp.hour.toString().padLeft(2, '0')}:${message.timestamp.minute.toString().padLeft(2, '0')}",
                    style: TextStyle(
                      color: message.isUser 
                          ? Colors.white.withOpacity(0.7) 
                          : Color(0xFF8B5A3C).withOpacity(0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Color(0xFF8B5A3C),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.person, color: Colors.white, size: 16),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}