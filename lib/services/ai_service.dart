
import 'package:firebase_ai/firebase_ai.dart';

class AIService {
  late final GenerativeModel _model;

  AIService() {
    _model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-4-hydrogen',
    );
  }

  // Common function for sending prompts to Gemini.
  Future<String> _generate(String prompt) async {
    try {
      final response = await _model.generateContent([
        Content.text(prompt),
      ]);

      final result = response.text?.trim();

      if (result == null || result.isEmpty) {
        throw Exception('AI returned an empty response.');
      }

      return result;
    } catch (e) {
      throw Exception('AI request failed: $e');
    }
  }

  // 1. AI Chatbot
  Future<String> ask(String prompt) async {
    if (prompt.trim().isEmpty) {
      throw ArgumentError('Question cannot be empty.');
    }

    final fullPrompt = '''
You are an AI Study Companion for university students.

Your responsibilities:
- Explain academic topics in simple language.
- Help with programming, mathematics, science and general studies.
- Give step-by-step explanations when needed.
- Use examples to make difficult concepts easy.
- If the question is unclear, ask for clarification.
- Do not invent facts.
- Keep answers organized and educational.

Student question and conversation:
$prompt
''';

    return _generate(fullPrompt);
  }

  // 2. PDF Summarizer
  Future<String> summarizePdf(String extractedText) async {
    if (extractedText.trim().isEmpty) {
      throw ArgumentError('PDF text is empty.');
    }

    final prompt = '''
You are an academic PDF summarization assistant.

Summarize the following PDF text for a university student.

Include:
1. Document overview
2. Main headings and topics
3. Important definitions
4. Key concepts
5. Important points for exam preparation
6. A short conclusion

Use simple English and clear headings.
Do not invent information that is not in the document.

PDF TEXT:
$extractedText
''';

    return _generate(prompt);
  }

  // 3. AI Quiz Generator
  Future<String> generateQuiz({
    required String topic,
    int numberOfQuestions = 5,
  }) async {
    if (topic.trim().isEmpty) {
      throw ArgumentError('Quiz topic cannot be empty.');
    }

    if (numberOfQuestions < 1 || numberOfQuestions > 10) {
      throw ArgumentError(
        'Question count must be between 1 and 10.',
      );
    }

    final prompt = '''
Create $numberOfQuestions multiple-choice questions
for a university student.

Topic: $topic

Requirements:
- Each question must have exactly four options.
- Only one option must be correct.
- The answer must be a zero-based integer.
- Include a short explanation.
- Questions must be relevant to the given topic.
- Use simple and clear English.

Return ONLY a valid JSON array.
Do not use Markdown code fences.
Do not add any text before or after the JSON.

Use this exact structure:

[
  {
    "question": "Question text",
    "options": [
      "Option A",
      "Option B",
      "Option C",
      "Option D"
    ],
    "answer": 0,
    "explanation": "Explanation of the correct answer"
  }
]
''';

    return _generate(prompt);
  }
}
