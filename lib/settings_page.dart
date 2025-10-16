import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'theme_provider.dart';

class SettingsPage extends StatefulWidget {
  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  bool _emailNotifications = true;
  bool _pushNotifications = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  _loadSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('dark_mode') ?? false;
      _notificationsEnabled = prefs.getBool('notifications') ?? true;
      _emailNotifications = prefs.getBool('email_notifications') ?? true;
      _pushNotifications = prefs.getBool('push_notifications') ?? true;
    });
  }

  _saveSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', _isDarkMode);
    await prefs.setBool('notifications', _notificationsEnabled);
    await prefs.setBool('email_notifications', _emailNotifications);
    await prefs.setBool('push_notifications', _pushNotifications);
  }

  _logout() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Color(0xFFFAF7F2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            "Logout",
            style: TextStyle(
              color: Color(0xFF6F4E37),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            "Are you sure you want to logout?",
            style: TextStyle(color: Color(0xFF6F4E37)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Cancel",
                style: TextStyle(color: Color(0xFF8B5A3C)),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text("Logout"),
            ),
          ],
        );
      },
    );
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
                    Text(
                      "Settings",
                      style: TextStyle(
                        color: Color(0xFF6F4E37),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Settings Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Appearance Section
                      _buildSectionCard(
                        "Appearance",
                        Icons.palette,
                        [
                          Consumer<ThemeProvider>(
                            builder: (context, themeProvider, child) {
                              return _buildSwitchTile(
                                "Dark Mode",
                                "Switch between light and dark theme",
                                themeProvider.isDarkMode,
                                (value) {
                                  themeProvider.toggleTheme();
                                },
                              );
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Notifications Section
                      _buildSectionCard(
                        "Notifications",
                        Icons.notifications,
                        [
                          _buildSwitchTile(
                            "Enable Notifications",
                            "Receive app notifications",
                            _notificationsEnabled,
                            (value) {
                              setState(() {
                                _notificationsEnabled = value;
                              });
                              _saveSettings();
                            },
                          ),
                          _buildSwitchTile(
                            "Email Notifications",
                            "Receive notifications via email",
                            _emailNotifications,
                            (value) {
                              setState(() {
                                _emailNotifications = value;
                              });
                              _saveSettings();
                            },
                          ),
                          _buildSwitchTile(
                            "Push Notifications",
                            "Receive push notifications",
                            _pushNotifications,
                            (value) {
                              setState(() {
                                _pushNotifications = value;
                              });
                              _saveSettings();
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Account Section
                      _buildSectionCard(
                        "Account",
                        Icons.account_circle,
                        [
                          _buildActionTile(
                            "Change Password",
                            "Update your account password",
                            Icons.lock,
                            () {
                              Navigator.pushNamed(context, '/change-password');
                            },
                          ),
                          _buildActionTile(
                            "Privacy Policy",
                            "Read our privacy policy",
                            Icons.privacy_tip,
                            () {
                              // Navigate to privacy policy
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Privacy policy feature coming soon"),
                                  backgroundColor: Color(0xFF8B5A3C),
                                ),
                              );
                            },
                          ),
                          _buildActionTile(
                            "Terms of Service",
                            "Read our terms of service",
                            Icons.description,
                            () {
                              // Navigate to terms of service
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Terms of service feature coming soon"),
                                  backgroundColor: Color(0xFF8B5A3C),
                                ),
                              );
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Support Section
                      _buildSectionCard(
                        "Support",
                        Icons.help,
                        [
                          _buildActionTile(
                            "Help & Support",
                            "Get help and view FAQ",
                            Icons.help_outline,
                            () => Navigator.pushNamed(context, '/help'),
                          ),
                          _buildActionTile(
                            "Privacy Policy",
                            "View our privacy policy and data usage",
                            Icons.privacy_tip,
                            () => Navigator.pushNamed(context, '/privacy-policy'),
                          ),
                          _buildActionTile(
                            "Contact Support",
                            "Get in touch with our team",
                            Icons.contact_support,
                            () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Contact support feature coming soon"),
                                  backgroundColor: Color(0xFF8B5A3C),
                                ),
                              );
                            },
                          ),
                          _buildActionTile(
                            "About",
                            "Learn more about Flex & Glow",
                            Icons.info,
                            () => Navigator.pushNamed(context, '/about'),
                          ),
                          _buildActionTile(
                            "Rate App",
                            "Rate us on the app store",
                            Icons.star,
                            () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Rate app feature coming soon"),
                                  backgroundColor: Color(0xFF8B5A3C),
                                ),
                              );
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Logout Button
                      Container(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _logout,
                          icon: Icon(Icons.logout, size: 20),
                          label: Text(
                            "Logout",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                          ),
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

  Widget _buildSectionCard(String title, IconData icon, List<Widget> children) {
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

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Color(0xFF6F4E37),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Color(0xFF8B5A3C),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Color(0xFF8B5A3C),
            activeTrackColor: Color(0xFFCB997E).withOpacity(0.5),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(icon, color: Color(0xFF8B5A3C), size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: Color(0xFF6F4E37),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Color(0xFF8B5A3C),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios, color: Color(0xFFCB997E), size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}