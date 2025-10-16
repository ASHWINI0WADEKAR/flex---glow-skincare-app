import 'package:flutter/material.dart';

class HelpPage extends StatelessWidget {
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
                      "Help & FAQ",
                      style: TextStyle(
                        color: Color(0xFF6F4E37),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Help Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Getting Started Section
                      _buildHelpSection(
                        "Getting Started",
                        Icons.play_circle_outline,
                        [
                          _buildHelpItem(
                            "1. Complete Skin Assessment",
                            "Answer the skin questionnaire to determine your skin type and get personalized recommendations.",
                            Icons.quiz,
                          ),
                          _buildHelpItem(
                            "2. Take Skin Photos",
                            "Use the camera feature to capture clear photos of your skin for AI analysis.",
                            Icons.camera_alt,
                          ),
                          _buildHelpItem(
                            "3. View Analysis Results",
                            "Review your skin analysis results and track improvements over time.",
                            Icons.analytics,
                          ),
                          _buildHelpItem(
                            "4. Follow Recommendations",
                            "Get personalized skincare advice and face yoga exercises.",
                            Icons.fitness_center,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Features Section
                      _buildHelpSection(
                        "App Features",
                        Icons.star,
                        [
                          _buildHelpItem(
                            "AI Skin Analysis",
                            "Advanced AI technology analyzes your skin for acne, pigmentation, wrinkles, and other concerns.",
                            Icons.smart_toy,
                          ),
                          _buildHelpItem(
                            "Face Yoga Exercises",
                            "Guided face yoga routines to improve skin tone and reduce signs of aging.",
                            Icons.self_improvement,
                          ),
                          _buildHelpItem(
                            "Progress Tracking",
                            "Monitor your skin improvement journey with detailed analytics and progress charts.",
                            Icons.trending_up,
                          ),
                          _buildHelpItem(
                            "Personalized Tips",
                            "Get customized skincare recommendations based on your skin type and concerns.",
                            Icons.lightbulb,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // FAQ Section
                      _buildHelpSection(
                        "Frequently Asked Questions",
                        Icons.help_outline,
                        [
                          _buildFAQItem(
                            "How accurate is the AI skin analysis?",
                            "Our AI uses advanced machine learning algorithms trained on thousands of skin images. While highly accurate, it should complement, not replace, professional dermatological advice.",
                          ),
                          _buildFAQItem(
                            "How often should I take skin photos?",
                            "For best results, take photos weekly in consistent lighting conditions. This helps track your progress accurately over time.",
                          ),
                          _buildFAQItem(
                            "Can I use the app for all skin types?",
                            "Yes! Our app is designed to work with all skin types and tones. The AI is trained on diverse datasets to ensure accuracy across different ethnicities.",
                          ),
                          _buildFAQItem(
                            "Is my data secure?",
                            "Absolutely. We use industry-standard encryption and never share your personal data or photos with third parties.",
                          ),
                          _buildFAQItem(
                            "How do face yoga exercises help?",
                            "Face yoga can improve circulation, tone facial muscles, and potentially reduce signs of aging when practiced regularly.",
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Tips Section
                      _buildHelpSection(
                        "Photography Tips",
                        Icons.camera_enhance,
                        [
                          _buildHelpItem(
                            "Good Lighting",
                            "Use natural daylight or bright, even lighting. Avoid harsh shadows or direct sunlight.",
                            Icons.wb_sunny,
                          ),
                          _buildHelpItem(
                            "Clean Skin",
                            "Remove makeup and cleanse your face before taking photos for accurate analysis.",
                            Icons.cleaning_services,
                          ),
                          _buildHelpItem(
                            "Consistent Angle",
                            "Take photos from the same angle and distance each time for better progress tracking.",
                            Icons.straighten,
                          ),
                          _buildHelpItem(
                            "Steady Hands",
                            "Keep your phone steady and use the timer function to avoid blurry images.",
                            Icons.timer,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Disclaimer Section
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Color(0xFFFFE5E5),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.red.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.warning, color: Colors.red, size: 24),
                                const SizedBox(width: 12),
                                Text(
                                  "Important Disclaimer",
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "This application is designed to provide general skincare guidance and is not a substitute for professional medical advice. If you have serious skin concerns, persistent issues, or notice any unusual changes in your skin, please consult a qualified dermatologist or healthcare professional.",
                              style: TextStyle(
                                color: Colors.red.shade700,
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Contact Support
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Color(0xFFFAF7F2).withOpacity(0.95),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFFCB997E).withOpacity(0.2),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.support_agent, color: Color(0xFF8B5A3C), size: 24),
                                const SizedBox(width: 12),
                                Text(
                                  "Need More Help?",
                                  style: TextStyle(
                                    color: Color(0xFF6F4E37),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "If you can't find the answer to your question here, our support team is ready to help!",
                              style: TextStyle(
                                color: Color(0xFF6F4E37),
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("Contact support feature coming soon"),
                                    backgroundColor: Color(0xFF8B5A3C),
                                  ),
                                );
                              },
                              icon: Icon(Icons.email, size: 18),
                              label: Text("Contact Support"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF8B5A3C),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHelpSection(String title, IconData icon, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color(0xFFFAF7F2).withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFCB997E).withOpacity(0.2),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Color(0xFF8B5A3C), size: 24),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  color: Color(0xFF6F4E37),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildHelpItem(String title, String description, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Color(0xFF8B5A3C).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Color(0xFF8B5A3C), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Color(0xFF6F4E37),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: Color(0xFF8B5A3C),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: TextStyle(
              color: Color(0xFF6F4E37),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            answer,
            style: TextStyle(
              color: Color(0xFF8B5A3C),
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
