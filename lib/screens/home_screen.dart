
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'chatbot_screen.dart';
import 'pdf_notes_screen.dart';
import 'quiz_screen.dart';
import 'planner_screen.dart';
import 'progress_screen.dart';
import 'saved_notes_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<String> _getStudentName() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return 'Student';

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    return doc.data()?['name']?.toString() ??
        user.displayName ??
        'Student';
  }

  Future<void> _logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();

      if (!context.mounted) return;

      Navigator.of(context, rootNavigator: true)
          .popUntil((route) => route.isFirst);
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  void _openScreen(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Text(
          'Smart Study Companion',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed: () {
              _openScreen(context, const ProfileScreen());
            },
            icon: const Icon(Icons.account_circle_outlined),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://images.unsplash.com/photo-1507842217343-583bb7270b66?auto=format&fit=crop&w=1200&q=85',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF211B45),
                      Color(0xFF6750A4),
                      Color(0xFFB7A7D9),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              );
            },
          ),

          Container(
            color: Colors.black.withValues(alpha: 0.60),
          ),

          SafeArea(
            child: user == null
                ? const Center(
              child: Text(
                'Please login again.',
                style: TextStyle(color: Colors.white),
              ),
            )
                : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 55),

                  FutureBuilder<String>(
                    future: _getStudentName(),
                    builder: (context, snapshot) {
                      final name = snapshot.data ?? 'Student';

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'WELCOME BACK!',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              letterSpacing: 2,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Hello, $name!',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'What would you like to study today?',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 30),

                  const Text(
                    'Your Study Dashboard',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 17),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 13,
                    mainAxisSpacing: 13,
                    childAspectRatio: 0.95,
                    children: [
                      _featureCard(
                        context,
                        'AI Chatbot',
                        'Ask study questions',
                        Icons.smart_toy,
                        Colors.blue,
                        const ChatbotScreen(),
                      ),
                      _featureCard(
                        context,
                        'PDF Notes',
                        'Summarize your PDFs',
                        Icons.picture_as_pdf,
                        Colors.red,
                        const PdfNotesScreen(),
                      ),
                      _featureCard(
                        context,
                        'AI Quiz',
                        'Practice with quizzes',
                        Icons.quiz,
                        Colors.orange,
                        const QuizScreen(),
                      ),
                      _featureCard(
                        context,
                        'Study Planner',
                        'Manage your schedule',
                        Icons.calendar_month,
                        Colors.green,
                        const PlannerScreen(),
                      ),
                      _featureCard(
                        context,
                        'Progress',
                        'View your performance',
                        Icons.bar_chart,
                        Colors.purple,
                        const ProgressScreen(),
                      ),
                      _featureCard(
                        context,
                        'Saved Notes',
                        'View your saved notes',
                        Icons.bookmark,
                        Colors.teal,
                        const SavedNotesScreen(),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.93),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Color(0xFFEDE7F6),
                          child: Icon(
                            Icons.lightbulb_outline,
                            color: Color(0xFF6750A4),
                          ),
                        ),
                        SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Study Tip',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Break your study sessions into '
                                    'smaller focused tasks and take '
                                    'short breaks.',
                                style: TextStyle(
                                  color: Colors.black54,
                                ),
                              ),
                            ],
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
    );
  }

  Widget _featureCard(
      BuildContext context,
      String title,
      String subtitle,
      IconData icon,
      Color color,
      Widget screen,
      ) {
    return Card(
      color: Colors.white.withValues(alpha: 0.94),
      elevation: 5,
      shadowColor: Colors.black38,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openScreen(context, screen),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, size: 34, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Color(0xFF30234D),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
