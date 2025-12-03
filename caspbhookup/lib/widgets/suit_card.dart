// Updated SuitCard: full-width / remaining-height on mobile (inside SafeArea),
// improved tap regions (left/right center for prev/next), double-tap to like,
// and swipe left/right callbacks so parent can replace/generate a new SuitCard.
//
// Changes:
// - Added optional callbacks: onSwipeLeft, onSwipeRight
// - On mobile (screen width <= 600) the card will expand to full screen width and
//   take the remaining height above a typical bottom app bar (kBottomNavigationBarHeight)
//   while respecting SafeArea (so it won't overlap system bottom inset).
// - Tap behavior: double-tap still toggles like; single tap in the vertical center
//   region on the right advances to next image, on the left goes to previous image.
// - Horizontal fling/swipe (fast horizontal drag end) will call onSwipeLeft/onSwipeRight
//   so the parent can generate or swap in another SuitCard (Tinder-like).
//
// Usage note for parents:
// Provide onSwipeLeft/onSwipeRight to respond to swipes (e.g., remove this card and
// create a new one). onLike/onDoubleTap remain available for like/double-tap logic.

import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';

import '../pages/chat_page.dart';

class SuitCard extends StatefulWidget {
  final Map<String, dynamic> suit;
  final bool isSubscribed;
  final VoidCallback? onProfileTap;
  final VoidCallback? onShowSubscription;
  final VoidCallback? onDoubleTap;
  final Color? themeRed;

  /// Optional callback when user likes the card via double-tap
  final VoidCallback? onLike;

  /// Called when the user performs a fast swipe/fling to the left
  final VoidCallback? onSwipeLeft;

  /// Called when the user performs a fast swipe/fling to the right
  final VoidCallback? onSwipeRight;

  const SuitCard({
    Key? key,
    required this.suit,
    required this.isSubscribed,
    this.onProfileTap,
    this.onShowSubscription,
    this.onDoubleTap,
    this.onLike,
    this.themeRed,
    this.onSwipeLeft,
    this.onSwipeRight,
  }) : super(key: key);

  @override
  State<SuitCard> createState() => _SuitCardState();
}

