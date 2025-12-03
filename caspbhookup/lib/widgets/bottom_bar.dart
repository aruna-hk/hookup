import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:core';
import 'dart:async';
import 'floating_badge.dart';
import '../pages/home_page.dart';
import '../pages/user_settings_page.dart';
import '../pages/chat_list_page.dart';
import '../widgets/likers_sheet.dart';

class BottomBar extends StatefulWidget implements PreferredSizeWidget {
  //final Color blendedRed;
  final VoidCallback onHome;
  final VoidCallback onChat;
  final int messages;
  final int likes;

  const BottomBar({
    Key? key,
    //required this.blendedRed,
    required this.onHome,
    required this.onChat,
    required this.messages,
    required this.likes,
  }) : super(key: key);

  @override
  Size get preferredSize => const Size.fromHeight(50);

  @override
  State<BottomBar> createState() => _BottomBarState();
}

class _BottomBarState extends State<BottomBar> {
  //int _likerCount = 0;
  //int _incomingLikes = 0;
  //int _incomingMessages = 0;
  //bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    //_fetchNotificationCounts();
  }
  /// Call this method to refresh counts (e.g., when app returns to foreground)

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Color.lerp(Colors.redAccent, Colors.pinkAccent, 0.65)!.withOpacity(1),
        border: Border(
          top: BorderSide(
            color: Color.lerp(Colors.redAccent, Colors.pinkAccent, 0.65)!.withOpacity(0.38),
            width: 1.2,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Color.lerp(Colors.redAccent, Colors.pinkAccent, 0.65)!.withOpacity(0.38).withOpacity(0.13),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        child: SizedBox(
          height: widget.preferredSize.height,
          child: Row(
            children: [
              Expanded(
                child: Center(
                  child: IconButton(
                    icon: const Icon(Icons.home, color: Colors.white, size: 28),
                    onPressed: widget.onHome,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: GestureDetector(
                    onTap: () => {},
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(Icons.favorite, color: Colors.white, size: 28),
                        Positioned(
                          right: -7,
                          top: -10,
                          child: FloatingBadge(
                            count: widget.likes,
                            bgColor: Color.lerp(Colors.redAccent, Colors.pinkAccent, 0.65)!,
                            textColor: Colors.white,
                            borderColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: GestureDetector(
                    onTap: widget.onChat,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(Icons.chat_bubble_rounded, color: Colors.white, size: 28),
                        Positioned(
                          right: -7,
                          top: -10,
                          child: FloatingBadge(
                            count: widget.messages,
                            bgColor: Color.lerp(Colors.redAccent, Colors.pinkAccent, 0.65)!,
                            textColor: Colors.white,
                            borderColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: IconButton(
                    icon: const Icon(Icons.account_circle, color: Colors.white, size: 28),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => UserSettingsPage(),),),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
