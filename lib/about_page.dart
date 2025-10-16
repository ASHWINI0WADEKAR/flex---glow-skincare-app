import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme_provider.dart';

class AboutPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [
                    Color(0xFF1A1A1A),
                    Color(0xFF2C2C2C),
                    Color(0xFF1A1A1A),
                  ]
                : [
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
                      icon: Icon(
                        Icons.arrow_back,
                        color: isDark ? Color(0xFFCB997E) : Color(0xFF8B5A3C),
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: isDark 
                            ? Color(0xFF2C2C2C) 
                            : Color(0xFFF8F3ED),
                        shape: CircleBorder(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      "About",
                      style: TextStyle(
                        color: isDark ? Color(0xFFE0E0E0) : Color(0xFF6F4E37),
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
                      // App Logo and Title
                      Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: isDark 
                              ? Color(0xFF2C2C2C).withOpacity(0.95) 
                              : Color(0xFFFAF7F2).withOpacity(0.95),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: isDark 
                                  ? Colors.black.withOpacity(0.3)
                                  : Color(0xFFCB997E).withOpacity(0.2),
                              blurRadius: 15,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // App Icon
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: isDark 
                                    ? Color(0xFF1A1A1A) 
                                    : Color(0xFFF8F3ED),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: isDark 
                                        ? Colors.black.withOpacity(0.5)
                                        : Color(0xFFCB997E).withOpacity(0.3),
                                    blurRadius: 10,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.spa,
                                size: 60,
                                color: isDark ? Color(0xFFCB997E) : Color(0xFF8B5A3C),
                              ),
                            ),
                            const SizedBox(height: 24),
                            
                            // App Name
                            Text(
                              'Flex & Glow',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Color(0xFFE0E0E0) : Color(0xFF6F4E37),
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Skin Care & Face Yoga',
                              style: TextStyle(
                                fontSize: 18,
                                color: isDark ? Color(0xFFCB997E) : Color(0xFF8B5A3C),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Version 1.0.0',
                              style: TextStyle(
                                fontSize: 16,
                                color: isDark 
                                    ? Color(0xFFCB997E).withOpacity(0.8) 
                                    : Color(0xFF8B5A3C).withOpacity(0.8),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Description
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: isDark 
                              ? Color(0xFF2C2C2C).withOpacity(0.95) 
                              : Color(0xFFFAF7F2).withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: isDark 
                                  ? Colors.black.withOpacity(0.3)
                                  : Color(0xFFCB997E).withOpacity(0.2),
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
                                Icon(
                                  Icons.info_outline,
                                  color: isDark ? Color(0xFFCB997E) : Color(0xFF8B5A3C),
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  "About the App",
                                  style: TextStyle(
                                    color: isDark ? Color(0xFFE0E0E0) : Color(0xFF6F4E37),
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "Flex & Glow is your comprehensive skincare and wellness companion. Our app combines the power of AI-driven skin analysis with traditional face yoga techniques to help you achieve healthier, more radiant skin.",
                              style: TextStyle(
                                color: isDark ? Color(0xFFE0E0E0) : Color(0xFF6F4E37),
                                fontSize: 16,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Features
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: isDark 
                              ? Color(0xFF2C2C2C).withOpacity(0.95) 
                              : Color(0xFFFAF7F2).withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: isDark 
                                  ? Colors.black.withOpacity(0.3)
                                  : Color(0xFFCB997E).withOpacity(0.2),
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
                                Icon(
                                  Icons.star,
                                  color: isDark ? Color(0xFFCB997E) : Color(0xFF8B5A3C),
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  "Key Features",
                                  style: TextStyle(
                                    color: isDark ? Color(0xFFE0E0E0) : Color(0xFF6F4E37),
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildFeatureItem(
                              "🧴 Personalized Skincare",
                              "Get customized skincare routines based on your skin type",
                              isDark,
                            ),
                            _buildFeatureItem(
                              "🧘‍♀️ Face Yoga Exercises",
                              "Practice guided face yoga sessions for natural anti-aging",
                              isDark,
                            ),
                            _buildFeatureItem(
                              "📸 AI Skin Analysis",
                              "Advanced camera-based skin analysis and recommendations",
                              isDark,
                            ),
                            _buildFeatureItem(
                              "🔔 Smart Reminders",
                              "Never miss your skincare routine with intelligent notifications",
                              isDark,
                            ),
                            _buildFeatureItem(
                              "📊 Progress Tracking",
                              "Monitor your skin health journey with detailed analytics",
                              isDark,
                            ),
                            _buildFeatureItem(
                              "🤖 AI Chatbot",
                              "Get instant answers to your skincare questions",
                              isDark,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Developer Info
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: isDark 
                              ? Color(0xFF2C2C2C).withOpacity(0.95) 
                              : Color(0xFFFAF7F2).withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: isDark 
                                  ? Colors.black.withOpacity(0.3)
                                  : Color(0xFFCB997E).withOpacity(0.2),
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
                                Icon(
                                  Icons.code,
                                  color: isDark ? Color(0xFFCB997E) : Color(0xFF8B5A3C),
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  "Development",
                                  style: TextStyle(
                                    color: isDark ? Color(0xFFE0E0E0) : Color(0xFF6F4E37),
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "Developed with ❤️ using Flutter\n\nBuilt with cutting-edge technology to provide you with the best skincare experience. Our team is dedicated to helping you achieve your skin goals through innovative solutions.",
                              style: TextStyle(
                                color: isDark ? Color(0xFFE0E0E0) : Color(0xFF6F4E37),
                                fontSize: 16,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Contact Info
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: isDark 
                              ? Color(0xFF2C2C2C).withOpacity(0.95) 
                              : Color(0xFFFAF7F2).withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: isDark 
                                  ? Colors.black.withOpacity(0.3)
                                  : Color(0xFFCB997E).withOpacity(0.2),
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
                                Icon(
                                  Icons.contact_mail,
                                  color: isDark ? Color(0xFFCB997E) : Color(0xFF8B5A3C),
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  "Get in Touch",
                                  style: TextStyle(
                                    color: isDark ? Color(0xFFE0E0E0) : Color(0xFF6F4E37),
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "Have questions or feedback? We'd love to hear from you!\n\n📧 Email: support@ashwiniwadekar704.com\n🌐 Website: www.flexandglow.com\n\nFollow us on social media for tips and updates!",
                              style: TextStyle(
                                color: isDark ? Color(0xFFE0E0E0) : Color(0xFF6F4E37),
                                fontSize: 16,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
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

  Widget _buildFeatureItem(String title, String description, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.split(' ')[0], // Emoji
            style: TextStyle(fontSize: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.substring(title.indexOf(' ') + 1), // Title without emoji
                  style: TextStyle(
                    color: isDark ? Color(0xFFE0E0E0) : Color(0xFF6F4E37),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: isDark 
                        ? Color(0xFFCB997E).withOpacity(0.8) 
                        : Color(0xFF8B5A3C).withOpacity(0.8),
                    fontSize: 14,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
