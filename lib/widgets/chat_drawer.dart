import 'package:flutter/material.dart';
import '../services/chat_history_service.dart';
import '../models/message.dart';
import '../models/chat_session.dart';

class ChatDrawer extends StatefulWidget {
  final VoidCallback onClearChat;
  final Function(List<Message>) onLoadChat;

  const ChatDrawer({
    super.key,
    required this.onClearChat,
    required this.onLoadChat,
  });

  @override
  State<ChatDrawer> createState() => _ChatDrawerState();
}

class _ChatDrawerState extends State<ChatDrawer> {
  final ChatHistoryService _chatHistoryService = ChatHistoryService();
  List<ChatSession> _chatSessions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChatSessions();
  }

  Future<void> _loadChatSessions() async {
    final sessions = await _chatHistoryService.loadChatSessions();
    setState(() {
      _chatSessions = sessions;
      _isLoading = false;
    });
  }

  String _formatDateForDisplay(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    
    final messageDate = DateTime(date.year, date.month, date.day);
    
    if (messageDate == today) {
      return 'Today';
    } else if (messageDate == yesterday) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  String _getChatPreview(List<Message> messages) {
    if (messages.isEmpty) return 'No messages';
    final lastMessage = messages.last;
    return lastMessage.text.length > 30 
        ? '${lastMessage.text.substring(0, 30)}...' 
        : lastMessage.text;
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.blue[600],
            ),
            child: const Center(
              child: Text(
                'Chat History',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _chatSessions.isEmpty
                    ? const Center(
                        child: Text('No chat history available'),
                      )
                    : ListView.builder(
                        itemCount: _chatSessions.length,
                        itemBuilder: (context, index) {
                          final session = _chatSessions[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.blue[600],
                                child: const Icon(
                                  Icons.chat,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                _formatDateForDisplay(session.date),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              subtitle: Text(
                                session.preview,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Text(
                                '${session.messages.length} messages',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              onTap: () {
                                widget.onLoadChat(session.messages);
                                Navigator.pop(context);
                              },
                            ),
                          );
                        },
                      ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await _chatHistoryService.clearChat();
                  widget.onClearChat();
                  setState(() {
                    _chatSessions = [];
                  });
                },
                icon: const Icon(Icons.delete),
                label: const Text('Clear All History'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
