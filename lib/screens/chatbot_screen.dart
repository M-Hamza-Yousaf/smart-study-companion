
import 'package:flutter/material.dart';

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

  final List<Map<String, dynamic>> _messages = [
    {
      'message':
      'Hello! Welcome to Smart Study AI. How can I help you with your studies today?',
      'isUser': false,
    },
  ];

  bool _sending = false;

  void _sendMessage() {
    final message = _messageController.text.trim();

    if (message.isEmpty) return;

    setState(() {
      _messages.add({
        'message': message,
        'isUser': true,
      });

      _sending = true;
    });

    _messageController.clear();

    _scrollToBottom();

    // Demo response: Real AI API will be connected later.
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;

      final response = _getDemoResponse(message);

      setState(() {
        _messages.add({
          'message': response,
          'isUser': false,
        });

        _sending = false;
      });

      _scrollToBottom();
    });
  }

  String _getDemoResponse(String message) {
    final text = message.toLowerCase();

    if (text.contains('hello') || text.contains('hi')) {
      return 'Hello! How can I help you with your studies?';
    }

    if (text.contains('flutter')) {
      return 'Flutter is a UI framework by Google. It allows developers to build mobile, web and desktop applications using Dart.';
    }

    if (text.contains('dart')) {
      return 'Dart is a programming language used to develop Flutter applications. It supports object-oriented programming.';
    }

    if (text.contains('study')) {
      return 'A good study routine includes setting daily goals, taking short breaks and revising your lessons regularly.';
    }

    if (text.contains('programming')) {
      return 'Programming is the process of writing instructions that tell a computer how to perform tasks.';
    }

    return 'Thanks for your question! This is a demo chatbot. Connect the Gemini AI API to get real AI-powered answers.';
  }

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

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'AI Study Assistant',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),

      body: Column(
        children: [
          // AI Banner
          Container(
            height: 155,
            width: double.infinity,
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              image: const DecorationImage(
                image: NetworkImage(
                  'https://images.unsplash.com/photo-1677442136019-21780ecad995?w=1200',
                ),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.75),
                    Colors.transparent,
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              padding: const EdgeInsets.all(20),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'AI Study Assistant',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Ask questions and learn something new!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Chat heading
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 5,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.smart_toy,
                  color: Color(0xFF6750A4),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Your Conversation',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Demo Mode',
                    style: TextStyle(
                      color: Colors.deepOrange,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Chat messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 10,
              ),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isUser = message['isUser'] as bool;

                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth:
                      MediaQuery.of(context).size.width * 0.78,
                    ),
                    margin: const EdgeInsets.symmetric(
                      vertical: 7,
                    ),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isUser
                          ? const Color(0xFF6750A4)
                          : (isDark
                          ? Colors.grey.shade800
                          : Colors.grey.shade200),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(17),
                        topRight: const Radius.circular(17),
                        bottomLeft: Radius.circular(
                          isUser ? 17 : 4,
                        ),
                        bottomRight: Radius.circular(
                          isUser ? 4 : 17,
                        ),
                      ),
                    ),
                    child: Text(
                      message['message'] as String,
                      style: TextStyle(
                        color: isUser
                            ? Colors.white
                            : (isDark
                            ? Colors.white
                            : Colors.black87),
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          if (_sending)
            const Padding(
              padding: EdgeInsets.only(
                left: 20,
                bottom: 8,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'AI is typing...',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ),
            ),

          // Message input
          Container(
            padding: const EdgeInsets.fromLTRB(
              12, 10, 12, 15,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    textCapitalization:
                    TextCapitalization.sentences,
                    minLines: 1,
                    maxLines: 4,
                    onSubmitted: (_) {
                      if (!_sending) _sendMessage();
                    },
                    decoration: InputDecoration(
                      hintText: 'Ask your study question...',
                      filled: true,
                      fillColor: isDark
                          ? Colors.grey.shade900
                          : Colors.grey.shade100,
                      contentPadding:
                      const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 13,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                CircleAvatar(
                  radius: 25,
                  backgroundColor: const Color(0xFF6750A4),
                  child: IconButton(
                    onPressed: _sending ? null : _sendMessage,
                    icon: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 21,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
