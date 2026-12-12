
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class StudentDetailsScreen extends StatelessWidget {
  final String studentId;

  const StudentDetailsScreen({
    super.key,
    required this.studentId,
  });

  @override
  Widget build(BuildContext context) {
    final studentRef =
    FirebaseFirestore.instance.collection('users').doc(studentId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Details'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: studentRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData ||
              !snapshot.data!.exists) {
            return const Center(
              child: Text('Unable to load student information.'),
            );
          }

          final student = snapshot.data!.data() ?? {};

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 45,
                        backgroundColor: Colors.indigo.shade100,
                        backgroundImage:
                        (student['photoUrl'] ?? '').toString().isNotEmpty
                            ? NetworkImage(student['photoUrl'].toString())
                            : null,
                        child:
                        (student['photoUrl'] ?? '').toString().isEmpty
                            ? const Icon(
                          Icons.person,
                          size: 50,
                          color: Colors.indigo,
                        )
                            : null,
                      ),
                      const SizedBox(height: 15),
                      Text(
                        student['name']?.toString() ?? 'Student',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        student['email']?.toString() ?? 'No email',
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 8),
                      const Chip(
                        label: Text('STUDENT'),
                        backgroundColor: Color(0xFFE0E7FF),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              _buildSection(
                'Saved Notes',
                'notes',
                Icons.bookmark,
              ),

              _buildSection(
                'Quiz Results',
                'quizResults',
                Icons.quiz,
              ),

              _buildSection(
                'Planner Tasks',
                'tasks',
                Icons.task_alt,
              ),

              _buildSection(
                'Chat History',
                'chatMessages',
                Icons.chat,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSection(
      String title,
      String collection,
      IconData icon,
      ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.indigo),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(),

            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(studentId)
                  .collection(collection)
                  .orderBy('createdAt', descending: true)
                  .limit(5)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.hasError) {
                  return const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('Unable to load this information.'),
                  );
                }

                final documents = snapshot.data?.docs ?? [];

                if (documents.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('No records available.'),
                  );
                }

                return Column(
                  children: documents.map((document) {
                    final data = document.data();

                    String heading = '';
                    String description = '';

                    switch (collection) {
                      case 'notes':
                        heading = data['title']?.toString() ?? 'Untitled Note';
                        description =
                            data['content']?.toString() ?? '';
                        break;

                      case 'quizResults':
                        heading = data['topic']?.toString() ?? 'Quiz';
                        description =
                        'Score: ${data['score'] ?? 0}/${data['total'] ?? 0} '
                            ' | ${data['percentage'] ?? 0}%';
                        break;

                      case 'tasks':
                        heading = data['title']?.toString() ?? 'Task';
                        description = data['isCompleted'] == true
                            ? 'Completed'
                            : 'Pending';
                        break;

                      case 'chatMessages':
                        heading = data['role']?.toString() ?? 'Message';
                        description =
                            data['message']?.toString() ?? '';
                        break;
                    }

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.circle,
                        size: 10,
                        color: Colors.indigo,
                      ),
                      title: Text(
                        heading,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
