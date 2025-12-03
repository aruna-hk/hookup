import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../widgets/bottom_bar.dart';
import '../pages/user_settings_page.dart';

class _ChatThreadPreview {
  final String chatId;
  final String partnerName;
  final String partnerImg;
  DateTime timestamp;
  int unread;
  List<dynamic> messages;

  _ChatThreadPreview({
    required this.chatId,
    required this.partnerName,
    required this.partnerImg,
    required this.timestamp,
    required this.unread,
    required this.messages,
  });

  String get lastMessageText {
    if (messages.isEmpty) return '';
    final last = messages.last;
    if (last is Map) return (last['text'] ?? last['ciphertext'] ?? '').toString();
    return last.toString();
  }

  void markAllReadLocal() {
    unread = 0;
    for (var m in messages) {
      if (m is Map) {
        m['read'] = true;
      }
    }
  }

  void markAllDeliveredLocal() {
    for (var m in messages) {
      if (m is Map && (m['fromMe'] == true)) {
        m['delivered'] = true;
      }
    }
  }
}

class ChatListPage extends StatefulWidget {
  const ChatListPage({Key? key}) : super(key: key);

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  bool showSubscription = false;

  List<_ChatThreadPreview> chatPreviews = [];
  int incomingMessages = 0;
  bool isLoading = true;

  List<Map<String, String>> likers = [];
  int incomingLikes = 0;
  bool likersLoading = false;

  // top two unlocked by default; unlocking state is mutable so subscription can unlock more
  int unlockedTopCount = 2;

  // Auth token for payments (placeholder)
  String? _authToken;

  // How many total preview rows you want to show when falling back to placeholders
  static const int DESIRED_PREVIEW_COUNT = 5;

  @override
  void initState() {
    super.initState();
    _loadPlaceholderData();
  }

