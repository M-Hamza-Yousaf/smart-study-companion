import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  // Demo users. Firebase users abhi yahan load nahi ho rahe.
  final List<String> users = [
    'student1@example.com',
    'student2@example.com',
    'student3@example.com',
  ];

  // Demo study content.
  final List<String> content = [
    'Introduction to Programming',
    'Data Structures and Algorithms',
    'Database Management Systems',
  ];

  final TextEditingController contentController =
  TextEditingController();

  void addContent() {
    contentController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Study Content'),
          content: TextField(
            controller: contentController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Content title',
              hintText: 'Enter study content title',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final title = contentController.text.trim();

                if (title.isEmpty) return;

                setState(() {
                  content.add(title);
                });

                Navigator.pop(dialogContext);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void deleteContent(int index) {
    setState(() {
      content.removeAt(index);
    });
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  void dispose() {
    contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Dashboard'),
          actions: [
            IconButton(
              tooltip: 'Logout',
              icon: const Icon(Icons.logout),
              onPressed: logout,
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(
                icon: Icon(Icons.dashboard),
                text: 'Overview',
              ),
              Tab(
                icon: Icon(Icons.people),
                text: 'Users',
              ),
              Tab(
                icon: Icon(Icons.menu_book),
                text: 'Content',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            buildOverview(),
            buildUsers(),
            buildContent(),
          ],
        ),
      ),
    );
  }

  Widget buildOverview() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Welcome, Admin!',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Manage students and study content from here.',
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: buildStatCard(
                title: 'Total Users',
                value: users.length.toString(),
                icon: Icons.people,
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: buildStatCard(
                title: 'Study Content',
                value: content.length.toString(),
                icon: Icons.menu_book,
                color: Colors.deepPurple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Card(
          child: ListTile(
            leading: Icon(
              Icons.info_outline,
              color: Colors.indigo,
            ),
            title: Text('Demo Admin Panel'),
            subtitle: Text(
              'Users and content are sample data. '
                  'They are not connected to Firebase yet.',
            ),
          ),
        ),
      ],
    );
  }

  Widget buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              icon,
              size: 34,
              color: color,
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildUsers() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Registered Users',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        if (users.isEmpty)
          const Center(
            child: Text('No users available.'),
          )
        else
          ...users.map(
                (email) => Card(
              child: ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.person),
                ),
                title: Text(email),
                subtitle: const Text('Student account'),
              ),
            ),
          ),
      ],
    );
  }

  Widget buildContent() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Study Content',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: addContent,
              icon: const Icon(Icons.add),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (content.isEmpty)
          const Center(
            child: Text('No study content added yet.'),
          )
        else
          ...content.asMap().entries.map(
                (entry) {
              final index = entry.key;
              final title = entry.value;

              return Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.menu_book,
                    color: Colors.indigo,
                  ),
                  title: Text(title),
                  subtitle: const Text('Study material'),
                  trailing: IconButton(
                    tooltip: 'Delete content',
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    onPressed: () {
                      deleteContent(index);
                    },
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}