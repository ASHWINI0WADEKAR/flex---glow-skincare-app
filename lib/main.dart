import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Pages
import 'login_page.dart';
import 'signup_page.dart';
import 'skin_question_page.dart';
import 'home_page.dart';
import 'profile_update_page.dart';
import 'settings_page.dart';
import 'help_page.dart';
import 'camera_scan_page.dart';
import 'chatbot_page.dart';
import 'theme_provider.dart';
import 'reminder_page.dart';
import 'progress_tracking_page.dart';
import 'change_password_page.dart';
import 'privacy_policy_page.dart';
import 'reminder_service.dart';
import 'face_yoga_page.dart';
import 'about_page.dart';
import 'nearby_clinics_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Initialize Firebase only if not already initialized
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    print("Firebase init skipped: $e");
  }

  // Initialize reminder service
  try {
    await ReminderService.initialize();
  } catch (e) {
    print("Reminder service init failed: $e");
  }

  // Real-time AI is ready without initialization needed
  print("✨ Real-time AI Skin Detection System Ready!");

  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Flex & Glow',
          debugShowCheckedModeBanner: false,
          theme: themeProvider.lightTheme,
          darkTheme: themeProvider.darkTheme,
          themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          // Open Home if already authenticated; otherwise Login
          home: StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasData && snapshot.data != null) {
                // Logged-in user
                final user = snapshot.data!;
                return FutureBuilder<SharedPreferences>(
                  future: SharedPreferences.getInstance(),
                  builder: (context, prefsSnap) {
                    if (!prefsSnap.hasData) {
                      return const Scaffold(
                        body: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final prefs = prefsSnap.data!;
                    final savedSkinType = prefs.getString('skin_type') ?? 'Unknown';
                    return HomePage(
                      userName: user.displayName ?? 'User',
                      skinType: savedSkinType,
                    );
                  },
                );
              }
              // Not logged in
              return LoginPage();
            },
          ),
          routes: {
            '/signup': (_) => SignUpPage(),
            '/skin-questions': (ctx) {
              final args = ModalRoute.of(ctx)!.settings.arguments as String? ?? "Guest";
              return QuestionPage(userName: args);
            },
            '/home': (ctx) {
              final args = ModalRoute.of(ctx)!.settings.arguments as Map<String, String>?;
              return HomePage(
                userName: args?['userName'] ?? "Guest",
                skinType: args?['skinType'] ?? "Unknown",
              );
            },
            '/profile-update': (_) => ProfileUpdatePage(),
            '/settings': (_) => SettingsPage(),
            '/help': (_) => HelpPage(),
            '/camera': (_) => CameraScanPage(),
            '/chatbot': (_) => ChatbotPage(),
            '/reminders': (_) => ReminderPage(),
            '/progress': (_) => ProgressTrackingPage(),
            '/change-password': (_) => ChangePasswordPage(),
            '/privacy-policy': (_) => PrivacyPolicyPage(),
            '/face-yoga': (_) => FaceYogaPage(),
            '/about': (_) => AboutPage(),
            '/nearby-clinics': (_) => NearbyClinicsPage(),
            },
        );
      },
    );
  }
}