  Future<void> _loadPlaceholderData() async {
    // Simulate loading delay
    await Future.delayed(const Duration(milliseconds: 500));

    final now = DateTime.now();
    
    // Create placeholder chat previews
    final placeholders = <_ChatThreadPreview>[
      _ChatThreadPreview(
        chatId: 'alice',
        partnerName: 'Alice',
        partnerImg: 'https://i.pravatar.cc/150?img=32',
        timestamp: now.subtract(const Duration(minutes: 12)),
        unread: 1,
        messages: [
          {
            'id': 'alice-1',
            'text': 'Hey! Want to grab coffee later today?',
            'fromMe': false,
            'time': now.subtract(const Duration(minutes: 12)),
            'delivered': true,
            'read': false,
          },
          {
            'id': 'alice-2',
            'text': 'Sure — how about 4PM?',
            'fromMe': true,
            'time': now.subtract(const Duration(minutes: 9)),
            'delivered': true,
            'read': false,
          },
        ],
      ),
      _ChatThreadPreview(
        chatId: 'ben',
        partnerName: 'Ben',
        partnerImg: 'https://i.pravatar.cc/150?img=14',
        timestamp: now.subtract(const Duration(hours: 3)),
        unread: 0,
        messages: [
          {
            'id': 'ben-1',
            'text': "Loved your recent photos!",
            'fromMe': false,
            'time': now.subtract(const Duration(hours: 3)),
            'delivered': true,
            'read': true,
          },
        ],
      ),
      _ChatThreadPreview(
        chatId: 'chloe',
        partnerName: 'Chloe',
        partnerImg: 'https://i.pravatar.cc/150?img=5',
        timestamp: now.subtract(const Duration(days: 1, hours: 2)),
        unread: 2,
        messages: [
          {
            'id': 'chloe-1',
            'text': "Got tickets for the concert next week!",
            'fromMe': false,
            'time': now.subtract(const Duration(days: 1, hours: 2)),
            'delivered': true,
            'read': false,
          },
          {
            'id': 'chloe-2',
            'text': "Amazing! Can't wait.",
            'fromMe': true,
            'time': now.subtract(const Duration(days: 1, hours: 1, minutes: 50)),
            'delivered': true,
            'read': false,
          },
        ],
      ),
      _ChatThreadPreview(
        chatId: 'daniel',
        partnerName: 'Daniel',
        partnerImg: 'https://i.pravatar.cc/150?img=22',
        timestamp: now.subtract(const Duration(days: 2, hours: 4)),
        unread: 0,
        messages: [
          {
            'id': 'daniel-1',
            'text': "Are you free this weekend?",
            'fromMe': false,
            'time': now.subtract(const Duration(days: 2, hours: 4)),
            'delivered': true,
            'read': true,
          },
        ],
      ),
      _ChatThreadPreview(
        chatId: 'ella',
        partnerName: 'Ella',
        partnerImg: 'https://i.pravatar.cc/150?img=47',
        timestamp: now.subtract(const Duration(days: 3, hours: 1)),
        unread: 0,
        messages: [
          {
            'id': 'ella-1',
            'text': "Hey! Want to join a hike this Sunday?",
            'fromMe': false,
            'time': now.subtract(const Duration(days: 3, hours: 1)),
            'delivered': true,
            'read': true,
          },
        ],
      ),
      _ChatThreadPreview(
        chatId: 'ella',
        partnerName: 'Ella',
        partnerImg: 'https://i.pravatar.cc/150?img=47',
        timestamp: now.subtract(const Duration(days: 3, hours: 1)),
        unread: 0,
        messages: [
          {
            'id': 'ella-1',
            'text': "Hey! Want to join a hike this Sunday?",
            'fromMe': false,
            'time': now.subtract(const Duration(days: 3, hours: 1)),
            'delivered': true,
            'read': true,
          },
        ],
      ),
      _ChatThreadPreview(
        chatId: 'ella',
        partnerName: 'Ella',
        partnerImg: 'https://i.pravatar.cc/150?img=47',
        timestamp: now.subtract(const Duration(days: 3, hours: 1)),
        unread: 0,
        messages: [
          {
            'id': 'ella-1',
            'text': "Hey! Want to join a hike this Sunday?",
            'fromMe': false,
            'time': now.subtract(const Duration(days: 3, hours: 1)),
            'delivered': true,
            'read': true,
          },
        ],
      ),
      _ChatThreadPreview(
        chatId: 'ella',
        partnerName: 'Ella',
        partnerImg: 'https://i.pravatar.cc/150?img=47',
        timestamp: now.subtract(const Duration(days: 3, hours: 1)),
        unread: 0,
        messages: [
          {
            'id': 'ella-1',
            'text': "Hey! Want to join a hike this Sunday?",
            'fromMe': false,
            'time': now.subtract(const Duration(days: 3, hours: 1)),
            'delivered': true,
            'read': true,
          },
        ],
      ),
      _ChatThreadPreview(
        chatId: 'ella',
        partnerName: 'Ella',
        partnerImg: 'https://i.pravatar.cc/150?img=47',
        timestamp: now.subtract(const Duration(days: 3, hours: 1)),
        unread: 0,
        messages: [
          {
            'id': 'ella-1',
            'text': "Hey! Want to join a hike this Sunday?",
            'fromMe': false,
            'time': now.subtract(const Duration(days: 3, hours: 1)),
            'delivered': true,
            'read': true,
          },
        ],
      ),
      _ChatThreadPreview(
        chatId: 'ella',
        partnerName: 'Ella',
        partnerImg: 'https://i.pravatar.cc/150?img=47',
        timestamp: now.subtract(const Duration(days: 3, hours: 1)),
        unread: 0,
        messages: [
          {
            'id': 'ella-1',
            'text': "Hey! Want to join a hike this Sunday?",
            'fromMe': false,
            'time': now.subtract(const Duration(days: 3, hours: 1)),
            'delivered': true,
            'read': true,
          },
        ],
      ),
      _ChatThreadPreview(
        chatId: 'ella',
        partnerName: 'Ella',
        partnerImg: 'https://i.pravatar.cc/150?img=47',
        timestamp: now.subtract(const Duration(days: 3, hours: 1)),
        unread: 0,
        messages: [
          {
            'id': 'ella-1',
            'text': "Hey! Want to join a hike this Sunday?",
            'fromMe': false,
            'time': now.subtract(const Duration(days: 3, hours: 1)),
            'delivered': true,
            'read': true,
          },
        ],
      ),
      _ChatThreadPreview(
        chatId: 'ella',
        partnerName: 'Ella',
        partnerImg: 'https://i.pravatar.cc/150?img=47',
        timestamp: now.subtract(const Duration(days: 3, hours: 1)),
        unread: 0,
        messages: [
          {
            'id': 'ella-1',
            'text': "Hey! Want to join a hike this Sunday?",
            'fromMe': false,
            'time': now.subtract(const Duration(days: 3, hours: 1)),
            'delivered': true,
            'read': true,
          },
        ],
      ),
    ];

    // Create placeholder likers
    final placeholderLikers = [
      {
        'name': 'Emma',
        'img': 'https://i.pravatar.cc/150?img=45',
        'time': '2m ago',
      },
      {
        'name': 'Sophia',
        'img': 'https://i.pravatar.cc/150?img=27',
        'time': '15m ago',
      },
      {
        'name': 'Olivia',
        'img': 'https://i.pravatar.cc/150?img=16',
        'time': '1h ago',
      },
    ];

    final unreadCount = placeholders.fold<int>(0, (acc, p) => acc + p.unread);

    setState(() {
      chatPreviews = placeholders;
      incomingMessages = unreadCount;
      likers = placeholderLikers;
      incomingLikes = placeholderLikers.length;
      isLoading = false;
      likersLoading = false;
    });
  }

