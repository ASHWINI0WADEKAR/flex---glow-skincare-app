import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileUpdatePage extends StatefulWidget {
  @override
  _ProfileUpdatePageState createState() => _ProfileUpdatePageState();
}

class _ProfileUpdatePageState extends State<ProfileUpdatePage> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  
  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _emailController.text = user.email ?? '';
      _nameController.text = user.displayName ?? '';
      
      // Load additional data from Firestore
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        
        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>;
          _phoneController.text = data['phone'] ?? '';
        }
      } catch (e) {
        print('Error loading user data: $e');
      }
    }
  }

  Future<void> _updateProfile() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Name cannot be empty'),
          backgroundColor: Color(0xFF8B5A3C),
        ),
      );
      return;
    }
    // Optional: basic phone validation (allow empty or 8-15 digits)
    final phone = _phoneController.text.trim();
    if (phone.isNotEmpty && !RegExp(r'^[0-9+\-() ]{8,15}$').hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid phone number'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Update display name
        await user.updateDisplayName(_nameController.text.trim());

        // Create or update user doc (merge to avoid missing doc errors)
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
          'name': _nameController.text.trim(),
          'phone': phone,
          'email': user.email,
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true));

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: Color(0xFF8B5A3C),
          ),
        );
        // Optionally refresh fields from Firestore
        await _loadUserData();
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating profile: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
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
                      icon: Icon(Icons.arrow_back, color: Color(0xFF8B5A3C), size: 28),
                      style: IconButton.styleFrom(
                        backgroundColor: Color(0xFFF8F3ED),
                        shape: CircleBorder(),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        "Update Profile",
                        style: TextStyle(
                          color: Color(0xFF6F4E37),
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pushNamed(context, '/settings'),
                      icon: Icon(Icons.settings, color: Color(0xFF8B5A3C), size: 28),
                      style: IconButton.styleFrom(
                        backgroundColor: Color(0xFFF8F3ED),
                        shape: CircleBorder(),
                      ),
                    ),
                  ],
                ),
              ),

              // Profile Form
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Profile Picture Section
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Color(0xFFFAF7F2).withOpacity(0.9),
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
                            Stack(
                              children: [
                                CircleAvatar(
                                  radius: 50,
                                  backgroundColor: Color(0xFF8B5A3C).withOpacity(0.1),
                                  child: Icon(
                                    Icons.person,
                                    size: 60,
                                    color: Color(0xFF8B5A3C),
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Color(0xFF8B5A3C),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.camera_alt,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "Tap to change profile picture",
                              style: TextStyle(
                                color: Color(0xFF8B5A3C),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Form Fields
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Color(0xFFFAF7F2).withOpacity(0.9),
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
                            Text(
                              "Personal Information",
                              style: TextStyle(
                                color: Color(0xFF6F4E37),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Name Field
                            TextField(
                              controller: _nameController,
                              style: TextStyle(color: Color(0xFF6F4E37)),
                              decoration: InputDecoration(
                                labelText: 'Full Name',
                                labelStyle: TextStyle(color: Color(0xFF8B5A3C)),
                                prefixIcon: Icon(Icons.person_outline, color: Color(0xFF8B5A3C)),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Color(0xFFCB997E)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Color(0xFF8B5A3C), width: 2),
                                ),
                                filled: true,
                                fillColor: Color(0xFFF8F3ED),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Email Field (Read-only)
                            TextField(
                              controller: _emailController,
                              enabled: false,
                              style: TextStyle(color: Color(0xFF6F4E37).withOpacity(0.6)),
                              decoration: InputDecoration(
                                labelText: 'Email (Cannot be changed)',
                                labelStyle: TextStyle(color: Color(0xFF8B5A3C).withOpacity(0.6)),
                                prefixIcon: Icon(Icons.email_outlined, color: Color(0xFF8B5A3C).withOpacity(0.6)),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Color(0xFFCB997E).withOpacity(0.5)),
                                ),
                                filled: true,
                                fillColor: Color(0xFFF8F3ED).withOpacity(0.5),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Phone Field
                            TextField(
                              controller: _phoneController,
                              style: TextStyle(color: Color(0xFF6F4E37)),
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                labelText: 'Phone Number',
                                labelStyle: TextStyle(color: Color(0xFF8B5A3C)),
                                prefixIcon: Icon(Icons.phone_outlined, color: Color(0xFF8B5A3C)),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Color(0xFFCB997E)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Color(0xFF8B5A3C), width: 2),
                                ),
                                filled: true,
                                fillColor: Color(0xFFF8F3ED),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Update Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _updateProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF8B5A3C),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 6,
                          ),
                          child: _isLoading
                              ? CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                )
                              : Text(
                                  'Update Profile',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Additional Options
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Color(0xFFFAF7F2).withOpacity(0.9),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFFCB997E).withOpacity(0.1),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              leading: Icon(Icons.quiz, color: Color(0xFF8B5A3C)),
                              title: Text(
                                "Retake Skin Assessment",
                                style: TextStyle(color: Color(0xFF6F4E37), fontWeight: FontWeight.w500),
                              ),
                              trailing: Icon(Icons.arrow_forward_ios, color: Color(0xFF8B5A3C), size: 16),
                              onTap: () {
                                Navigator.pushNamed(context, '/skin-questions');
                              },
                            ),
                            Divider(color: Color(0xFFCB997E).withOpacity(0.3)),
                            ListTile(
                              leading: Icon(Icons.lock_outline, color: Color(0xFF8B5A3C)),
                              title: Text(
                                "Change Password",
                                style: TextStyle(color: Color(0xFF6F4E37), fontWeight: FontWeight.w500),
                              ),
                              trailing: Icon(Icons.arrow_forward_ios, color: Color(0xFF8B5A3C), size: 16),
                              onTap: () {
                                Navigator.pushNamed(context, '/change-password');
                              },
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

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }
}