class _SuitCardState extends State<SuitCard> with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  int _currentPage = 0;

  // like animation
  bool _liked = false;
  late final AnimationController _likeController;
  late final Animation<double> _likeScale;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _currentPage = 0;

    _likeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _likeScale = Tween<double>(begin: 0.6, end: 1.25).chain(CurveTween(curve: Curves.elasticOut)).animate(_likeController);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _likeController.dispose();
    super.dispose();
  }

  List<String> _normalizedGallery(Map<String, dynamic> suit) {
    final dynamic raw = suit['gallery'];
    List<String> gallery = [];

    if (raw is String) {
      if (raw.trim().isEmpty) {
        gallery = [];
      } else {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            gallery = decoded.map((e) => e?.toString() ?? '').where((s) => s.isNotEmpty).toList();
          } else {
            gallery = [raw];
          }
        } catch (_) {
          gallery = [raw];
        }
      }
    } else if (raw is List) {
      gallery = raw.map((e) => e?.toString() ?? '').where((s) => s.isNotEmpty).toList();
    }

    if (gallery.isEmpty) {
      final img = suit['img']?.toString() ?? '';
      if (img.isNotEmpty) gallery = [img];
    }
    if (gallery.isEmpty) {
      gallery = ['https://picsum.photos/seed/placeholder/600/800'];
    }
    return gallery;
  }

  // Move page to next image (wraps)
  void _nextImage() {
    final gallery = _normalizedGallery(widget.suit);
    if (gallery.isEmpty) return;
    final next = (_currentPage + 1) % gallery.length;
    _pageController.animateToPage(next, duration: const Duration(milliseconds: 240), curve: Curves.easeOut);
  }

  // Move page to previous image (wraps)
  void _prevImage() {
    final gallery = _normalizedGallery(widget.suit);
    if (gallery.isEmpty) return;
    final prev = (_currentPage - 1 + gallery.length) % gallery.length;
    _pageController.animateToPage(prev, duration: const Duration(milliseconds: 240), curve: Curves.easeOut);
  }

  // Called on double-tap: toggle like + notify parent
  Future<void> _handleDoubleTap() async {
    setState(() => _liked = !_liked);
    // play animation
    if (_liked) {
      _likeController.reset();
      await _likeController.forward();
    } else {
      _likeController.reverse();
    }

    widget.onLike?.call();
    widget.onDoubleTap?.call();
  }

  // Open Instagram-style highlights viewer
  void _openHighlights() {
    final gallery = _normalizedGallery(widget.suit);
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) => _HighlightsViewer(
        gallery: gallery,
        userName: widget.suit['name']?.toString() ?? 'Unknown',
        userImage: widget.suit['img']?.toString() ?? '',
        themeRed: widget.themeRed ?? Color.lerp(Colors.redAccent, Colors.pinkAccent, 0.65)!,
      ),
    );
  }

  // Handle a single tap location: if tap is on left/right center regions -> prev/next image
  // centerYRegionPct defines the vertical center band (fraction of height) that responds to left/right taps.
  void _handleSingleTapUp(TapUpDetails details, BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final local = box.globalToLocal(details.globalPosition);
    final w = box.size.width;
    final h = box.size.height;
    final centerTop = h * 0.25;
    final centerBottom = h * 0.75;

    // Only navigate if tap is within the central vertical band; otherwise treat as profile/open action.
    if (local.dy >= centerTop && local.dy <= centerBottom) {
      if (local.dx < w * 0.4) {
        _prevImage();
        return;
      } else if (local.dx > w * 0.6) {
        _nextImage();
        return;
      }
    }

    // Otherwise, if user tapped the bottom overlay area (profile), open profile.
    // We'll delegate to onProfileTap when appropriate (e.g., they tapped overlay).
    // As a fallback, do nothing here.
  }

  @override
  Widget build(BuildContext context) {
    final suit = widget.suit;
    final blendedRed = widget.themeRed ?? Color.lerp(Colors.redAccent, Colors.pinkAccent, 0.65)!;

    final media = MediaQuery.of(context);
    final screenWidth = media.size.width;

    const double breakpointWidth = 600;
    const double maxCardWidth = 480;
    final bool isMobile = screenWidth <= breakpointWidth;

    // On mobile: full width and occupy remaining height above a conventional bottom app bar
    // while respecting SafeArea (so it doesn't overlap system bottom inset).
    final double safeTop = media.padding.top;
    final double safeBottom = media.padding.bottom;
    // standard bottom navigation bar height (typical material default)
    const double navBarHeight = kBottomNavigationBarHeight;

    final double cardWidth = isMobile ? screenWidth : min(maxCardWidth, screenWidth * 0.6);

    double cardHeight;
    if (isMobile) {
      final availableHeight = media.size.height - safeTop - safeBottom - navBarHeight - 8.0; // small margin
      cardHeight = availableHeight.clamp(320.0, media.size.height); // reasonable min
    } else {
      cardHeight = isMobile ? cardWidth * 1.28 : cardWidth * 1.05;
    }

    final gallery = _normalizedGallery(suit);
    final galleryLength = gallery.length;

    final name = suit['name']?.toString() ?? 'Unknown';
    final age = suit['age']?.toString();
    final nameAge = (age != null && age.isNotEmpty) ? '$name, $age' : name;
    final location = suit['location']?.toString() ?? '';
    final about = suit['about']?.toString() ?? '';
    final occupation = suit['occupation']?.toString() ?? '';
    final userImage = suit['img']?.toString() ?? '';

    final double overlayHeight = isMobile ? cardHeight * 0.26 : cardHeight * 0.22;

    // Threshold for fling velocity (pixels/second) to consider it a swipe to change card
    const double flingVelocityThreshold = 700.0;

    return SafeArea(
      top: true,
      bottom: true,
      minimum: const EdgeInsets.symmetric(horizontal: 0),
      child: Center(
        child: SizedBox(
          width: cardWidth,
          height: cardHeight,
          child: GestureDetector(
            // detect single tap location (left/right center)
            onTapUp: (details) => _handleSingleTapUp(details, context),
            onDoubleTap: _handleDoubleTap,
            // handle fast horizontal fling to notify parent (so parent can replace/generate another SuitCard)
            onHorizontalDragEnd: (details) {
              final vx = details.velocity.pixelsPerSecond.dx;
              if (vx.abs() > flingVelocityThreshold) {
                if (vx < 0) {
                  // fling left
                  widget.onSwipeLeft?.call();
                } else {
                  // fling right
                  widget.onSwipeRight?.call();
                }
              }
            },
            behavior: HitTestBehavior.opaque,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // The PageView itself. We keep its internal horizontal swiping for images.
                PageView.builder(
                  controller: _pageController,
                  itemCount: galleryLength,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (context, index) {
                    final imageUrl = gallery[index];
                    return GestureDetector(
                      // avoid re-handling double tap here (outer GestureDetector already catches double taps)
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (details) {
                        // we intentionally don't navigate here; outer onTapUp handles left/right taps.
                      },
                      onDoubleTap: _handleDoubleTap,
                      child: Container(
                        color: Colors.grey.shade200,
                        width: double.infinity,
                        height: double.infinity,
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value: progress.expectedTotalBytes != null
                                    ? progress.cumulativeBytesLoaded / (progress.expectedTotalBytes ?? 1)
                                    : null,
                                color: blendedRed,
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey.shade300,
                              child: Center(
                                child: Icon(
                                  Icons.broken_image,
                                  size: 48,
                                  color: blendedRed.withOpacity(0.6),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),

                // Heart overlay on double-tap (animated)
                Positioned.fill(
                  child: IgnorePointer(
                    ignoring: true,
                    child: Center(
                      child: ScaleTransition(
                        scale: _likeScale,
                        child: Opacity(
                          opacity: _liked ? 1.0 : 0.0,
                          child: Icon(
                            Icons.favorite,
                            color: Colors.white.withOpacity(0.95),
                            size: 120,
                            shadows: [
                              Shadow(blurRadius: 20, color: blendedRed.withOpacity(0.6)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // User profile ring icon (top right) - Instagram-style
                Positioned(
                  top: 16,
                  right: 16,
                  child: GestureDetector(
                    onTap: _openHighlights,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            blendedRed,
                            Colors.pinkAccent,
                            Colors.orangeAccent,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: ClipOval(
                          child: userImage.isNotEmpty
                              ? Image.network(
                                  userImage,
                                  width: isMobile ? 44 : 40,
                                  height: isMobile ? 44 : 40,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      width: isMobile ? 44 : 40,
                                      height: isMobile ? 44 : 40,
                                      color: Colors.grey.shade300,
                                      child: Icon(
                                        Icons.person,
                                        color: blendedRed,
                                        size: isMobile ? 24 : 20,
                                      ),
                                    );
                                  },
                                )
                              : Container(
                                  width: isMobile ? 44 : 40,
                                  height: isMobile ? 44 : 40,
                                  color: Colors.grey.shade300,
                                  child: Icon(
                                    Icons.person,
                                    color: blendedRed,
                                    size: isMobile ? 24 : 20,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Page indicators
                if (galleryLength > 1)
                  Positioned(
                    bottom: overlayHeight + (isMobile ? 10 : 8),
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        galleryLength,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentPage == i ? (isMobile ? 14 : 12) : (isMobile ? 8 : 6),
                          height: (isMobile ? 7 : 6),
                          decoration: BoxDecoration(
                            color: _currentPage == i ? Colors.white : Colors.white.withOpacity(0.45),
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ),
                      ),
                    ),
                  ),

                // Bottom gradient overlay & meta (tappable to open profile)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: widget.onProfileTap,
                    child: Container(
                      height: overlayHeight,
                      padding: EdgeInsets.fromLTRB(16, 12, 16, isMobile ? 18 : 14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.96),
                            Colors.black.withOpacity(0.78),
                            Colors.black.withOpacity(0.54),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.25, 0.6, 1.0],
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Name + verified badge
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  nameAge,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isMobile ? 20 : 18,
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.none,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (suit['verified'] == true)
                                Padding(
                                  padding: const EdgeInsets.only(left: 8.0),
                                  child: Icon(
                                    Icons.verified,
                                    color: Colors.lightBlueAccent,
                                    size: isMobile ? 18 : 16,
                                  ),
                                ),
                            ],
                          ),

                          const SizedBox(height: 6),

                          // Location + occupation
                          Row(
                            children: [
                              if (location.isNotEmpty) ...[
                                Icon(Icons.location_on_outlined, color: Colors.white70, size: isMobile ? 14 : 13),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    location,
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: isMobile ? 13 : 12,
                                      decoration: TextDecoration.none,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                              if (occupation.isNotEmpty) ...[
                                const SizedBox(width: 10),
                                Flexible(
                                  child: Text(
                                    occupation,
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: isMobile ? 13 : 12,
                                      decoration: TextDecoration.none,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ],
                          ),

                          if (about.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              about,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isMobile ? 14 : 13,
                                decoration: TextDecoration.none,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

                // Message button - bottom-right
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatPage(
                            thread: {
                              'id': suit['name'],
                              'name': suit['name'],
                              'img': suit['img'],
                              'messages': [],
                            },
                            themeRed: blendedRed,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.all(isMobile ? 12 : 10),
                      decoration: BoxDecoration(
                        color: blendedRed.withOpacity(0.95),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: blendedRed.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.chat_bubble,
                        color: Colors.white,
                        size: isMobile ? 24 : 22,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Instagram-style Highlights Viewer (unchanged)
class _HighlightsViewer extends StatefulWidget {
  final List<String> gallery;
  final String userName;
  final String userImage;
  final Color themeRed;

  const _HighlightsViewer({
    required this.gallery,
    required this.userName,
    required this.userImage,
    required this.themeRed,
  });

  @override
  State<_HighlightsViewer> createState() => _HighlightsViewerState();
}

class _HighlightsViewerState extends State<_HighlightsViewer> with SingleTickerProviderStateMixin {
  late PageController _pageController;
  int _currentPage = 0;
  late AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    // Start first story progress
    _progressController.forward();
    _progressController.addStatusListener(_onProgressComplete);
  }

  void _onProgressComplete(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      if (_currentPage < widget.gallery.length - 1) {
        _nextStory();
      } else {
        Navigator.of(context).pop();
      }
    }
  }

  void _nextStory() {
    if (_currentPage < widget.gallery.length - 1) {
      setState(() => _currentPage++);
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _progressController.reset();
      _progressController.forward();
    } else {
      Navigator.of(context).pop();
    }
  }

  void _previousStory() {
    if (_currentPage > 0) {
      setState(() => _currentPage--);
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _progressController.reset();
      _progressController.forward();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (details) {
        final width = MediaQuery.of(context).size.width;
        if (details.globalPosition.dx < width / 3) {
          _previousStory();
        } else if (details.globalPosition.dx > width * 2 / 3) {
          _nextStory();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // Images
            PageView.builder(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.gallery.length,
              onPageChanged: (index) {
                setState(() => _currentPage = index);
              },
              itemBuilder: (context, index) {
                return Container(
                  color: Colors.black,
                  child: Center(
                    child: Image.network(
                      widget.gallery[index],
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            color: widget.themeRed,
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),

            // Progress bars at top
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              left: 8,
              right: 8,
              child: Row(
                children: List.generate(
                  widget.gallery.length,
                  (index) => Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      height: 3,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: index == _currentPage
                          ? AnimatedBuilder(
                              animation: _progressController,
                              builder: (context, child) {
                                return FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: _progressController.value,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                );
                              },
                            )
                          : index < _currentPage
                              ? Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                )
                              : const SizedBox(),
                    ),
                  ),
                ),
              ),
            ),

            // User info at top
            Positioned(
              top: MediaQuery.of(context).padding.top + 24,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: widget.userImage.isNotEmpty
                          ? Image.network(
                              widget.userImage,
                              width: 36,
                              height: 36,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 36,
                                  height: 36,
                                  color: Colors.grey.shade300,
                                  child: Icon(
                                    Icons.person,
                                    color: widget.themeRed,
                                    size: 20,
                                  ),
                                );
                              },
                            )
                          : Container(
                              width: 36,
                              height: 36,
                              color: Colors.grey.shade300,
                              child: Icon(
                                Icons.person,
                                color: widget.themeRed,
                                size: 20,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.userName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
