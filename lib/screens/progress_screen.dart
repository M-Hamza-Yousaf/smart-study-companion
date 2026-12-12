
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please login again.')),
      );
    }

    final uid = user.uid;

    final quizStream = _firestore
        .collection('users')
        .doc(uid)
        .collection('quizResults')
        .orderBy('createdAt', descending: true)
        .snapshots();

    final taskStream = _firestore
        .collection('users')
        .doc(uid)
        .collection('tasks')
        .snapshots();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'My Learning Progress',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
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
            color: Colors.black.withValues(alpha: 0.62),
          ),

          SafeArea(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: quizStream,
              builder: (context, quizSnapshot) {
                if (quizSnapshot.hasError) {
                  return const Center(
                    child: Text(
                      'Unable to load quiz progress.',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                if (!quizSnapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                    ),
                  );
                }

                final quizDocs = quizSnapshot.data!.docs;

                final results = quizDocs.map((doc) {
                  final data = doc.data();

                  return {
                    'topic': data['topic']?.toString() ?? 'General',
                    'score': (data['score'] as num?)?.toDouble() ?? 0,
                    'total': (data['total'] as num?)?.toDouble() ?? 0,
                    'percentage':
                    (data['percentage'] as num?)?.toDouble() ?? 0,
                    'createdAt': data['createdAt'],
                  };
                }).toList();

                final average = results.isEmpty
                    ? 0.0
                    : results
                    .map((item) => item['percentage'] as double)
                    .reduce((a, b) => a + b) /
                    results.length;

                final bestScore = results.isEmpty
                    ? 0.0
                    : results
                    .map((item) => item['percentage'] as double)
                    .reduce((a, b) => a > b ? a : b);

                return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: taskStream,
                  builder: (context, taskSnapshot) {
                    if (taskSnapshot.hasError) {
                      return const Center(
                        child: Text(
                          'Unable to load study tasks.',
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    }

                    if (!taskSnapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      );
                    }

                    final tasks = taskSnapshot.data!.docs;

                    final completedTasks = tasks
                        .where((doc) =>
                    doc.data()['completed'] == true)
                        .length;

                    final pendingTasks =
                        tasks.length - completedTasks;

                    final completionRate = tasks.isEmpty
                        ? 0.0
                        : (completedTasks / tasks.length) * 100;

                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        16, 18, 16, 25,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 55),

                          const Text(
                            'Learning Overview',
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(height: 7),

                          const Text(
                            'Track your study achievements',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 18),

                          LayoutBuilder(
                            builder: (context, constraints) {
                              final cardWidth =
                                  (constraints.maxWidth - 12) / 2;

                              return Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  _statCard(
                                    width: cardWidth,
                                    title: 'Total Quizzes',
                                    value: '${results.length}',
                                    icon: Icons.quiz,
                                    color: Colors.blue,
                                  ),
                                  _statCard(
                                    width: cardWidth,
                                    title: 'Average Score',
                                    value:
                                    '${average.toStringAsFixed(1)}%',
                                    icon: Icons.analytics,
                                    color: Colors.purple,
                                  ),
                                  _statCard(
                                    width: cardWidth,
                                    title: 'Best Score',
                                    value:
                                    '${bestScore.toStringAsFixed(1)}%',
                                    icon: Icons.emoji_events,
                                    color: Colors.orange,
                                  ),
                                  _statCard(
                                    width: cardWidth,
                                    title: 'Completed Tasks',
                                    value: '$completedTasks',
                                    icon: Icons.task_alt,
                                    color: Colors.green,
                                  ),
                                ],
                              );
                            },
                          ),

                          const SizedBox(height: 28),

                          const Text(
                            'Quiz Performance',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(height: 13),

                          if (results.isEmpty)
                            _emptyCard(
                              'No quiz results available yet.',
                            )
                          else
                            _buildChart(results),

                          const SizedBox(height: 25),

                          const Text(
                            'Study Task Progress',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(height: 13),

                          _taskProgressCard(
                            completionRate,
                            completedTasks,
                            pendingTasks,
                            tasks.length,
                          ),

                          const SizedBox(height: 25),

                          const Text(
                            'Recent Quiz Results',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(height: 12),

                          if (results.isEmpty)
                            _emptyCard(
                              'Complete a quiz to see results.',
                            )
                          else
                            ...results.take(10).map((result) {
                              final score =
                              result['score'] as double;
                              final total =
                              result['total'] as double;
                              final percentage =
                              result['percentage'] as double;

                              return Card(
                                color: Colors.white.withValues(
                                  alpha: 0.94,
                                ),
                                margin: const EdgeInsets.only(
                                  bottom: 10,
                                ),
                                child: ListTile(
                                  leading: const CircleAvatar(
                                    backgroundColor:
                                    Color(0xFFEDE7F6),
                                    child: Icon(
                                      Icons.menu_book,
                                      color: Color(0xFF6750A4),
                                    ),
                                  ),
                                  title: Text(
                                    result['topic'].toString(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${score.toStringAsFixed(0)} / '
                                        '${total.toStringAsFixed(0)} '
                                        'correct answers',
                                  ),
                                  trailing: Text(
                                    '${percentage.toStringAsFixed(1)}%',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.deepPurple,
                                    ),
                                  ),
                                ),
                              );
                            }),

                          const SizedBox(height: 20),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required double width,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return SizedBox(
      width: width,
      height: 112,
      child: Card(
        margin: EdgeInsets.zero,
        color: Colors.white.withValues(alpha: 0.95),
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 9,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 5),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _taskProgressCard(
      double completionRate,
      int completedTasks,
      int pendingTasks,
      int totalTasks,
      ) {
    return Card(
      color: Colors.white.withValues(alpha: 0.95),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${completionRate.toStringAsFixed(1)}% completed',
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 13),
            LinearProgressIndicator(
              value: completionRate / 100,
              minHeight: 10,
              borderRadius: BorderRadius.circular(10),
              backgroundColor: Colors.grey.shade300,
              color: Colors.deepPurple,
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text('Completed: $completedTasks'),
                ),
                Flexible(
                  child: Text('Pending: $pendingTasks'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Total Tasks: $totalTasks'),
          ],
        ),
      ),
    );
  }

  Widget _emptyCard(String message) {
    return Card(
      color: Colors.white.withValues(alpha: 0.95),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Text(
            message,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildChart(List<Map<String, dynamic>> results) {
    final chartResults =
    results.take(10).toList().reversed.toList();

    final bars = chartResults.asMap().entries.map((entry) {
      final index = entry.key;
      final percentage =
      entry.value['percentage'] as double;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: percentage.clamp(0, 100).toDouble(),
            width: 18,
            borderRadius: BorderRadius.circular(5),
            color: Colors.deepPurple,
          ),
        ],
      );
    }).toList();

    return Card(
      color: Colors.white.withValues(alpha: 0.96),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 20, 18, 12),
        child: SizedBox(
          height: 230,
          child: BarChart(
            BarChartData(
              minY: 0,
              maxY: 100,
              barGroups: bars,
              gridData: const FlGridData(show: true),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 35,
                    interval: 25,
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();

                      if (index < 0 ||
                          index >= chartResults.length) {
                        return const SizedBox.shrink();
                      }

                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
