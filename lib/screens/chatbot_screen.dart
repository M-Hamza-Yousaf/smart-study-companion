
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/ai_service.dart';
import '../services/database_service.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _messageController =
  TextEditingController();

  final ScrollController _scrollController =
  ScrollController();

  final AIService _aiService = AIService();
  final DatabaseService _databaseService = DatabaseService();

  bool _sending = false;
  String? _error;

  String get _uid =>
      FirebaseAuth.instance.currentUser!.uid;

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();

    if (message.isEmpty || _sending) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    _messageController.clear();

    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      await _databaseService.saveChatMessage(
        uid: user.uid,
        role: 'user',
        message: message,
      );

      final previousSnapshot =
      await _databaseService
          .chatMessagesStream(user.uid)
          .first;

      final history = previousSnapshot.docs
          .where((doc) =>
      doc.data()['role'] == 'user' ||
          doc.data()['role'] == 'assistant')
          .toList();

      final recentMessages = history.length > 12
          ? history.sublist(history.length - 12)
          : history;

      final conversation = recentMessages.map((doc) {
        final data = doc.data();

        final role = data['role'] == 'user'
            ? 'Student'
            : 'Assistant';

        return '$role: ${data['message'] ?? ''}';
      }).join('\n');

      final prompt = '''
You are an AI Study Companion.

Continue this conversation naturally.
Answer academic questions clearly.
Use simple explanations and examples.
Do not invent facts.

Conversation:
$conversation

Respond to the student's latest message.
''';

      final answer = await _aiService.ask(prompt);

      await _databaseService.saveChatMessage(
        uid: user.uid,
        role: 'assistant',
        message: answer,
      );

      if (!mounted) return;

      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Message could not be sent. Please try again.';
      });
    }

    if (!mounted) return;

    setState(() {
      _sending = false;
    });
  }

  Future<void> _clearChat() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Chat History?'),
        content: const Text(
          'All your saved chatbot messages will be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _databaseService.clearChatHistory(_uid);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chat history cleared.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to clear chat history.'),
        ),
      );
    }
  }

  Widget _buildMessage(Map<String, dynamic> data) {
    final isUser = data['role'] == 'user';
    final message = data['message']?.toString() ?? '';

    return Align(
      alignment:
      isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 310),
        margin: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 6,
        ),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: isUser
              ? Colors.deepPurple
              : Colors.white.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(15),
        ),
        child: SelectableText(
          message,
          style: TextStyle(
            color: isUser ? Colors.white : Colors.black87,
            fontSize: 15,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please login again.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Study Chatbot'),
        backgroundColor: const Color(0xFF6750A4),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Clear chat',
            onPressed: _sending ? null : _clearChat,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),

      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://images.unsplash.com/photo-1456513080510-7bf3a84b82f8?auto=format&fit=crop&w=1200&q=85',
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
            color: Colors.black.withValues(alpha: 0.35),
          ),

          Column(
            children: [
              Expanded(
                child: StreamBuilder<
                    QuerySnapshot<Map<String, dynamic>>>(
                  stream:
                  _databaseService.chatMessagesStream(user.uid),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text(
                          'Unable to load chat history.',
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

                    final messages = snapshot.data!.docs;

                    if (messages.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(25),
                          child: Text(
                            'Hello! I am your AI Study Companion.\n\n'
                                'Ask me anything about your studies.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 17,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }

                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _scrollToBottom();
                    });

                    return ListView.builder(
                      controller: _scrollController,
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        return _buildMessage(
                          messages[index].data(),
                        );
                      },
                    );
                  },
                ),
              ),

              if (_sending)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Row(
                    children: [
                      SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 10),
                      Text(
                        'AI is thinking...',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),

              if (_error != null)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),

              SafeArea(
                child: Container(
                  color: Colors.white.withValues(alpha: 0.95),
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendMessage(),
                          decoration: const InputDecoration(
                            hintText: 'Ask your study question...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: _sending ? null : _sendMessage,
                        icon: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
