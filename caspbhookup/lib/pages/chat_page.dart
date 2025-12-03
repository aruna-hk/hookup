import 'dart:async';
import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/chat_message.dart';
import '../services/encryption_service.dart';

// service
import '../services/isar_service.dart';
import '../services/isar_instance.dart';
// chat
import '../services/chat_api.dart';

final isarService = IsarService(isar);

class ChatPage extends StatefulWidget {
  final Map<String, dynamic> thread;
  final Color? themeRed;
  const ChatPage({Key? key, required this.thread, this.themeRed}) : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Always initialize messages to avoid late-init errors
  List<ChatMessage> messages = [];

  late String chatId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    chatId = (widget.thread['id'] ?? widget.thread['chatId'])?.toString() ?? 'unknown';
    _loadMessagesPreferThreadThenPersisted();
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (message.data['chatId'] == chatId) _loadMessagesPreferThreadThenPersisted();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // New behavior: prefer thread['messages'] if provided (mock data from list).
  // If thread['messages'] is empty or absent, fall back to persisted Isar messages.
  Future<void> _loadMessagesPreferThreadThenPersisted() async {
    setState(() {
      _loading = true;
    });

    try {
      // 1) If caller passed messages in thread (mock maps or ChatMessage objects), use them first.
      final threadMsgs = widget.thread['messages'] as List<dynamic>?;
      if (threadMsgs != null && threadMsgs.isNotEmpty) {
        final mapped = <ChatMessage>[];
        for (final m in threadMsgs) {
          if (m is ChatMessage) {
            mapped.add(m);
          } else if (m is Map) {
            // Coerce map into ChatMessage safely
            DateTime time;
            final rawTime = m['time'];
            if (rawTime is DateTime) {
              time = rawTime;
            } else if (rawTime is String) {
              try {
                time = DateTime.parse(rawTime);
              } catch (_) {
                time = DateTime.now();
              }
            } else {
              time = DateTime.now();
            }

            mapped.add(ChatMessage(
              chatId: chatId,
              fromMe: m['fromMe'] == true,
              ciphertext: (m['text'] ?? m['ciphertext'] ?? '').toString(),
              time: time,
            ));
          }
        }

        setState(() {
          messages = mapped;
          _loading = false;
        });

        // Scroll after list builds
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
        return;
      }

      // 2) Fallback: load persisted messages from Isar
      final persisted = await isarService.getMessages(chatId);
      setState(() {
        messages = List<ChatMessage>.from(persisted);
        _loading = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } catch (e) {
      // On error, ensure messages is at least empty and not crash
      setState(() {
        messages = [];
        _loading = false;
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      try {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      } catch (_) {}
    });
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    String ciphertext;
    try {
      ciphertext = await EncryptionService.encryptMessage(text, chatId);
    } catch (_) {
      ciphertext = text; // fallback
    }

    final msg = ChatMessage(
      chatId: chatId,
      fromMe: true,
      ciphertext: ciphertext,
      time: DateTime.now(),
    );

    // Persist (best-effort) and update UI immediately
    try {
      await isarService.saveMessage(msg);
    } catch (_) {}
    setState(() {
      messages.add(msg);
    });
    _controller.clear();
    _scrollToBottom();

    // Fire-and-forget send to backend
    try {
      await ChatApi.sendMessage(chatId, ciphertext);
      // Optionally update delivered flag in DB if supported
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Send failed: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeRed = widget.themeRed ?? Color.lerp(Colors.redAccent, Colors.pinkAccent, 0.65)!;
    final partnerName = widget.thread['name'] ?? 'Unknown';
    final partnerImg = widget.thread['img'] ?? 'https://picsum.photos/seed/avatar/100/100';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: themeRed,
        elevation: 2,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 26),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: NetworkImage(partnerImg),
              radius: 20,
            ),
            const SizedBox(width: 10),
            Text(
              partnerName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17.5, color: Colors.white),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : messages.isEmpty
                    ? const Center(child: Text('No messages yet'))
                    : ListView.builder(
                        controller: _scroll_controller_guard(_scrollController),
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 9),
                        itemCount: messages.length,
                        itemBuilder: (context, idx) {
                          final msg = messages[idx];
                          final bool isMe = msg.fromMe;
                          return FutureBuilder<String>(
                            future: EncryptionService.decryptMessage(msg.ciphertext, chatId),
                            builder: (context, snapshot) {
                              final displayText = snapshot.connectionState == ConnectionState.waiting
                                  ? "Decrypting..."
                                  : (snapshot.data ?? msg.ciphertext ?? "—");
                              return Align(
                                alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(vertical: 4),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                                  decoration: BoxDecoration(
                                    color: isMe ? themeRed.withOpacity(0.89) : Colors.grey.shade200,
                                    borderRadius: BorderRadius.only(
                                      topLeft: const Radius.circular(14),
                                      topRight: const Radius.circular(14),
                                      bottomLeft: Radius.circular(isMe ? 14 : 0),
                                      bottomRight: Radius.circular(isMe ? 0 : 14),
                                    ),
                                  ),
                                  child: Text(
                                    displayText,
                                    style: TextStyle(
                                      color: isMe ? Colors.white : Colors.black87,
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
          SafeArea(
            child: Container(
              padding: const EdgeInsets.only(left: 8, right: 8, bottom: 8, top: 2),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: "Type your message...",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: themeRed.withOpacity(0.2)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: themeRed, width: 1.2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                        filled: true,
                        fillColor: themeRed.withOpacity(0.05),
                      ),
                      onTap: () {
                        // If user taps input, refresh messages from thread (useful if preview was passed)
                        if (!_loading) _loadMessagesPreferThreadThenPersisted();
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    icon: Icon(Icons.send, color: themeRed, size: 27),
                    onPressed: _sendMessage,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  ScrollController _scroll_controller_guard(ScrollController c) {
    return c;
  }
}
