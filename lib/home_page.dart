import 'package:flutter/material.dart';
import 'dart:io';
import 'settings_page.dart';
import 'help_page.dart';
import 'login_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Cloud imports removed to keep profile photos on-device only for privacy

class HomePage extends StatefulWidget {
  final String userName;
  final String skinType;
  final String? scanResult; // Example: "Acne = 90%"

  const HomePage({
    Key? key,
    required this.userName,
    required this.skinType,
    this.scanResult,
  }) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Actual skin analysis results from shared preferences
  Map<String, double> skinAnalysis = {};

  // Persisted local profile image path
  String? _profileImagePath;
  // No remote URL: privacy-first local-only storage

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
    _loadSkinAnalysisResults();
  }

  Future<void> _loadSkinAnalysisResults() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final analysisResults = <String, double>{};
      
      // Define all skin conditions to ensure they're always displayed
      final allConditions = [
        'acne', 'eczema', 'infection', 'malign', 'normal', 
        'pigmentation', 'redness', 'pimples', 'dark circles', 
        'wrinkles', 'dryness', 'oiliness'
      ];
      
      // Load all skin condition percentages
      for (final condition in allConditions) {
        final key = 'skin_condition_$condition';
        final value = prefs.getDouble(key);
        analysisResults[condition] = value ?? 0.0; // Show 0% if not found
      }
      
      setState(() {
        skinAnalysis = analysisResults;
      });
    } catch (e) {
      print('Error loading skin analysis results: $e');
      // Fallback to show all conditions with 0% values
      setState(() {
        skinAnalysis = {
          'acne': 0.0,
          'eczema': 0.0,
          'infection': 0.0,
          'malign': 0.0,
          'normal': 0.0,
          'pigmentation': 0.0,
          'redness': 0.0,
          'pimples': 0.0,
          'dark circles': 0.0,
          'wrinkles': 0.0,
          'dryness': 0.0,
          'oiliness': 0.0,
        };
      });
    }
  }

  Future<void> _loadProfileImage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final path = prefs.getString('profile_image_path');
      setState(() {
        _profileImagePath = path;
      });
    } catch (_) {}
  }

  Future<void> _pickProfileImage() async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (image != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('profile_image_path', image.path);
        setState(() {
          _profileImagePath = image.path;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick image: $e')),
      );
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
                    Builder(
                      builder: (context) => IconButton(
                        onPressed: () => Scaffold.of(context).openDrawer(),
                        icon: Icon(Icons.menu, color: Color(0xFF8B5A3C), size: 28),
                        style: IconButton.styleFrom(
                          backgroundColor: Color(0xFFF8F3ED),
                          shape: CircleBorder(),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        "Welcome, ${widget.userName}",
                        style: TextStyle(
                          color: Color(0xFF6F4E37),
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    // Removed logout icon from AppBar as requested
                  ],
                ),
              ),

              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Skin Type Card
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Color(0xFFFAF7F2).withOpacity(0.9),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFFCB997E).withOpacity(0.2),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Color(0xFF8B5A3C).withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.face, color: Color(0xFF8B5A3C), size: 24),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Your Skin Type",
                                    style: TextStyle(
                                      color: Color(0xFF8B5A3C),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    widget.skinType,
                                    style: TextStyle(
                                      color: Color(0xFF6F4E37),
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Skin Analysis Results
                      if (skinAnalysis.isNotEmpty) ...[
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Color(0xFFFAF7F2).withOpacity(0.9),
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
                                  Icon(Icons.analytics, color: Color(0xFF8B5A3C), size: 24),
                                  const SizedBox(width: 12),
                                  Text(
                                    "Skin Analysis Results",
                                    style: TextStyle(
                                      color: Color(0xFF6F4E37),
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Spacer(),
                                  IconButton(
                                    onPressed: _loadSkinAnalysisResults,
                                    icon: Icon(Icons.refresh, color: Color(0xFF8B5A3C)),
                                    tooltip: "Refresh Analysis",
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              ...skinAnalysis.entries.where((entry) => entry.value > 0).map((entry) => Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          _formatConditionName(entry.key),
                                          style: TextStyle(
                                            color: Color(0xFF6F4E37),
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Text(
                                          "${entry.value.toInt()}%",
                                          style: TextStyle(
                                            color: Color(0xFF8B5A3C),
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    LinearProgressIndicator(
                                      value: entry.value / 100,
                                      backgroundColor: Color(0xFFCB997E).withOpacity(0.3),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        _getColorForPercentage(entry.value),
                                      ),
                                      minHeight: 6,
                                    ),
                                  ],
                                ),
                              )).toList(),
                              if (skinAnalysis.values.every((value) => value == 0)) ...[
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Color(0xFF8B5A3C).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(Icons.info, color: Color(0xFF8B5A3C), size: 32),
                                      const SizedBox(height: 8),
                                      Text(
                                        "No skin analysis data available",
                                        style: TextStyle(
                                          color: Color(0xFF8B5A3C),
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "Perform a skin scan to see your analysis results",
                                        style: TextStyle(
                                          color: Color(0xFF8B5A3C),
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                              
                              // AI Chatbot Button (positioned like WhatsApp Meta AI)
                              Container(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.pushNamed(context, '/chatbot');
                                  },
                                  icon: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [Color(0xFF8B5A3C), Color(0xFFCB997E)],
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(Icons.smart_toy, size: 20, color: Colors.white),
                                  ),
                                  label: Text(
                                    "Ask AI Assistant",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Color(0xFFF8F3ED),
                                    foregroundColor: Color(0xFF8B5A3C),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: BorderSide(color: Color(0xFFCB997E).withOpacity(0.5)),
                                    ),
                                    elevation: 2,
                                    padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Bottom Action Bar (compact icons, app palette)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF7F2),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(18),
                    topRight: Radius.circular(18),
                  ),
                  border: Border(
                    top: BorderSide(color: const Color(0xFFCB997E).withOpacity(0.5), width: 1),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFCB997E).withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _bottomIconButton(
                      icon: Icons.self_improvement,
                      onTap: () => Navigator.pushNamed(context, '/face-yoga'),
                      tooltip: 'Face Yoga',
                    ),
                    _bottomIconButton(
                      icon: Icons.camera_alt_outlined,
                      onTap: () => Navigator.pushNamed(context, '/camera'),
                      tooltip: 'Camera Scan',
                      isPrimary: true,
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/profile-update'),
                      onLongPress: _pickProfileImage, // long press to change photo
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.white24,
                            backgroundImage: (_profileImagePath != null)
                                ? FileImage(File(_profileImagePath!))
                                : null,
                            child: (_profileImagePath == null)
                                ? const Icon(Icons.person, size: 20, color: Color(0xFF8B5A3C))
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),


      // Enhanced Drawer
      drawer: Drawer(
        backgroundColor: Color(0xFFFAF7F2),
        child: Column(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF8B5A3C), Color(0xFFCB997E)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 40, color: Color(0xFF8B5A3C)),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.userName,
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Skin Type: ${widget.skinType}",
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildDrawerItem(Icons.home, "Home", () => Navigator.pop(context)),
                  _buildDrawerItem(Icons.analytics, "Progress Tracking", () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/progress');
                  }),
                  // Removed Face Yoga from sidebar as requested
                  _buildDrawerItem(Icons.notifications, "Reminders", () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/reminders');
            }),
                  _buildDrawerItem(Icons.local_hospital, "Find Clinics", () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/nearby-clinics');
                  }),
                  _buildDrawerItem(Icons.tips_and_updates, "Skin Care Tips", () {
                    Navigator.pushNamed(context, '/tips');
                  }),
                  _buildDrawerItem(Icons.info, "About", () {
                    Navigator.pushNamed(context, '/about');
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Color(0xFF8B5A3C), size: 20), // Reduced icon size like Instagram
      title: Text(
        title,
        style: TextStyle(color: Color(0xFF6F4E37), fontWeight: FontWeight.w500, fontSize: 14),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      dense: true, // Makes items more compact like Instagram
    );
  }

  String _formatConditionName(String condition) {
    // Capitalize first letter of each word
    return condition.split(' ').map((word) => 
      word.isEmpty ? '' : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}'
    ).join(' ');
  }

  Color _getColorForPercentage(double percentage) {
    if (percentage < 10) return Colors.green;
    if (percentage < 25) return Colors.orange;
    return Colors.red;
  }

  void _showCameraOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Color(0xFFFAF7F2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Skin Analysis",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6F4E37),
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Icon(Icons.camera_alt, color: Color(0xFF8B5A3C)),
              title: Text("Take Photo", style: TextStyle(color: Color(0xFF6F4E37))),
              onTap: () {
                Navigator.pop(context);
                // TODO: Open camera
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library, color: Color(0xFF8B5A3C)),
              title: Text("Choose from Gallery", style: TextStyle(color: Color(0xFF6F4E37))),
              onTap: () {
                Navigator.pop(context);
                // TODO: Open gallery
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showProfileOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Color(0xFFFAF7F2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Profile Options",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6F4E37),
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Icon(Icons.edit, color: Color(0xFF8B5A3C)),
              title: Text("Edit Profile", style: TextStyle(color: Color(0xFF6F4E37))),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to edit profile
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_camera, color: Color(0xFF8B5A3C)),
              title: Text("Change Profile Picture", style: TextStyle(color: Color(0xFF6F4E37))),
              onTap: () {
                Navigator.pop(context);
                // TODO: Change profile picture
              },
            ),
            ListTile(
              leading: Icon(Icons.quiz, color: Color(0xFF8B5A3C)),
              title: Text("Retake Skin Quiz", style: TextStyle(color: Color(0xFF6F4E37))),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to skin questions
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showChatbotDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFFFAF7F2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.smart_toy, color: Color(0xFF8B5A3C)),
            const SizedBox(width: 12),
            Text(
              "AI Skin Assistant",
              style: TextStyle(color: Color(0xFF6F4E37)),
            ),
          ],
        ),
        content: Text(
          "Hello! I'm your AI skin care assistant. I can help you with personalized skin care advice, analyze your skin concerns, and suggest face yoga exercises.",
          style: TextStyle(color: Color(0xFF6F4E37)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Later", style: TextStyle(color: Color(0xFF8B5A3C))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Navigate to chatbot page
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF8B5A3C),
              foregroundColor: Colors.white,
            ),
            child: Text("Start Chat"),
          ),
        ],
      ),
    );
  }

  // Small bottom bar icon builder
  Widget _bottomIconButton({
    required IconData icon,
    required VoidCallback onTap,
    String? tooltip,
    bool isPrimary = false,
  }) {
    final content = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: isPrimary ? const Color(0xFF8B5A3C) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isPrimary
            ? Border.all(color: const Color(0xFF8B5A3C), width: 1.4)
            : Border.all(color: const Color(0xFFCB997E), width: 1.2),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: 22,
        color: isPrimary ? Colors.white : const Color(0xFF8B5A3C),
      ),
    );

    return Tooltip(
      message: tooltip ?? '',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: content,
      ),
    );
  }
}
