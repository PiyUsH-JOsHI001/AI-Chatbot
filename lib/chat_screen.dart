import 'package:flutter/material.dart';
import 'services/ai_service.dart';
import 'services/chat_history_service.dart';
import 'models/message.dart';
import 'widgets/message_bubble.dart';
import 'widgets/chat_drawer.dart';
import 'settings_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Message> _messages = [];
  final AIService _aiService = AIService();
  final ChatHistoryService _chatHistoryService = ChatHistoryService();
  bool _isLoading = false;

  void _sendMessage() async {
    String message = _controller.text.trim();
    if (message.isEmpty) return;

    setState(() {
      _messages.add(Message(role: "user", text: message, timestamp: DateTime.now()));
      _isLoading = true;
    });

    _controller.clear();
    FocusScope.of(context).unfocus();
    _scrollToBottom();

    try {
      String aiResponse = await _aiService.getResponse(message);
      setState(() {
        _messages.add(Message(role: "ai", text: aiResponse, timestamp: DateTime.now()));
        _isLoading = false;
      });
      
      // Save chat history after each message
      await _chatHistoryService.saveChat(_messages);
    } catch (e) {
      setState(() {
        _messages.add(Message(role: "ai", text: "Error: ${e.toString()}", timestamp: DateTime.now()));
        _isLoading = false;
      });
      await _chatHistoryService.saveChat(_messages);
    }
  }

  void _clearChat() {
    setState(() {
      _messages.clear();
    });
  }

  void _loadChat(List<Message> messages) {
    setState(() {
      _messages.clear();
      _messages.addAll(messages);
    });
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI ChatBot"),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 4,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      drawer: ChatDrawer(
        onClearChat: _clearChat,
        onLoadChat: _loadChat,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index < _messages.length) {
                  final msg = _messages[index];
                  return MessageBubble(
                    message: msg,
                    isUser: msg.role == "user",
                  );
                } else {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.blue,
                            child: Icon(Icons.smart_toy, color: Colors.white, size: 20),
                          ),
                          SizedBox(width: 8),
                          Text("AI is typing..."),
                        ],
                      ),
                    ),
                  );
                }
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "Type your message...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  onPressed: _sendMessage,
                  mini: true,
                  backgroundColor: Colors.blue[600],
                  child: const Icon(Icons.send, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
