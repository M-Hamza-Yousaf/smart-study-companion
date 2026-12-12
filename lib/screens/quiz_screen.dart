
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/ai_service.dart';
import '../services/database_service.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final TextEditingController _topicController =
  TextEditingController();

  final AIService _aiService = AIService();
  final DatabaseService _databaseService = DatabaseService();

  List<Map<String, dynamic>> _questions = [];

  int _currentQuestion = 0;
  int _selectedAnswer = -1;
  int _score = 0;

  bool _loading = false;
  bool _quizFinished = false;
  bool _savingResult = false;

  String? _error;

  Future<void> _generateQuiz() async {
    final topic = _topicController.text.trim();

    if (topic.isEmpty) {
      _showMessage('Please enter a quiz topic.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _questions = [];
      _currentQuestion = 0;
      _selectedAnswer = -1;
      _score = 0;
      _quizFinished = false;
    });

    try {
      final response = await _aiService.generateQuiz(
        topic: topic,
        numberOfQuestions: 5,
      );

      final cleanedResponse = response
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();

      final decoded = jsonDecode(cleanedResponse);

      dynamic questionData = decoded;

      if (decoded is Map<String, dynamic>) {
        questionData = decoded['questions'];
      }

      if (questionData is! List) {
        throw Exception('AI returned an invalid quiz format.');
      }

      final List<Map<String, dynamic>> parsedQuestions = [];

      for (final item in questionData) {
        if (item is! Map) continue;

        final question = item['question'];
        final options = item['options'];
        final answer = item['answer'];
        final explanation = item['explanation'] ?? '';

        if (question is! String ||
            options is! List ||
            options.length != 4 ||
            options.any((option) => option is! String) ||
            answer is! int ||
            answer < 0 ||
            answer > 3) {
          continue;
        }

        parsedQuestions.add({
          'question': question,
          'options': List<String>.from(options),
          'answer': answer,
          'explanation': explanation.toString(),
        });
      }

      if (parsedQuestions.isEmpty) {
        throw Exception('No valid questions were generated.');
      }

      if (!mounted) return;

      setState(() {
        _questions = parsedQuestions;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  void _selectAnswer(int index) {
    if (_selectedAnswer != -1) return;

    setState(() {
      _selectedAnswer = index;
    });
  }

  Future<void> _nextQuestion() async {
    if (_selectedAnswer == -1) {
      _showMessage('Please select an answer first.');
      return;
    }

    final correctAnswer =
    _questions[_currentQuestion]['answer'] as int;

    if (_selectedAnswer == correctAnswer) {
      _score++;
    }

    if (_currentQuestion < _questions.length - 1) {
      setState(() {
        _currentQuestion++;
        _selectedAnswer = -1;
      });
    } else {
      await _finishQuiz();
    }
  }

  Future<void> _finishQuiz() async {
    setState(() {
      _quizFinished = true;
      _savingResult = true;
    });

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;

      setState(() {
        _savingResult = false;
        _error = 'Please login to save your quiz result.';
      });
      return;
    }

    try {
      final percentage =
          (_score / _questions.length) * 100;

      await _databaseService.saveQuizResult(
        uid: user.uid,
        topic: _topicController.text.trim(),
        score: _score,
        total: _questions.length,
        percentage: percentage,
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Quiz completed, but result could not be saved.',
      );
    }

    if (!mounted) return;

    setState(() {
      _savingResult = false;
    });
  }

  void _restartQuiz() {
    setState(() {
      _questions = [];
      _currentQuestion = 0;
      _selectedAnswer = -1;
      _score = 0;
      _quizFinished = false;
      _savingResult = false;
      _error = null;
    });

    _topicController.clear();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Quiz Generator'),
        backgroundColor: const Color(0xFF6750A4),
        foregroundColor: Colors.white,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://images.unsplash.com/photo-1434030216411-0b793f4b4173?auto=format&fit=crop&w=1200&q=85',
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

          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Column(
            children: [
              CircularProgressIndicator(
                color: Colors.white,
              ),
              SizedBox(height: 16),
              Text(
                'AI is generating your quiz...',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      );
    }

    if (_questions.isEmpty) {
      return _buildTopicForm();
    }

    if (_quizFinished) {
      return _buildResult();
    }

    return _buildQuestion();
  }

  Widget _buildTopicForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 30),

        const Icon(
          Icons.quiz,
          size: 75,
          color: Colors.white,
        ),

        const SizedBox(height: 20),

        const Text(
          'Generate Your AI Quiz',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        const SizedBox(height: 10),

        const Text(
          'Enter any study topic and AI will create '
              'five multiple-choice questions.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white),
        ),

        const SizedBox(height: 25),

        TextField(
          controller: _topicController,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: 'Enter Quiz Topic',
            labelStyle: const TextStyle(color: Colors.white),
            hintText: 'Example: Data Structures',
            hintStyle: const TextStyle(color: Colors.white70),
            border: const OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
            prefixIcon: const Icon(
              Icons.menu_book,
              color: Colors.white,
            ),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.15),
          ),
        ),

        const SizedBox(height: 18),

        ElevatedButton.icon(
          onPressed: _generateQuiz,
          icon: const Icon(Icons.auto_awesome),
          label: const Text('Generate Quiz'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6750A4),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),

        if (_error != null) ...[
          const SizedBox(height: 15),
          Text(
            _error!,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextButton(
            onPressed: _generateQuiz,
            child: const Text(
              'Try Again',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildQuestion() {
    final question = _questions[_currentQuestion];
    final options = question['options'] as List<String>;
    final correctAnswer = question['answer'] as int;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 15),

        LinearProgressIndicator(
          value: (_currentQuestion + 1) / _questions.length,
          minHeight: 8,
        ),

        const SizedBox(height: 15),

        Text(
          'Question ${_currentQuestion + 1} of ${_questions.length}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        const SizedBox(height: 20),

        Text(
          question['question'].toString(),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        const SizedBox(height: 20),

        ...List.generate(options.length, (index) {
          final selected = _selectedAnswer == index;
          final isCorrect = correctAnswer == index;

          Color tileColor = Colors.white.withValues(alpha: 0.95);

          if (_selectedAnswer != -1 && isCorrect) {
            tileColor = Colors.green.shade100;
          } else if (selected) {
            tileColor = Colors.red.shade100;
          }

          return Card(
            color: tileColor,
            child: ListTile(
              onTap: () => _selectAnswer(index),
              leading: CircleAvatar(
                child: Text(String.fromCharCode(65 + index)),
              ),
              title: Text(
                options[index],
                style: const TextStyle(color: Colors.black),
              ),
              trailing: selected
                  ? const Icon(Icons.check_circle)
                  : null,
            ),
          );
        }),

        if (_selectedAnswer != -1) ...[
          const SizedBox(height: 15),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Correct Answer: ${options[correctAnswer]}\n\n'
                    '${question['explanation']}',
              ),
            ),
          ),
        ],

        const SizedBox(height: 20),

        ElevatedButton(
          onPressed: _selectedAnswer == -1
              ? null
              : _nextQuestion,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6750A4),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: Text(
            _currentQuestion == _questions.length - 1
                ? 'Finish Quiz'
                : 'Next Question',
          ),
        ),
      ],
    );
  }

  Widget _buildResult() {
    final percentage =
        (_score / _questions.length) * 100;

    return Column(
      children: [
        const SizedBox(height: 30),

        const Icon(
          Icons.emoji_events,
          size: 85,
          color: Colors.orange,
        ),

        const SizedBox(height: 15),

        const Text(
          'Quiz Completed!',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        const SizedBox(height: 20),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              children: [
                Text(
                  '$_score / ${_questions.length}',
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 22),
                ),

                const SizedBox(height: 10),

                Text(
                  percentage >= 80
                      ? 'Excellent work!'
                      : percentage >= 50
                      ? 'Good effort! Keep practicing.'
                      : 'Keep learning and try again.',
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 15),

        if (_savingResult)
          const CircularProgressIndicator(
            color: Colors.white,
          )
        else
          const Text(
            'Your result has been processed.',
            style: TextStyle(color: Colors.white),
          ),

        const SizedBox(height: 20),

        ElevatedButton.icon(
          onPressed: _restartQuiz,
          icon: const Icon(Icons.refresh),
          label: const Text('Generate Another Quiz'),
        ),
      ],
    );
  }
}
