import 'package:flutter/material.dart';
import 'package:isar/isar.dart';

import '../services/suits_service.dart';
import '../services/isar_service.dart';
import '../widgets/suit_card.dart';
import '../widgets/bottom_bar.dart';
import '../pages/chat_list_page.dart';

class HomePage extends StatefulWidget {
  final IsarService isarService;
  const HomePage({Key? key, required this.isarService}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

/// HomePage now shows a single interactive SuitCard at a time.
/// Gestures:
/// - Single tap (left/right half) => move to previous/next image inside the card
/// - Double tap => like the card (handled inside SuitCard)
/// - Swipe left (pan) across the card => advance to next suit (fetch more if needed)
class _HomePageState extends State<HomePage> {
  final SuitsService _suitsService = SuitsService();
  List<Map<String, dynamic>> suits = [];
  String? _authToken;

  bool isSubscribed = false;

  // index of the currently visible suit in suits list
  int currentIndex = 0;

  // small drag tracking for swipe to next card
  double _dragDx = 0.0;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _loadInitialSuits();
  }

  Future<void> _loadCurrentUser() async {
    final user = await widget.isarService.getCurrentUser();
    setState(() {
      _authToken = user?.token;
    });
  }

  Future<void> _loadInitialSuits() async {
    await _loadCurrentUser();
    if (_authToken == null) {
      // still render placeholder if no token
      setState(() {
        suits = [];
        currentIndex = 0;
      });
      return;
    }

    try {
      final response = await _suitsService.fetchSuits(token: _authToken!, lastId: null, limit: 6);
      final List<dynamic> data = response['suits'] ?? response['data'] ?? [];
      final newSuits = data.map<Map<String, dynamic>>((item) {
        return {
          'id': item['_id'] ?? item['id'],
          'mongoId': item['_id'] ?? item['id'],
          'name': item['name'] ?? 'Unknown',
          'img': (item['gallery'] != null && (item['gallery'] as List).isNotEmpty) ? item['gallery'][0] : item['img'] ?? 'https://via.placeholder.com/600x800',
          'location': item['location'] ?? '',
          'about': item['about'] ?? '',
          'gallery': item['gallery'] ?? [item['img'] ?? 'https://via.placeholder.com/600x800'],
          'age': item['age'],
          'gender': item['gender'],
          'verified': item['verified'] ?? false,
          'occupation': item['occupation'] ?? '',
          'hobbies': item['hobbies'] ?? [],
          'interests': item['interests'] ?? [],
        };
      }).toList();

      setState(() {
        suits = newSuits;
        currentIndex = 0;
      });
    } catch (e) {
      debugPrint('Failed to load suits: $e');
    }
  }

  Future<void> _fetchMoreSuits() async {
    if (_authToken == null) return;
    final lastId = suits.isNotEmpty ? suits.last['mongoId'] : null;
    try {
      final response = await _suitsService.fetchSuits(token: _authToken!, lastId: lastId, limit: 6);
      final List<dynamic> data = response['suits'] ?? response['data'] ?? [];
      final newSuits = data.map<Map<String, dynamic>>((item) {
        return {
          'id': item['_id'] ?? item['id'],
          'mongoId': item['_id'] ?? item['id'],
          'name': item['name'] ?? 'Unknown',
          'img': (item['gallery'] != null && (item['gallery'] as List).isNotEmpty) ? item['gallery'][0] : item['img'] ?? 'https://via.placeholder.com/600x800',
          'location': item['location'] ?? '',
          'about': item['about'] ?? '',
          'gallery': item['gallery'] ?? [item['img'] ?? 'https://via.placeholder.com/600x800'],
          'age': item['age'],
          'gender': item['gender'],
          'verified': item['verified'] ?? false,
          'occupation': item['occupation'] ?? '',
          'hobbies': item['hobbies'] ?? [],
          'interests': item['interests'] ?? [],
        };
      }).toList();

      if (newSuits.isNotEmpty) {
        setState(() {
          suits.addAll(newSuits);
        });
      }
    } catch (e) {
      debugPrint('Failed to fetch more suits: $e');
    }
  }

  void _advanceCard() {
    if (_isAnimating) return;
    if (currentIndex < suits.length - 1) {
      setState(() {
        currentIndex++;
      });
      // prefetch more if we're close to end
      if (suits.length - currentIndex <= 3) {
        _fetchMoreSuits();
      }
    } else {
      // no more suits yet - try fetch then advance if available
      _fetchMoreSuits().then((_) {
        if (currentIndex < suits.length - 1) {
          setState(() => currentIndex++);
        }
      });
    }
  }

  void _previousCard() {
    if (_isAnimating) return;
    if (currentIndex > 0) {
      setState(() => currentIndex--);
    }
  }

  // Called from child when user double-taps (we can increment likes or persist)
  void _onLike() {
    // TODO: call API to register like if desired
    debugPrint('Liked suit ${suits.isNotEmpty ? suits[currentIndex]['id'] : 'unknown'}');
  }

  @override
  Widget build(BuildContext context) {
    final hasSuit = suits.isNotEmpty && currentIndex >= 0 && currentIndex < suits.length;
    final currentSuit = hasSuit ? suits[currentIndex] : null;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: hasSuit
                    ? GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onHorizontalDragUpdate: (details) {
                          // track horizontal drag for a light swipe UX (we use dx to give a little feedback)
                          setState(() => _dragDx += details.delta.dx);
                        },
                        onHorizontalDragEnd: (details) {
                          final velocity = details.primaryVelocity ?? 0.0;
                          // if user swiped left fast enough or dragged left beyond threshold, advance
                          if (velocity < -600 || _dragDx < -120) {
                            _advanceCard();
                          } else if (velocity > 600 || _dragDx > 120) {
                            _previousCard();
                          }
                          // reset drag
                          setState(() => _dragDx = 0.0);
                        },
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 360),
                          transitionBuilder: (child, animation) {
                            // slide left when new child appears if advancing, slide right if going back
                            final inFromRight = Tween<Offset>(
                              begin: const Offset(1.0, 0.0),
                              end: Offset.zero,
                            ).animate(animation);
                            final inFromLeft = Tween<Offset>(
                              begin: const Offset(-1.0, 0.0),
                              end: Offset.zero,
                            ).animate(animation);
                            final outToLeft = Tween<Offset>(
                              begin: Offset.zero,
                              end: const Offset(-1.0, 0.0),
                            ).animate(animation);
                            final outToRight = Tween<Offset>(
                              begin: Offset.zero,
                              end: const Offset(1.0, 0.0),
                            ).animate(animation);

                            // detect direction by comparing child.key with current suit id
                            return SlideTransition(
                              position: animation.status == AnimationStatus.reverse
                                  ? inFromLeft
                                  : inFromRight,
                              child: FadeTransition(opacity: animation, child: child),
                            );
                          },
                          child: Container(
                            key: ValueKey(currentSuit?['mongoId'] ?? 'empty-${currentIndex}'),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                            child: SuitCard(
                              suit: currentSuit ?? {'name': 'No suits', 'img': 'https://via.placeholder.com/600x800'},
                              isSubscribed: isSubscribed,
                              onProfileTap: () {
                                // open profile page if needed
                                Navigator.of(context).push(MaterialPageRoute(builder: (_) {
                                  // placeholder: reuse ChatListPage to show something
                                  return const ChatListPage();
                                }));
                              },
                              onDoubleTap: () {},
                              onLike: _onLike,
                            ),
                          ),
                        ),
                      )
                    : Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('No profiles available', style: TextStyle(fontSize: 18)),
                              const SizedBox(height: 8),
                              ElevatedButton(
                                onPressed: _loadInitialSuits,
                                child: const Text('Reload'),
                              )
                            ],
                          ),
                        ),
                      ),
              ),
            ),
            // bottom bar (keep your existing BottomBar widget)
            BottomBar(
              onHome: () {
                _loadInitialSuits();
              },
              onChat: () {
                // navigate to chat list
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ChatListPage()));
              },
              messages: 1,
              likes: 23,
            ),
          ],
        ),
      ),
    );
  }
}
