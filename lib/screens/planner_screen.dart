
import 'package:flutter/material.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final taskController = TextEditingController();
  final List<Map<String, dynamic>> tasks = [];

  void addTask() {
    final value = taskController.text.trim();
    if (value.isEmpty) return;

    setState(() {
      tasks.add({'title': value, 'done': false});
      taskController.clear();
    });
    Navigator.pop(context);
  }

  void showAddTaskDialog() {
    taskController.clear();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add Study Task'),
        content: TextField(
          controller: taskController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter your task',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: addTask,
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completed = tasks.where((task) => task['done'] == true).length;
    final progress = tasks.isEmpty ? 0.0 : completed / tasks.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Study Planner')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: showAddTaskDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.indigo,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.calendar_month, color: Colors.white, size: 38),
                  const SizedBox(height: 12),
                  const Text(
                    'Daily Study Planner',
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$completed of ${tasks.length} tasks completed',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.white30,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              "Today's Tasks",
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: tasks.isEmpty
                  ? const Center(
                child: Text('No tasks yet. Tap Add Task to get started.'),
              )
                  : ListView.builder(
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return Card(
                    child: CheckboxListTile(
                      value: task['done'] as bool,
                      title: Text(
                        task['title'] as String,
                        style: TextStyle(
                          decoration: task['done'] == true
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          task['done'] = value ?? false;
                        });
                      },
                      secondary: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () {
                          setState(() => tasks.removeAt(index));
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 65),
          ],
        ),
      ),
    );
  }
}