  void _showSubscriptionSheet() {
    debugPrint('[ChatListPage] _showSubscriptionSheet called');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
      builder: (BuildContext ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: _buildSubscriptionContent(ctx),
            );
          },
        );
      },
    );
  }

  Widget _buildSubscriptionContent(BuildContext ctx) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Subscribe to unlock',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Unlock all chats and features',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              setState(() {
                unlockedTopCount = chatPreviews.length;
              });
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Successfully subscribed!'),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color.lerp(Colors.redAccent, Colors.pinkAccent, 0.65),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Subscribe Now',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showLikersSheet(BuildContext context, Color highlightColor, bool isSubscribed) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'People who liked you',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ...likers.map((liker) => ListTile(
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(liker['img']!),
                ),
                title: Text(liker['name']!),
                subtitle: Text(liker['time']!),
              )),
            ],
          ),
        );
      },
    );
  }

  Future<void> _markPreviewRead(_ChatThreadPreview preview) async {
    preview.markAllReadLocal();
    setState(() {});
  }

  Future<void> _markPreviewDelivered(_ChatThreadPreview preview) async {
    preview.markAllDeliveredLocal();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final themeRed = Color.lerp(Colors.redAccent, Colors.pinkAccent, 0.65)!;
    final bool isSubscribed = unlockedTopCount >= chatPreviews.length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: themeRed,
        title: const Text(
          "Chats",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 2,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : chatPreviews.isEmpty
              ? Center(
                  child: Text(
                    "No chats yet",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              : ListView.separated(
                  itemCount: chatPreviews.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 0,
                    color: themeRed.withOpacity(0.13),
                    thickness: 1,
                    indent: 75,
                  ),
                  itemBuilder: (context, idx) {
                    final chat = chatPreviews[idx];

                    // Unlock top N threads (first entries). Lock from N onward.
                    final bool unlocked = idx < unlockedTopCount;
                    final bool isLocked = !unlocked;

                    return Stack(
                      children: [
                        Opacity(
                          opacity: isLocked ? 0.6 : 1.0,
                          child: ListTile(
                            leading: Stack(
                              children: [
                                CircleAvatar(
                                  backgroundImage: NetworkImage(chat.partnerImg),
                                  radius: 26,
                                ),
                                if (isLocked)
                                  Positioned.fill(
                                    child: ClipOval(
                                      child: BackdropFilter(
                                        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                        child: Container(
                                          color: Colors.black.withOpacity(0.1),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            title: isLocked
                                ? ImageFiltered(
                                    imageFilter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                                    child: Text(
                                      chat.partnerName,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: themeRed,
                                        fontSize: 16.2,
                                      ),
                                    ),
                                  )
                                : Text(
                                    chat.partnerName,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: themeRed,
                                      fontSize: 16.2,
                                    ),
                                  ),
                            subtitle: isLocked
                                ? ImageFiltered(
                                    imageFilter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                                    child: Text(
                                      chat.lastMessageText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.grey[800],
                                        fontSize: 14,
                                      ),
                                    ),
                                  )
                                : Text(
                                    chat.lastMessageText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.grey[800],
                                      fontSize: 14,
                                    ),
                                  ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _formatTimestamp(chat.timestamp),
                                  style: TextStyle(
                                    color: themeRed.withOpacity(0.8),
                                    fontSize: 13,
                                  ),
                                ),
                                if (chat.unread > 0)
                                  Container(
                                    margin: const EdgeInsets.only(top: 4),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isLocked ? Colors.grey : themeRed,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      "${chat.unread}",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            onTap: unlocked
                                ? () async {
                                    await _markPreviewRead(chat);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Opening chat with ${chat.partnerName}'),
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  }
                                : null,
                          ),
                        ),
                        if (isLocked)
                          Positioned.fill(
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () {
                                  debugPrint('[ChatListPage] Locked chat tapped, idx=$idx');
                                  _showSubscriptionSheet();
                                },
                                child: Center(
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.lock,
                                      color: Colors.white.withOpacity(0.9),
                                      size: 28,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
      //bottomNavigationBar: BottomBar(
      //  blendedRed: themeRed,
        //isSubscribed: isSubscribed,
        //onHome: () => {},
        //onLikers: () => {},
        //onChat: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ChatListPage(),),),
        //onProfile: () => Navigator.push(context, MaterialPageRoute(builder: (context) => UserSettingsPage(),),),
      //),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive, VoidCallback onTap, {int? badge}) {
    final themeRed = Color.lerp(Colors.redAccent, Colors.pinkAccent, 0.65)!;
    
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  color: isActive ? themeRed : Colors.grey,
                  size: 28,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: isActive ? themeRed : Colors.grey,
                    fontSize: 12,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
            if (badge != null && badge > 0)
              Positioned(
                top: -4,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: themeRed,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 20,
                    minHeight: 20,
                  ),
                  child: Center(
                    child: Text(
                      badge > 99 ? '99+' : badge.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inDays > 0) return "${diff.inDays}d ago";
    if (diff.inHours > 0) return "${diff.inHours}h ago";
    if (diff.inMinutes > 0) return "${diff.inMinutes}m ago";
    return "now";
  }
}
