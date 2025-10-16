import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _auth = FirebaseAuth.instance;
  final _google = GoogleSignIn();

  Future<void> _emailLogin() async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
      );

      await cred.user!.reload();
      final user = _auth.currentUser;

      if (user != null && !user.emailVerified) {
        _showEmailVerificationDialog(user);
        return; // stop navigation until verified
      }

      Navigator.pushReplacementNamed(
        context,
        '/skin-questions',
        arguments: cred.user!.displayName ?? cred.user!.email,
      );
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? 'Login failed'),
          backgroundColor: Color(0xFF8B5A3C),
        ),
      );
    }
  }

  void _showEmailVerificationDialog(User user) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFFFAF7F2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.email, color: Color(0xFF8B5A3C)),
            const SizedBox(width: 12),
            Text(
              "Email Verification",
              style: TextStyle(color: Color(0xFF6F4E37)),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Please verify your email address to continue. We've sent a verification link to:",
              style: TextStyle(color: Color(0xFF6F4E37)),
            ),
            const SizedBox(height: 8),
            Text(
              user.email ?? "",
              style: TextStyle(
                color: Color(0xFF8B5A3C),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await user.sendEmailVerification();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Verification email sent!'),
                  backgroundColor: Color(0xFF8B5A3C),
                ),
              );
            },
            child: Text("Resend Email", style: TextStyle(color: Color(0xFF8B5A3C))),
          ),
          ElevatedButton(
            onPressed: () async {
              await user.reload();
              if (user.emailVerified) {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(
                  context,
                  '/skin-questions',
                  arguments: user.displayName ?? user.email,
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Email not verified yet. Please check your inbox.'),
                    backgroundColor: Color(0xFF8B5A3C),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF8B5A3C),
              foregroundColor: Colors.white,
            ),
            child: Text("I've Verified"),
          ),
        ],
      ),
    );
  }

  Future<void> _googleSignIn() async {
    try {
      // Sign out first to force account selection
      await _google.signOut();
      
      // Configure Google Sign-In to show account picker
      final googleUser = await _google.signIn();
      if (googleUser == null) return; // User cancelled
      
      final auth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: auth.idToken,
        accessToken: auth.accessToken,
      );
      final userCred = await _auth.signInWithCredential(credential);

      Navigator.pushReplacementNamed(
        context,
        '/skin-questions',
        arguments: userCred.user!.displayName ?? 'GoogleUser',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Google sign-in failed: ${e.toString()}'),
            backgroundColor: Color(0xFF8B5A3C),
          ),
        );
      }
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
              Color(0xFFF5E6D3), // Light peachy skin tone
              Color(0xFFE8D5C4), // Warm beige
              Color(0xFFDDBEA9), // Deeper skin tone
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Logo/Icon
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Color(0xFFF8F3ED),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFFCB997E).withOpacity(0.3),
                          blurRadius: 15,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.spa,
                      size: 60,
                      color: Color(0xFF8B5A3C),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Welcome Text
                  Text(
                    'Welcome to',
                    style: TextStyle(
                      fontSize: 18,
                      color: Color(0xFF8B5A3C),
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Flex & Glow',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6F4E37),
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Skin Care & Face Yoga',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF8B5A3C),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Login Form Container
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Color(0xFFFAF7F2).withOpacity(0.9),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFFCB997E).withOpacity(0.2),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Email Field
                        TextField(
                          controller: _emailCtrl,
                          style: TextStyle(color: Color(0xFF6F4E37)),
                          decoration: InputDecoration(
                            labelText: 'Email',
                            labelStyle: TextStyle(color: Color(0xFF8B5A3C)),
                            prefixIcon: Icon(Icons.email_outlined, color: Color(0xFF8B5A3C)),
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

                        // Password Field
                        TextField(
                          controller: _passCtrl,
                          obscureText: true,
                          style: TextStyle(color: Color(0xFF6F4E37)),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            labelStyle: TextStyle(color: Color(0xFF8B5A3C)),
                            prefixIcon: Icon(Icons.lock_outline, color: Color(0xFF8B5A3C)),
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
                        const SizedBox(height: 8),

                        // Forgot Password Link
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              final email = _emailCtrl.text.trim();
                              if (email.isNotEmpty) {
                                FirebaseAuth.instance.sendPasswordResetEmail(email: email);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Password reset email sent'),
                                    backgroundColor: Color(0xFF8B5A3C),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Please enter your email first'),
                                    backgroundColor: Color(0xFF8B5A3C),
                                  ),
                                );
                              }
                            },
                            child: Text(
                              'Forgot password?',
                              style: TextStyle(
                                color: Color(0xFF8B5A3C),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Login Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _emailLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF8B5A3C),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 3,
                            ),
                            child: Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Google Sign In Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: _googleSignIn,
                            icon: Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  image: NetworkImage('https://developers.google.com/identity/images/g-logo.png'),
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            label: Text(
                              'Continue with Google',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF8B5A3C),
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFFF8F3ED),
                              foregroundColor: Color(0xFF8B5A3C),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: Color(0xFFCB997E)),
                              ),
                              elevation: 2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Bottom Links
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/signup'),
                    child: Text(
                      'New user? Create account',
                      style: TextStyle(
                        color: Color(0xFF8B5A3C),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
