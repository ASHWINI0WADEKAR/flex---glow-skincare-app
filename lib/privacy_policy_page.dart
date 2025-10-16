import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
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
                      "Privacy Policy",
                      style: TextStyle(
                        color: Color(0xFF6F4E37),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Privacy Policy Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Container(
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
                            Icon(Icons.privacy_tip, color: Color(0xFF8B5A3C), size: 28),
                            const SizedBox(width: 12),
                            Text(
                              "Your Privacy Matters",
                              style: TextStyle(
                                color: Color(0xFF6F4E37),
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        
                        Text(
                          "Last updated: ${DateTime.now().toString().split(' ')[0]}",
                          style: TextStyle(
                            color: Color(0xFF8B5A3C),
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        _buildSection(
                          "Photo Storage & Privacy",
                          "Your photos and skin analysis images are stored securely within the Flex & Glow application. We want to assure you that:\n\n• All photos remain private to your account only\n• Photos are NOT shared with third parties\n• Images are NOT used for marketing purposes\n• Your photos are NOT accessible to other users\n• All data is encrypted and stored locally on your device\n• We do not upload your photos to external servers without your explicit consent\n\nYour skin analysis photos are used solely for providing personalized skincare recommendations and tracking your progress over time.",
                          Icons.photo_camera,
                        ),
                        
                        _buildSection(
                          "Data Collection",
                          "We collect the following information to provide you with the best skincare experience:\n\n• Account information (name, email, phone)\n• Skin analysis results and photos\n• App usage patterns and preferences\n• Device information for app optimization\n\nAll data is collected with your consent and is used exclusively to improve your skincare journey.",
                          Icons.data_usage,
                        ),
                        
                        _buildSection(
                          "How We Use Your Information",
                          "Your information is used to:\n\n• Provide personalized skincare recommendations\n• Track your skin improvement progress\n• Send you relevant skincare tips and reminders\n• Improve app functionality and user experience\n• Ensure account security and prevent fraud\n\nWe never sell your personal information to third parties.",
                          Icons.how_to_reg,
                        ),
                        
                        _buildSection(
                          "Data Security",
                          "We implement industry-standard security measures:\n\n• End-to-end encryption for sensitive data\n• Secure authentication protocols\n• Regular security audits and updates\n• Limited access to personal information\n• Secure data transmission protocols\n\nYour trust is important to us, and we work continuously to protect your privacy.",
                          Icons.security,
                        ),
                        
                        _buildSection(
                          "Your Rights",
                          "You have the right to:\n\n• Access your personal data\n• Correct inaccurate information\n• Delete your account and data\n• Export your data\n• Opt-out of non-essential communications\n• Request data portability\n\nTo exercise these rights, contact us through the app settings or email support.",
                          Icons.account_circle,
                        ),
                        
                        _buildSection(
                          "Third-Party Services",
                          "We may use trusted third-party services for:\n\n• Authentication (Firebase Auth)\n• Cloud storage (with encryption)\n• Analytics (anonymized data only)\n• Push notifications\n\nThese services are bound by strict privacy agreements and cannot access your photos or personal skincare data.",
                          Icons.cloud,
                        ),
                        
                        _buildSection(
                          "Contact Us",
                          "If you have any questions about this Privacy Policy or your data:\n\n• Email: privacy@flexglow.com\n• In-app support: Settings > Help & Support\n• Response time: Within 48 hours\n\nWe're committed to transparency and will address any privacy concerns promptly.",
                          Icons.contact_support,
                        ),
                        
                        const SizedBox(height: 20),
                        
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Color(0xFFE8F5E8),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.green.withOpacity(0.3)),
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.verified_user, color: Colors.green, size: 32),
                              const SizedBox(height: 8),
                              Text(
                                "Privacy Commitment",
                                style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Your photos and personal data are safe with us. We prioritize your privacy above all else and will never compromise your trust.",
                                style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildSection(String title, String content, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Color(0xFF8B5A3C), size: 20),
              const SizedBox(width: 8),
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
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(
              color: Color(0xFF6F4E37),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
