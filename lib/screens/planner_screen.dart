
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/notification_service.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final NotificationService _notifications =
  NotificationService();

  String? get _uid =>
      FirebaseAuth.instance.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> get _tasks =>
      _firestore
          .collection('users')
          .doc(_uid)
          .collection('tasks');

  int _notificationId(String documentId) {
    int hash = 0;

    for (final code in documentId.codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }

    return hash;
  }

  Future<void> _addTask() async {
    final titleController = TextEditingController();
    final subjectController = TextEditingController();

    DateTime selectedDate = DateTime.now().add(
      const Duration(hours: 1),
    );

    TimeOfDay selectedTime = TimeOfDay.fromDateTime(
      selectedDate,
    );

    String priority = 'Medium';
    bool reminderEnabled = true;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Study Task'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Task Title',
                        hintText: 'Complete DSA assignment',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: subjectController,
                      decoration: const InputDecoration(
                        labelText: 'Subject',
                        hintText: 'Data Structures',
                      ),
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      initialValue: priority,
                      decoration: const InputDecoration(
                        labelText: 'Priority',
                      ),
                      items: ['Low', 'Medium', 'High']
                          .map(
                            (value) => DropdownMenuItem(
                          value: value,
                          child: Text(value),
                        ),
                      )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            priority = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 15),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_today),
                      title: const Text('Due Date'),
                      subtitle: Text(
                        '${selectedDate.day}/'
                            '${selectedDate.month}/'
                            '${selectedDate.year}',
                      ),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2035),
                        );

                        if (date != null) {
                          setDialogState(() {
                            selectedDate = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              selectedTime.hour,
                              selectedTime.minute,
                            );
                          });
                        }
                      },
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.access_time),
                      title: const Text('Due Time'),
                      subtitle: Text(
                        selectedTime.format(context),
                      ),
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: selectedTime,
                        );

                        if (time != null) {
                          setDialogState(() {
                            selectedTime = time;
                            selectedDate = DateTime(
                              selectedDate.year,
                              selectedDate.month,
                              selectedDate.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        }
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Enable Reminder'),
                      value: reminderEnabled,
                      onChanged: (value) {
                        setDialogState(() {
                          reminderEnabled = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.trim().isEmpty ||
                        subjectController.text.trim().isEmpty) {
                      return;
                    }

                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text('Save Task'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != true) {
      titleController.dispose();
      subjectController.dispose();
      return;
    }

    final dueAt = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    if (!dueAt.isAfter(DateTime.now())) {
      _showMessage('Please select a future date and time.');
      titleController.dispose();
      subjectController.dispose();
      return;
    }

    if (_uid == null) {
      _showMessage('Please login again.');
      titleController.dispose();
      subjectController.dispose();
      return;
    }

    try {
      final document = await _tasks.add({
        'title': titleController.text.trim(),
        'subject': subjectController.text.trim(),
        'priority': priority,
        'dueAt': Timestamp.fromDate(dueAt),
        'completed': false,
        'reminderEnabled': reminderEnabled,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (reminderEnabled) {
        try {
          await _notifications.scheduleTaskReminder(
            id: _notificationId(document.id),
            title: '${subjectController.text.trim()}: '
                '${titleController.text.trim()}',
            scheduledDate: dueAt,
          );
        } catch (_) {
          _showMessage(
            'Task saved, but reminder could not be scheduled.',
          );
        }
      }

      _showMessage('Study task added successfully.');
    } catch (e) {
      _showMessage('Unable to save task: $e');
    }

    titleController.dispose();
    subjectController.dispose();
  }

  Future<void> _toggleTask(
      String id,
      Map<String, dynamic> task,
      ) async {
    if (_uid == null) return;

    final completed = task['completed'] == true;

    try {
      await _tasks.doc(id).update({
        'completed': !completed,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final reminderId = _notificationId(id);

      if (!completed) {
        await _notifications.cancelReminder(reminderId);
      } else {
        final dueAt = task['dueAt'];
        final reminderEnabled =
            task['reminderEnabled'] == true;

        if (reminderEnabled && dueAt is Timestamp) {
          final date = dueAt.toDate();

          if (date.isAfter(DateTime.now())) {
            await _notifications.scheduleTaskReminder(
              id: reminderId,
              title: '${task['subject']}: ${task['title']}',
              scheduledDate: date,
            );
          }
        }
      }
    } catch (e) {
      _showMessage('Unable to update task.');
    }
  }

  Future<void> _deleteTask(String id) async {
    if (_uid == null) return;

    try {
      await _notifications.cancelReminder(
        _notificationId(id),
      );

      await _tasks.doc(id).delete();

      _showMessage('Task deleted successfully.');
    } catch (e) {
      _showMessage('Unable to delete task.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'High':
        return Colors.red;
      case 'Medium':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_uid == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login again.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Planner'),
        backgroundColor: const Color(0xFF6750A4),
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTask,
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
        backgroundColor: const Color(0xFF6750A4),
        foregroundColor: Colors.white,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://images.unsplash.com/photo-1506784983877-45594efa4cbe?auto=format&fit=crop&w=1200&q=85',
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
            color: Colors.black.withValues(alpha: 0.40),
          ),

          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _tasks.orderBy('dueAt').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                  child: Text(
                    'Unable to load study tasks.',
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

              final tasks = snapshot.data!.docs;

              final completed = tasks.where(
                    (task) => task.data()['completed'] == true,
              ).length;

              final pending = tasks.length - completed;

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: _statCard(
                            'Total',
                            tasks.length,
                            Colors.blue,
                          ),
                        ),
                        Expanded(
                          child: _statCard(
                            'Pending',
                            pending,
                            Colors.orange,
                          ),
                        ),
                        Expanded(
                          child: _statCard(
                            'Completed',
                            completed,
                            Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: tasks.isEmpty
                        ? const Center(
                      child: Text(
                        'No study tasks yet.\nAdd your first task!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                        : ListView.builder(
                      padding: const EdgeInsets.only(
                        bottom: 85,
                      ),
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        final doc = tasks[index];
                        final task = doc.data();

                        final title =
                            task['title'] ?? 'Untitled';

                        final subject =
                            task['subject'] ?? 'No subject';

                        final priority =
                            task['priority'] ?? 'Low';

                        final isCompleted =
                            task['completed'] == true;

                        final dueAt = task['dueAt'];

                        final dueDate = dueAt is Timestamp
                            ? dueAt.toDate()
                            : null;

                        final overdue =
                            !isCompleted &&
                                dueDate != null &&
                                dueDate.isBefore(DateTime.now());

                        return Card(
                          color: Colors.white.withValues(
                            alpha: 0.95,
                          ),
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          child: ListTile(
                            leading: Checkbox(
                              value: isCompleted,
                              onChanged: (_) =>
                                  _toggleTask(doc.id, task),
                            ),
                            title: Text(
                              title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                decoration: isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(subject),
                                if (dueDate != null)
                                  Text(
                                    'Due: ${dueDate.day}/'
                                        '${dueDate.month}/'
                                        '${dueDate.year} '
                                        '${TimeOfDay.fromDateTime(dueDate).format(context)}',
                                  ),
                                Text(
                                  overdue
                                      ? 'Overdue'
                                      : isCompleted
                                      ? 'Completed'
                                      : 'Priority: $priority',
                                  style: TextStyle(
                                    color: overdue
                                        ? Colors.red
                                        : isCompleted
                                        ? Colors.green
                                        : _priorityColor(
                                      priority,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            trailing: IconButton(
                              onPressed: () =>
                                  _deleteTask(doc.id),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                            ),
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
  }

  Widget _statCard(
      String title,
      int count,
      Color color,
      ) {
    return Card(
      color: Colors.white.withValues(alpha: 0.95),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 15,
          horizontal: 5,
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(title),
          ],
        ),
      ),
    );
  }
}
