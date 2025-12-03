import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../widgets/love_button.dart';
import 'login_page.dart';
import 'signup_page.dart';
import 'home_page.dart';
import 'chat_page.dart';
import '../services/isar_service.dart';
import '../models/user.dart';

class StartPage extends StatelessWidget {
  final IsarService isarService;
  const StartPage({Key? key, required this.isarService}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const Color accentPink = Color(0xFFff5177);

    return FutureBuilder<User?>(
      future: isarService.getCurrentUser(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // Loading indicator while fetching user
          return const Scaffold(
            backgroundColor: Color(0xFFFF0069),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          // User exists, navigate to Home
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => HomePage(isarService: isarService),
              ),
            );
          });
          return const SizedBox.shrink();
        }

        // No user found, show redesigned sign up/login UI with inscribed pages
        final mq = MediaQuery.of(context);
        final deviceWidth = mq.size.width;
        final deviceHeight = mq.size.height;
        final bool isLandscape = deviceWidth > deviceHeight;

        // Responsive sizing tailored to reproduce the diagonal overlap from the image:
        // - front card (Home) is larger and sits above
        // - back card (Chat) is slightly smaller, placed lower and behind
        final frontWidth = (deviceWidth * 0.66).clamp(220.0, 420.0); // slightly reduced a bit
        final frontHeight = (deviceHeight * (isLandscape ? 0.78 : 0.62)).clamp(340.0, 820.0);

        final backWidth = (deviceWidth * 0.52).clamp(180.0, frontWidth - 32.0);
        final backHeight = (deviceHeight * (isLandscape ? 0.70 : 0.52)).clamp(300.0, frontHeight - 40.0);

        return Scaffold(
          backgroundColor: const Color(0xFFFF0069),
          body: SafeArea(
            child: Stack(
              children: [
                // Top app title
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 28.0),
                    child: Text(
                      'Find Someone',
                      style: const TextStyle(
                        fontFamily: 'Pacifico',
                        fontSize: 36,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black54,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Center area with the two inscribed "device" cards positioned like the image:
                // Render Home first (so it is underneath), then render Chat afterwards so it overlays Home.
                Center(
                  child: SizedBox(
                    height: frontHeight + 40,
                    child: LayoutBuilder(builder: (context, constraints) {
                      final maxCardAreaWidth = (constraints.maxWidth * 0.90).clamp(300.0, 1000.0);

                      return Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          // soft background frame
                          Positioned.fill(
                            child: Align(
                              alignment: Alignment.center,
                              child: Container(
                                width: maxCardAreaWidth,
                                height: frontHeight + 28,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.02),
                                  borderRadius: BorderRadius.circular(28),
                                ),
                              ),
                            ),
                          ),

                          // Front card (Home) - upper/left, rotated counter-clockwise and slightly reduced width
                          Positioned(
                            left: -(isLandscape ? 20.0 : 18.0),
                            top: -(isLandscape ? 6.0 : 10.0),
                            child: Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..rotateZ(-12 * math.pi / 180)
                                ..scale(isLandscape ? 1.00 : 1.02),
                              child: InscribedDevice(
                                width: frontWidth,
                                height: frontHeight,
                                radius: 18.0,
                                child: MockHomePageInscribed(accent: accentPink),
                              ),
                            ),
                          ),

                          // Back card (Chat) overlaying Home - slightly lower/right, rotated clockwise
                          // Placed after Home so it's painted on top.
                          // Moved almost to the bottom of the composition by using a larger negative bottom offset
                          // relative to the frontHeight so it visually sits near the bottom.
                          Positioned(
                            right: deviceWidth * 0.01,
                            bottom: -(isLandscape ? frontHeight * 0.28 : frontHeight * 0.30),
                            child: Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..rotateZ(8 * math.pi / 180)
                                ..scale(isLandscape ? 0.96 : 0.98),
                              child: InscribedDevice(
                                width: backWidth,
                                height: backHeight,
                                radius: 18.0,
                                child: MockChatPageInscribed(accent: accentPink),
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),

                // Bottom CTA buttons
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 36.0, left: 20, right: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        LoveButton(
                          text: "Sign Up",
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (ctx) =>
                                    SignupPage(parentContext: context, isarService: isarService),
                              ),
                            );
                          },
                        ),
                        LoveButton(
                          text: "Login",
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (ctx) =>
                                    LoginPage(parentContext: context, isarService: isarService),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Framed "device" card used to inscribe a page preview.
/// `radius` controls corner rounding of the outer frame; set to 0 to keep square.
class InscribedDevice extends StatelessWidget {
  final double width;
  final double height;
  final double radius;
  final Widget child;

  const InscribedDevice({
    Key? key,
    required this.width,
    required this.height,
    required this.child,
    this.radius = 18.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.36), blurRadius: 18, offset: const Offset(0, 10)),
        ],
        border: Border.all(color: Colors.grey.shade200, width: 1.0),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          children: [
            // inner bezel - no padding
            Positioned.fill(
              child: child,
            ),
            // small top notch (rounded)
            Positioned(
              top: 0,
              left: width / 2 - 28,
              child: Container(
                width: 56,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(radius / 3),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mock Home preview updated to match the uploaded image composition:
/// - Each profile card is sized so the inscribed view shows one full card + 1/4 of the next.
/// - Top-left name/location pill (rounded) with avatar (reduced size).
/// - Bottom-left bio text with shadow.
/// - Floating circular chat FAB bottom-right inside the card.
/// - Bottom app bar added inside the inscribed Home to match the image.
class MockHomePageInscribed extends StatelessWidget {
  final Color accent;
  MockHomePageInscribed({Key? key, required this.accent}) : super(key: key);

  final List<Map<String, String>> profiles = List.generate(
    6,
    (i) => {
      'name': ['Zoe', 'Amina', 'Liam', 'Maya', 'Noah', 'Ivy'][i % 6],
      'age': ['40', '42', '28', '24', '27', '30'][i % 6],
      'location': ['Addis Ababa', 'Mombasa', 'Nairobi', 'Kigusi', 'Kigali', 'Dar'][i % 6],
      'img': 'https://picsum.photos/seed/home$i/900/600',
      'bio': [
        'Fitness fan, coffee aficionado and movie buff.',
        'Nature lover, traveler and foodie.',
        'Tech geek who loves weekend hikes.',
        'Artist & photographer capturing city life.',
        'Weekend cyclist and book lover.',
        'Gardener and piano player.'
      ][i % 6],
    },
  );

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: LayoutBuilder(builder: (context, constraints) {
        // Reduce navBarHeight and remove bottom padding so app bar sits flush to bottom of the inscribed card
        final double navBarHeight = 45.0; // reduced to 45 as requested
        final double paddingVertical = 0.0; // no padding so app bar touches bottom
        final double available = constraints.maxHeight - navBarHeight - paddingVertical;
        // cardHeight: available == 1.25 * cardHeight => cardHeight = available / 1.25
        final double cardHeight = (available / 1.25).clamp(140.0, available);

        return Column(
          children: [
            // cards preview area (one full card + 1/4 of next visible)
            SizedBox(
              height: available,
              child: ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: profiles.length,
                padding: EdgeInsets.zero,
                itemBuilder: (ctx, idx) {
                  final p = profiles[idx];
                  return SizedBox(
                    height: cardHeight,
                    child: Stack(
                      children: [
                        // full-bleed background image
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: NetworkImage(p['img']!),
                                fit: BoxFit.cover,
                                colorFilter: ColorFilter.mode(Colors.black26, BlendMode.darken),
                              ),
                              borderRadius: BorderRadius.zero, // explicit: no rounded corners
                            ),
                          ),
                        ),

                        // top-left pill: avatar + name + age + location (reduced sizes)
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.12),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                )
                              ],
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(radius: 12, backgroundImage: NetworkImage(p['img']!)),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${p['name']}, ${p['age']}',
                                      style: TextStyle(
                                        color: Colors.pink.shade400,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12, // reduced
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        Icon(Icons.location_on, size: 11, color: Colors.pink.shade200),
                                        const SizedBox(width: 4),
                                        Text(
                                          p['location']!,
                                          style: TextStyle(fontSize: 10, color: Colors.grey[700]), // reduced
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        // bottom-left bio with shadow
                        Positioned(
                          bottom: 14,
                          left: 12,
                          right: 96, // leave room for FAB
                          child: Text(
                            p['bio']!,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.7),
                                  offset: const Offset(0, 2),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                          ),
                        ),

                        // small circular chat FAB in bottom-right of the card
                        Positioned(
                          bottom: 14,
                          right: 12,
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.18),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                )
                              ],
                            ),
                            child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // bottom app bar inside the inscribed Home card (matches uploaded UI)
            Container(
              height: navBarHeight,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.zero, // keep rectangular (no curve)
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Icon(Icons.home, color: Colors.white),
                  // heart with badge
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(Icons.favorite, color: Colors.white),
                      Positioned(
                        top: -6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Text('3', style: TextStyle(fontSize: 11, color: accent)),
                        ),
                      ),
                    ],
                  ),
                  // chat with badge (0)
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(Icons.chat_bubble_outline, color: Colors.white),
                      Positioned(
                        top: -6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Text('0', style: TextStyle(fontSize: 11, color: accent)),
                        ),
                      ),
                    ],
                  ),
                  Icon(Icons.person_outline, color: Colors.white),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}

/// Mock Chat preview (rounded header/bubbles, kept simple)
class MockChatPageInscribed extends StatelessWidget {
  final Color accent;
  MockChatPageInscribed({Key? key, required this.accent}) : super(key: key);

  final List<Map<String, dynamic>> messages = [
    {'text': 'Hey! How are you?', 'me': false},
    {'text': 'I\'m good — exploring the city today.', 'me': true},
    {'text': 'Nice! Any recommendations?', 'me': false},
  ];

  @override
  Widget build(BuildContext context) {
    final partnerImg = 'https://picsum.photos/seed/chat/100/100';
    return Material(
      color: Colors.white,
      child: Column(
        children: [
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: accent,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                const SizedBox(width: 6),
                CircleAvatar(radius: 14, backgroundImage: NetworkImage(partnerImg)),
                const SizedBox(width: 8),
                const Text('Amina, 42', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: messages.length,
                itemBuilder: (ctx, idx) {
                  final m = messages[idx];
                  final isMe = m['me'] as bool;
                  return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isMe ? accent.withOpacity(0.95) : Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        m['text'],
                        style: TextStyle(
                          color: isMe ? Colors.white : Colors.black87,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: const Text(
                      'Type your message...',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.send, color: Colors.white, size: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
