import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat_message.dart';
import '../services/groq_service.dart';
import '../utils/emergency_detector.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _mentalHealthMode = false;

  @override
  void initState() {
    super.initState();
    _messages.add(
      ChatMessage(
        text: 'Hello! I am your AI Health Assistant. '
            'You can ask me about symptoms, general health tips, or mental wellness. '
            '⚠️ I am not a substitute for professional medical advice.',
        isUser: false,
      ),
    );
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final isEmergency = EmergencyDetector.isEmergency(text);

    setState(() {
      _messages
          .add(ChatMessage(text: text, isUser: true, isEmergency: isEmergency));
      _isLoading = true;
    });
    _messageController.clear();
    _scrollToBottom();

    // Save user message to Firestore
    _saveMessageToFirestore(text, true, isEmergency);

    if (isEmergency) {
      // Show emergency message immediately without calling AI
      final emergencyMsg = EmergencyDetector.getEmergencyMessage();
      setState(() {
        _messages.add(
            ChatMessage(text: emergencyMsg, isUser: false, isEmergency: true));
        _isLoading = false;
      });
      _saveMessageToFirestore(emergencyMsg, false, true);
      _scrollToBottom();
      return;
    }

    // Call Groq API for normal messages
    final response = await GroqService.sendMessage(text,
        mentalHealthMode: _mentalHealthMode);

    setState(() {
      _messages.add(ChatMessage(text: response, isUser: false));
      _isLoading = false;
    });
    _saveMessageToFirestore(response, false, false);
    _scrollToBottom();
  }

  Future<void> _saveMessageToFirestore(
      String text, bool isUser, bool isEmergency) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('chat_history')
          .add({
        'text': text,
        'isUser': isUser,
        'isEmergency': isEmergency,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Fail silently - chat still works without Firestore
      debugPrint('Failed to save chat: $e');
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Health Chatbot'),
        backgroundColor: _mentalHealthMode ? Colors.purple : Colors.teal,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                const Icon(Icons.self_improvement, size: 18),
                Switch(
                  value: _mentalHealthMode,
                  onChanged: (val) {
                    setState(() {
                      _mentalHealthMode = val;
                      _messages.add(ChatMessage(
                        text: val
                            ? 'Mental Health Support mode activated 💜. I\'m here to listen and support you.'
                            : 'Switched back to General Medical mode.',
                        isUser: false,
                      ));
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return _ChatBubble(message: msg);
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Text('AI is thinking...'),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Type your health question...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: Colors.teal,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _isLoading ? null : _sendMessage,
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

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;
  const _ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final isEmergency = message.isEmergency;

    Color bgColor;
    if (isEmergency) {
      bgColor = Colors.red.shade100;
    } else if (isUser) {
      bgColor = Colors.teal.shade100;
    } else {
      bgColor = Colors.grey.shade200;
    }

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border:
              isEmergency ? Border.all(color: Colors.red, width: 1.5) : null,
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: isEmergency ? Colors.red.shade900 : Colors.black87,
            fontWeight: isEmergency ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
