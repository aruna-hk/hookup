import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'user_profile_page.dart';
import 'user_settings_page.dart';
import 'chat_list_page.dart';
import '../widgets/subscription_popup.dart';
import '../widgets/suit_card.dart';
//import '../widgets/floating_badge.dart';
import '../widgets/likers_sheet.dart';
import '../widgets/bottom_bar.dart';
import 'package:isar/isar.dart';
import '../models/user.dart';
import '../services/isar_service.dart';
import '../services/suits_service.dart';

class HomePage extends StatefulWidget {
  final IsarService isarService;
  const HomePage({Key? key, required this.isarService}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool showSubscription = false;
  Map<String, dynamic>? currentUser;
  bool _loadingUser = true;
  String? _authToken;

  List<Map<String, dynamic>> visibleCards = [];
  String? lastId;
  bool hasMoreSuits = true;
  bool isLoadingMore = false;
  bool initialLoadFailed = false;

  final Map<String, Timer> _likeTimers = {};
  final Set<String> _likeSplashIds = {};

  final ScrollController _scrollController = ScrollController();
  
  // Track card positions
  final Map<String, GlobalKey> _cardKeys = {};
  bool _isProcessingScroll = false;

  // Likers
  List<Map<String, String>> likers = [];
  int incomingLikes = 0;
  bool likersLoading = false;
  final int incomingMessages = 4;

  final SuitsService _suitsService = SuitsService();

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    _loadMockLikers();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    for (final t in _likeTimers.values) {
      t.cancel();
    }
    _likeTimers.clear();
    super.dispose();
  }

  void _scrollListener() {
    if (_isProcessingScroll || visibleCards.isEmpty) return;
    
    // Check if first card is scrolled out of view
    final firstCardId = visibleCards.first['id'].toString();
    final key = _cardKeys[firstCardId];
    
    if (key?.currentContext != null) {
      final RenderBox? box = key!.currentContext!.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        final position = box.localToGlobal(Offset.zero);
        final cardBottom = position.dy + box.size.height;
        
        // If card's bottom is above the screen (completely scrolled out)
        if (cardBottom < 0) {
          _handleCardScrolledOut(firstCardId);
        }
      }
    }
  }

