
import 'package:flutter/material.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final topicController = TextEditingController();
  int questionIndex = 0;
  int score = 0;
  int? selected;
  bool started = false;
  bool finished = false;

  final questions = [
    {
      'q': 'Which language is used for Flutter?',
      'options': ['Java', 'Dart', 'Python', 'C++'],
      'answer': 1,
    },
    {
      'q': 'Which company developed Flutter?',
      'options': ['Google', 'Apple', 'Microsoft', 'Amazon'],
      'answer': 0,
    },
    {
      'q': 'Which widget creates a button?',
      'options': ['Text', 'Row', 'ElevatedButton', 'Icon'],
      'answer': 2,
    },
    {
      'q': 'Which service is used for authentication in this project?',
      'options': ['Firebase Auth', 'SQLite', 'Excel', 'HTML'],
      'answer': 0,
    },
    {
      'q': 'Which widget provides scrolling?',
      'options': ['Center', 'ListView', 'Icon', 'Container'],
      'answer': 1,
    },
  ];

  void startQuiz() {
    if (topicController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a quiz topic first')),
      );
      return;
    }
    setState(() {
      started = true;
      finished = false;
      questionIndex = 0;
      score = 0;
      selected = null;
    });
  }

  void nextQuestion() {
    if (selected == null) return;

    if (selected == questions[questionIndex]['answer']) {
      score++;
    }

    setState(() {
      if (questionIndex == questions.length - 1) {
        finished = true;
      } else {
        questionIndex++;
        selected = null;
      }
    });
  }

  void restart() {
    setState(() {
      started = false;
      finished = false;
      questionIndex = 0;
      score = 0;
      selected = null;
    });
  }

  @override
  void dispose() {
    topicController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      appBar: AppBar(title: const Text('Generate Quiz')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: !started
            ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.quiz, size: 85, color: Colors.indigo),
            const SizedBox(height: 20),
            Text(
              'Create Your Quiz',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: topicController,
              decoration: const InputDecoration(
                labelText: 'Enter Topic',
                hintText: 'Example: Flutter or DSA',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.book),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Number of questions: 5'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: startQuiz,
              child: const Text('Start Quiz'),
            ),
            const SizedBox(height: 15),
            const Text(
              'Demo mode: sample Flutter questions are used. AI quiz generation is not connected.',
              textAlign: TextAlign.center,
            ),
          ],
        )
            : finished
            ? Column(
          children: [
            const Icon(Icons.emoji_events, size: 90, color: Colors.amber),
            const SizedBox(height: 20),
            const Text('Quiz Completed!', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            Text('Your Score: $score / ${questions.length}', style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 25),
            ElevatedButton.icon(
              onPressed: restart,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        )
            : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Question ${questionIndex + 1} of ${questions.length}',
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            LinearProgressIndicator(value: (questionIndex + 1) / questions.length),
            const SizedBox(height: 25),
            Text(
              questions[questionIndex]['q'] as String,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            ...List.generate(4, (i) {
              final options = questions[questionIndex]['options'] as List<String>;
              return Card(
                child: RadioListTile<int>(
                  value: i,
                  groupValue: selected,
                  title: Text(options[i]),
                  onChanged: (value) => setState(() => selected = value),
                ),
              );
            }),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: selected == null ? null : nextQuestion,
              child: Text(questionIndex == questions.length - 1 ? 'Finish Quiz' : 'Next Question'),
            ),
          ],
        ),
      ),
    );
  }
}
