import 'dart:ui';
import 'package:flutter/material.dart';
import '../pages/user_profile_page.dart';
import '../pages/chat_page.dart';
import '../services/isar_service.dart';

class LikersSheet extends StatelessWidget {
  final List<Map<String, String>> likers;
  final Color highlightColor;
  final bool isSubscribed;
  final IsarService isarService;

  const LikersSheet({
    super.key,
    required this.likers,
    required this.highlightColor,
    required this.isSubscribed,
    required this.isarService,
  });

  Future<void> _openChat(BuildContext context, Map<String, String> liker) async {
    // Close sheet first
    Navigator.of(context).pop();

    final thread = {
      'id': 'chat_${liker['name']?.replaceAll(' ', '_').toLowerCase()}',
      'chatId': 'chat_${liker['name']?.replaceAll(' ', '_').toLowerCase()}',
      'name': liker['name'] ?? 'User',
      'img': liker['img'] ?? '',
      'lastMessage': '',
      'timestamp': DateTime.now().toIso8601String(),
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => ChatPage(
          thread: thread,
          themeRed: highlightColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final List<Map<String, String>> likersOldestFirst = List.from(likers.reversed);

    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        width: screenWidth,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.11),
              blurRadius: 14,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: DraggableScrollableSheet(
          initialChildSize: 0.60,
          minChildSize: 0.60,
          maxChildSize: 0.60,
          expand: false,
          builder: (_, scrollController) {
            return NotificationListener<DraggableScrollableNotification>(
              onNotification: (notification) {
                if (notification.extent <= notification.minExtent + 0.01) {
                  Navigator.of(context).pop();
                }
                return false;
              },
              child: Stack(
                children: [
                  Column(
                    children: [
                      Container(
                        width: 44,
                        height: 5,
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      Text(
                        "Liked by",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          color: highlightColor,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Build list where, when not subscribed, entries from index 2..end are blurred
                      Expanded(
                        child: ListView.builder(
                          controller: scrollController,
                          itemCount: likersOldestFirst.length,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          itemBuilder: (context, index) {
                            final liker = likersOldestFirst[index];
                            final bool locked = !isSubscribed && index >= 2;

                            // Interactive tile (first two items when not subscribed, or all when subscribed)
                            final Widget interactiveTile = ListTile(
                              onTap: locked
                                  ? null
                                  : () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (ctx) => UserProfilePage(
                                            profile: {
                                              'name': liker['name'],
                                              'img': liker['img'],
                                              'location': '',
                                              'about': '',
                                            },
                                            blendedRed: highlightColor,
                                            isSubscribed: isSubscribed,
                                            isarService: isarService,
                                          ),
                                        ),
                                      );
                                    },
                              leading: CircleAvatar(
                                backgroundImage: NetworkImage(liker['img'] ?? ''),
                                radius: 24,
                              ),
                              title: Text(
                                liker['name'] ?? '',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                liker['time'] ?? '',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 13,
                                ),
                              ),
                              trailing: locked
                                  ? Icon(
                                      Icons.chat_bubble_rounded,
                                      color: Colors.grey[400],
                                      size: 26,
                                    )
                                  : IconButton(
                                      icon: Icon(
                                        Icons.chat_bubble_rounded,
                                        color: highlightColor,
                                        size: 26,
                                      ),
                                      onPressed: () => _openChat(context, liker),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                              visualDensity: VisualDensity.compact,
                            );

                            if (!locked) {
                              return interactiveTile;
                            }

                            // Locked/blurred tile: show blurred appearance and disable all interactions
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Stack(
                                children: [
                                  // Blur the tile content
                                  ClipRect(
                                    child: ImageFiltered(
                                      imageFilter: ImageFilter.blur(sigmaX: 6.0, sigmaY: 6.0),
                                      child: AbsorbPointer(
                                        // AbsorbPointer disables taps on leading/profile and trailing icons
                                        child: Opacity(
                                          opacity: 0.95,
                                          child: interactiveTile,
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Add a subtle overlay so blurred items read as disabled
                                  Positioned.fill(
                                    child: Container(
                                      color: Colors.white.withOpacity(0.06),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      // If not subscribed show Unlock CTA floating above list (keeps previous behaviour)
                      if (!isSubscribed)
                        Positioned(
                          // Place the Unlock CTA at bottom-right above the sheet content.
                          // Since we're inside Column, we place the CTA via Stack above Expanded. To keep same layout,
                          // we render nothing here; the CTA is included via parent Stack below.
                          child: SizedBox.shrink(),
                        ),
                    ],
                  ),
                  // Unlock CTA (visible only when not subscribed)
                  if (!isSubscribed)
                    Positioned(
                      right: 16,
                      bottom: 20,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 13),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.97),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: highlightColor.withOpacity(0.08),
                                blurRadius: 6,
                                offset: const Offset(2, 2),
                              )
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.lock, size: 26, color: highlightColor),
                              const SizedBox(width: 8),
                              Text(
                                "Unlock all",
                                style: TextStyle(
                                  color: highlightColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
