import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/admin_panel_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const SmartStudyCompanion());
}

class SmartStudyCompanion extends StatelessWidget {
  const SmartStudyCompanion({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Study Companion',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
        ),
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  // Yahan apne Firebase Admin account ka email likhein.
  static const String adminEmail = 'hamzayousafansari@gmail.com';

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final user = snapshot.data;

        // User login nahi hai: Login Screen khol do.
        if (user == null) {
          return const LoginScreen();
        }

        // Admin email match kare: Admin Dashboard khol do.
        final email = user.email?.trim().toLowerCase();

        if (email == adminEmail.toLowerCase()) {
          return const AdminDashboard();
        }

        // Baqi logged-in users: Student Home Screen.
        return const HomeScreen();
      },
    );
  }
}