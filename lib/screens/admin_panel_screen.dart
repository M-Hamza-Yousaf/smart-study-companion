
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'admin_profile_screen.dart';
import 'student_details_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  Future<bool> _isAdmin() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return false;

    final token = await user.getIdTokenResult(true);
    return token.claims?['admin'] == true;
  }

  Future<void> _logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();

      if (!context.mounted) return;

      Navigator.of(context, rootNavigator: true)
          .popUntil((route) => route.isFirst);
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: $error'),
        ),
      );
    }
  }

  void _openAdminProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminProfileScreen(),
      ),
    );
  }

  void _openStudentDetails(
      BuildContext context,
      String studentId,
      ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StudentDetailsScreen(
          studentId: studentId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _isAdmin(),
      builder: (context, adminSnapshot) {
        if (adminSnapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (adminSnapshot.hasError ||
            adminSnapshot.data != true) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Admin Panel'),
            ),
            body: const Center(
              child: Text(
                'Access denied. Admin permission required.',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Admin Dashboard'),
            backgroundColor: const Color(0xFF6750A4),
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                tooltip: 'Admin Profile',
                onPressed: () => _openAdminProfile(context),
                icon: const Icon(Icons.account_circle),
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
                'https://images.unsplash.com/photo-1497366754035-f200968a6e72?auto=format&fit=crop&w=1200&q=85',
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
                color: Colors.black.withValues(alpha: 0.48),
              ),

              StreamBuilder<
                  QuerySnapshot<Map<String, dynamic>>>(
                stream: _firestore
                    .collection('users')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text(
                        'Unable to load students.',
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                      ),
                    );
                  }

                  final students = snapshot.data!.docs
                      .where(
                        (doc) =>
                    doc.data()['role']?.toString()
                        .trim()
                        .toLowerCase() == 'student',
                  )
                      .toList();

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Card(
                          color: Colors.white.withValues(
                            alpha: 0.94,
                          ),
                          child: ListTile(
                            leading: const Icon(
                              Icons.groups,
                              size: 40,
                              color: Color(0xFF6750A4),
                            ),
                            title: const Text(
                              'Registered Students',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              'Total students: ${students.length}',
                            ),
                          ),
                        ),
                      ),

                      const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Student Accounts',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Expanded(
                        child: students.isEmpty
                            ? const Center(
                          child: Text(
                            'No students registered yet.',
                            style: TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        )
                            : ListView.builder(
                          itemCount: students.length,
                          itemBuilder: (context, index) {
                            final studentDoc =
                            students[index];

                            final student =
                            studentDoc.data();

                            final name =
                                student['name']
                                    ?.toString() ??
                                    'Unknown Student';

                            final email =
                                student['email']
                                    ?.toString() ??
                                    'No email';

                            return Card(
                              color: Colors.white
                                  .withValues(alpha: 0.94),
                              margin:
                              const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 5,
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor:
                                  const Color(0xFF6750A4),
                                  child: Text(
                                    name.isNotEmpty
                                        ? name[0].toUpperCase()
                                        : '?',
                                    style: const TextStyle(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                title: Text(name),
                                subtitle: Text(email),
                                trailing: const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 18,
                                ),
                                onTap: () {
                                  _openStudentDetails(
                                    context,
                                    studentDoc.id,
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
