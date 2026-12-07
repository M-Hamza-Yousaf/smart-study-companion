
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'profile_screen.dart';
import 'chatbot_screen.dart';
import 'pdf_notes_screen.dart';
import 'quiz_screen.dart';
import 'planner_screen.dart';
import 'progress_screen.dart';
import 'saved_notes_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName ?? 'Student';
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Study Companion',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, size: 32),
            tooltip: 'My Profile',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProfileScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, $name!',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              'Welcome to your Smart Study Companion.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 22),

            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: SizedBox(
                height: 190,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      'https://images.unsplash.com/photo-1434030216411-0b793f4b4173?w=1000',
                      fit: BoxFit.cover,
                      errorBuilder: (_, error, stackTrace) {
                        return Container(color: Colors.indigo);
                      },
                    ),
                    Container(
                      color: Colors.black.withValues(alpha: 0.5),
                    ),
                    const Padding(
                      padding: EdgeInsets.all(22),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.auto_awesome, color: Colors.white, size: 36),
                          SizedBox(height: 12),
                          Text(
                            'AI Study Assistant',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 7),
                          Text(
                            'Learn smarter. Achieve more.',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 28),
            Text(
              'Study Features',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Explore your learning tools',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
              ),
            ),
            const SizedBox(height: 17),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 0.88,
              children: [
                FeatureTile(
                  title: 'AI Chatbot',
                  subtitle: 'Ask your AI assistant',
                  icon: Icons.smart_toy,
                  imageUrl: 'https://images.unsplash.com/photo-1677442136019-21780ecad995?w=600',
                  onTap: () => openScreen(context, const ChatbotScreen()),
                ),
                FeatureTile(
                  title: 'PDF Notes',
                  subtitle: 'Manage your notes',
                  icon: Icons.picture_as_pdf,
                  imageUrl: 'https://images.unsplash.com/photo-1455390582262-044cdead277a?w=600',
                  onTap: () => openScreen(context, const PdfNotesScreen()),
                ),
                FeatureTile(
                  title: 'Generate Quiz',
                  subtitle: 'Test your knowledge',
                  icon: Icons.quiz,
                  imageUrl: 'https://images.unsplash.com/photo-1434030216411-0b793f4b4173?w=600',
                  onTap: () => openScreen(context, const QuizScreen()),
                ),
                FeatureTile(
                  title: 'Study Planner',
                  subtitle: 'Organize your day',
                  icon: Icons.calendar_month,
                  imageUrl: 'https://images.unsplash.com/photo-1506784983877-45594efa4cbe?w=600',
                  onTap: () => openScreen(context, const PlannerScreen()),
                ),
                FeatureTile(
                  title: 'My Progress',
                  subtitle: 'Track your learning',
                  icon: Icons.analytics,
                  imageUrl: 'https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=600',
                  onTap: () => openScreen(context, const ProgressScreen()),
                ),
                FeatureTile(
                  title: 'Saved Notes',
                  subtitle: 'Your bookmarked notes',
                  icon: Icons.bookmark,
                  imageUrl: 'https://images.unsplash.com/photo-1517842645767-c639042777db?w=600',
                  onTap: () => openScreen(context, const SavedNotesScreen()),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void openScreen(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }
}

class FeatureTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imageUrl;
  final IconData icon;
  final VoidCallback onTap;

  const FeatureTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      elevation: 3,
      color: theme.colorScheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, error, stackTrace) {
                      return Container(
                        color: isDark
                            ? Colors.deepPurple.shade900
                            : Colors.deepPurple.shade100,
                        child: Icon(
                          icon,
                          size: 48,
                          color: isDark ? Colors.white : Colors.deepPurple,
                        ),
                      );
                    },
                  ),
                  Container(
                    color: Colors.black.withValues(alpha: 0.12),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 10, 8, 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