Future<void> _handleCardScrolledOut(String cardId) async {
  if (_isProcessingScroll) return;
  _isProcessingScroll = true;

  // Remove top card (cardId matches first index)
  setState(() {
    visibleCards.removeWhere((card) => card['id'].toString() == cardId);
    _cardKeys.remove(cardId);
  });

  // Append new card if list < 3
  if (visibleCards.length < 3 && hasMoreSuits && !isLoadingMore) {
    await _fetchAndAppendSuit();
  }

  await Future.delayed(const Duration(milliseconds: 500));
  _isProcessingScroll = false;
}
  
  Future<void> _loadCurrentUser() async {
    setState(() {
      _loadingUser = true;
    });

    final isar = Isar.getInstance();
    User? user = isarService.getCurrentUser();
    setState(() {
      if (user != null) {
        currentUser = {
          'name': user.name,
          'img': user.img ?? 'https://randomuser.me/api/portraits/men/99.jpg',
          'location': user.location ?? '',
          'about': user.about ?? 'Edit your profile to get better matches!',
          'age': user.age?.toString() ?? '',
          'gender': user.gender ?? '',
          'mongoId': user.mongoId,
        };
        _authToken = user.token;
      } else {
        currentUser = {
          'name': 'You',
          'img': 'https://randomuser.me/api/portraits/men/99.jpg',
          'location': 'Nairobi',
          'about': 'Edit your profile to get better matches!',
          'age': '28',
          'gender': 'Male',
        };
      }
      _loadingUser = false;
    });

    if (_authToken != null) {
      await _loadInitialSuits();
    } else {
      setState(() {
        initialLoadFailed = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to view matches')),
      );
    }
  }

  Future<void> _loadInitialSuits() async {
    if (_authToken == null) return;

    setState(() {
      isLoadingMore = true;
      visibleCards = [];
      _cardKeys.clear();
      lastId = null;
      hasMoreSuits = true;
      initialLoadFailed = false;
      _isProcessingScroll = false;
    });

    try {
      final response = await _suitsService.fetchSuits(
        token: _authToken!,
        lastId: null,
        limit: 3, // Load max three initial cards
      );

      final List<dynamic> data = response['suits'] ?? response['data'] ?? [];
      final bool more = response['hasMore'] ?? false;
      final String? nextLastId = response['lastId'];

      final List<Map<String, dynamic>> newSuits = data.map((item) {
        return {
          'id': item['_id'] ?? item['id'],
          'mongoId': item['_id'] ?? item['id'],
          'name': '${item['name']}${item['age'] != null ? ", ${item['age']}" : ""}',
          'img': (item['gallery'] != null && (item['gallery'] as List).isNotEmpty)
              ? item['gallery'][0]
              : item['img'] ?? 'https://via.placeholder.com/600x800',
          'location': item['location'] ?? '',
          'about': item['about'] ?? '',
          'gallery': item['gallery'] ?? [item['img'] ?? 'https://via.placeholder.com/600x800'],
          'age': item['age'],
          'gender': item['gender'],
          'hobbies': item['hobbies'] ?? [],
          'interests': item['interests'] ?? [],
        };
      }).toList();

      setState(() {
        visibleCards = newSuits;
        lastId = nextLastId;
        hasMoreSuits = more;
        isLoadingMore = false;
        initialLoadFailed = false;
        
        // Create keys for new cards
        for (var card in visibleCards) {
          final cardId = card['id'].toString();
          if (!_cardKeys.containsKey(cardId)) {
            _cardKeys[cardId] = GlobalKey();
          }
        }
      });

      print('📋 Initial load: ${visibleCards.length} cards loaded');
    } catch (e) {
      setState(() {
        isLoadingMore = false;
        initialLoadFailed = true;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load matches: ${e.toString()}')),
        );
      }
    }
  }

Future<void> _fetchAndAppendSuit() async {
  if (_authToken == null || isLoadingMore || !hasMoreSuits) return;
  setState(() => isLoadingMore = true);

  try {
    final response = await _suitsService.fetchSuits(
      token: _authToken!,
      lastId: lastId,
      limit: 1,
    );

    final List<dynamic> data = response['suits'] ?? response['data'] ?? [];
    final bool more = response['hasMore'] ?? false;
    final String? nextLastId = response['lastId'];

    if (data.isNotEmpty) {
      final item = data[0];
      
      final newSuit = {
  'id': item['_id'] ?? item['id'],
  'mongoId': item['_id'] ?? item['id'],
  'name': '${item['name']}${item['age'] != null ? ", ${item['age']}" : ""}',
  'img': (item['gallery'] != null && (item['gallery'] as List).isNotEmpty)
      ? item['gallery'][0]
      : item['img'] ?? 'https://via.placeholder.com/600x800',
  'location': item['location'] ?? '',
  'about': item['about'] ?? '',
  'gallery': item['gallery'] ?? [item['img'] ?? 'https://via.placeholder.com/600x800'],
  'age': item['age'],
  'gender': item['gender'],
  'hobbies': item['hobbies'] ?? [],
  'interests': item['interests'] ?? [],
};

      setState(() {
        visibleCards.add(newSuit); // <-- append only
        lastId = nextLastId;
        hasMoreSuits = more;
        final cardId = newSuit['id'].toString();
        _cardKeys[cardId] = GlobalKey();
      });
      print('✅ New card appended: ${newSuit['name']} (Total: ${visibleCards.length})');
    } else {
      setState(() {
        isLoadingMore = false;
        hasMoreSuits = false;
      });
      print('⚠️ No more suits available');
    }
  } catch (e) {
    setState(() => isLoadingMore = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load match: ${e.toString()}')),
      );
    }
  }
}

  void _onLikeTap(String cardId, Map<String, dynamic> suit) {
    if (_likeTimers.containsKey(cardId)) {
      _likeTimers[cardId]!.cancel();
      _likeTimers.remove(cardId);
    }

    setState(() {
      _likeSplashIds.add(cardId);
    });

    if (_authToken != null) {
      _suitsService
          .likeUser(token: _authToken!, targetUserId: suit['mongoId'])
          .catchError((err) {});
    }

    _likeTimers[cardId] = Timer(const Duration(milliseconds: 800), () {
      _likeTimers.remove(cardId);
      if (mounted) {
        setState(() {
          _likeSplashIds.remove(cardId);
        });
      }
    });
  }

  Future<void> _loadMockLikers() async {
    setState(() {
      likersLoading = true;
    });
    await Future.delayed(const Duration(milliseconds: 120));
    setState(() {
      likers = [
        {'name': 'Amina', 'img': 'https://i.pravatar.cc/100?img=5', 'time': '2h'},
        {'name': 'John', 'img': 'https://i.pravatar.cc/100?img=12', 'time': '5h'},
        {'name': 'Sara', 'img': 'https://i.pravatar.cc/100?img=22', 'time': '1d'},
      ];
      incomingLikes = likers.length;
      likersLoading = false;
    });
  }

  void _showSubscriptionPopup() {
    setState(() => showSubscription = true);
  }

  void _hideSubscriptionPopup() {
    setState(() => showSubscription = false);
  }

  void _handleSubscribe(String plan) {
    setState(() => showSubscription = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('You subscribed to $plan!')),
    );
  }

  void _showLikersSheet(BuildContext context, Color highlightColor, bool isSubscribed) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return LikersSheet(
          likers: likers,
          highlightColor: highlightColor,
          isSubscribed: isSubscribed,
          isarService: widget.isarService,
        );
      },
    );
  }

  void _showProfileDrawer(Color blendedRed) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserSettingsPage(
          user: currentUser ??
              {
                'name': 'You',
                'img': 'https://randomuser.me/api/portraits/men/99.jpg',
                'location': 'Nairobi',
                'about': 'Edit your profile to get better matches!',
                'age': '28',
                'gender': 'Male',
              },
          themeRed: blendedRed,
          isarService: widget.isarService,
        ),
      ),
    );

    if (result == true) {
      _loadCurrentUser();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color blendedRed = Color.lerp(Colors.redAccent, Colors.pinkAccent, 0.65)!;
    final bool isSubscribed = false;

    final double bottom = kBottomNavigationBarHeight + MediaQuery.of(context).padding.bottom + 8;
    final double width = MediaQuery.of(context).size.width;

    final bool allSuitsExhausted = !hasMoreSuits && visibleCards.isEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      body: _loadingUser
          ? const Center(child: CircularProgressIndicator())
          : initialLoadFailed
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      const Text(
                        'Failed to load matches',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Please check your connection and try again',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _loadInitialSuits,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: blendedRed,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                )
              : Stack(
                  children: [
                    if (visibleCards.isEmpty && isLoadingMore)
                      const Center(child: CircularProgressIndicator())
                    else if (allSuitsExhausted)
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.favorite_border, size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              'You\'ve seen all matches!',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[700],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Pull down to refresh or check back later',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: _loadInitialSuits,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Refresh'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: blendedRed,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (visibleCards.isEmpty)
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.favorite_border, size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              'No matches yet',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[700],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Check back soon for new connections!',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: _loadInitialSuits,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Refresh'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: blendedRed,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      RefreshIndicator(
                        onRefresh: _loadInitialSuits,
                        color: blendedRed,
                        child: ListView.builder(
                          controller: _scrollController,
                          itemCount: visibleCards.length,
                          padding: EdgeInsets.only(
                            bottom: 80,
                            left: 0,
                            right: 0,
                            top: MediaQuery.of(context).padding.top,
                          ),
                          itemBuilder: (context, index) {
                            final suit = visibleCards[index];
                            final cardKey = suit['id'].toString();
                            
                            // Ensure we have a key for this card
                            if (!_cardKeys.containsKey(cardKey)) {
                              _cardKeys[cardKey] = GlobalKey();
                            }

                            return Padding(
                              key: _cardKeys[cardKey],
                              padding: const EdgeInsets.only(bottom: 26),
                              child: GestureDetector(
                                onDoubleTap: () => _onLikeTap(cardKey, suit),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    SuitCard(
                                      key: ValueKey(cardKey),
                                      isSubscribed: isSubscribed,
                                      suit: suit,
                                      blendedRed: blendedRed,
                                      // Removed trackVisibility: false since it's no longer a property
                                      onProfileTap: () async {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (ctx) => UserProfilePage(
                                              profile: {
                                                'name': suit['name'],
                                                'img': suit['img'],
                                                'gallery': suit['gallery'],
                                                'about': suit['about'],
                                                'location': suit['location'],
                                                'mongoId': suit['mongoId'],
                                                'age': suit['age'],
                                                'gender': suit['gender'],
                                                'hobbies': suit['hobbies'],
                                                'interests': suit['interests'],
                                              },
                                              blendedRed: blendedRed,
                                              isSubscribed: isSubscribed,
                                              isarService: widget.isarService,
                                            ),
                                          ),
                                        );
                                      },
                                      onShowSubscription: _showSubscriptionPopup,
                                      onDoubleTap: () => _onLikeTap(cardKey, suit),
                                    ),
                                    if (_likeSplashIds.contains(cardKey))
                                      Positioned.fill(
                                        child: IgnorePointer(
                                          child: Center(
                                            child: TweenAnimationBuilder<double>(
                                              tween: Tween(begin: 0.6, end: 1.2),
                                              duration: const Duration(milliseconds: 400),
                                              curve: Curves.easeOutBack,
                                              builder: (context, scale, child) {
                                                return TweenAnimationBuilder<double>(
                                                  tween: Tween(begin: 1.0, end: 0.0),
                                                  duration: const Duration(milliseconds: 600),
                                                  curve: Curves.easeIn,
                                                  builder: (context, opacity, _) {
                                                    return Opacity(
                                                      opacity: opacity,
                                                      child: Transform.scale(
                                                        scale: scale,
                                                        child: Icon(
                                                          Icons.favorite,
                                                          color: Colors.white,
                                                          size: 80,
                                                          shadows: [
                                                            Shadow(
                                                              blurRadius: 20,
                                                              color: blendedRed.withOpacity(0.8),
                                                              offset: const Offset(0, 4),
                                                            ),
                                                            const Shadow(
                                                              blurRadius: 40,
                                                              color: Colors.black26,
                                                              offset: Offset(0, 8),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    if (showSubscription)
                      Positioned(
                        top: MediaQuery.of(context).padding.top + 8,
                        left: 0,
                        right: 0,
                        bottom: bottom,
                        child: Container(
                          width: width,
                          color: Colors.transparent,
                          child: Material(
                            color: Colors.transparent,
                            child: SubscriptionPopup(
                              onClose: _hideSubscriptionPopup,
                              onSubscribe: (plan) => _handleSubscribe(plan),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
      bottomNavigationBar: BottomBar(
        blendedRed: blendedRed,
        isSubscribed: isSubscribed,
        likers: likers,
        incomingLikes: incomingLikes,
        incomingMessages: incomingMessages,
        onHome: () {
          _loadInitialSuits();
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOut,
            );
          }
        },
        onLikers: () => _showLikersSheet(context, blendedRed, isSubscribed),
        onChat: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatListPage(
                isarService: widget.isarService,
                initialLikers: likers,
                initialIncomingLikes: incomingLikes,
                initialIncomingMessages: incomingMessages,
              ),
            ),
          );
        },
        onProfile: () => _showProfileDrawer(blendedRed),
      ),
    );
  }
}
