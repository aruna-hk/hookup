import 'package:flutter/material.dart';
import '../widgets/profile_drawer.dart';
import 'chat_page.dart';
import '../services/isar_service.dart';
import 'dart:convert';
/// Helper to normalize incoming dynamic list values into List<String>.
List<String> _toStringList(dynamic raw) {
  if (raw == null) return <String>[];
  if (raw is List) {
    return raw.map((e) => e == null ? '' : e.toString()).where((s) => s.isNotEmpty).toList();
  }
  if (raw is String) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return <String>[];
    try {
      final decoded = json.decode(trimmed);
      if (decoded is List) {
        return decoded.map((e) => e == null ? '' : e.toString()).where((s) => s.isNotEmpty).toList();
      }
    } catch (_) {
      // not JSON - treat as single item
      return [trimmed];
    }
  }
  return <String>[];
}

class UserProfilePage extends StatelessWidget {
  final Map<String, dynamic> profile;
  final Color? blendedRed;
  final bool isSubscribed;
  final IsarService isarService;

  const UserProfilePage({
    Key? key,
    required this.profile,
    this.blendedRed,
    this.isSubscribed = false,
    required this.isarService,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color themeRed = blendedRed ?? Color.lerp(Colors.redAccent, Colors.pinkAccent, 0.65)!;
    final String name = profile['name']?.toString() ?? '';
    final String location = profile['location']?.toString() ?? '';
    final String img = profile['img']?.toString() ?? '';
    final String about = profile['about']?.toString() ?? '';
    final String age = profile['age']?.toString() ?? '24';
    final String gender = profile['gender']?.toString() ?? 'Female';
    final String orientation = profile['orientation']?.toString() ?? '';
    final String lookingFor = profile['lookingFor'] is List
        ? (profile['lookingFor'] as List).map((e) => e.toString()).join(', ')
        : (profile['lookingFor']?.toString() ?? '');
    final String occupation = profile['occupation']?.toString() ?? '';
    final String education = profile['education']?.toString() ?? '';
    final String status = profile['status']?.toString() ?? '';
    final String religion = profile['religion']?.toString() ?? '';
    final String height = profile['height']?.toString() ?? '';
    final String preferenceDesc = profile['preferenceDesc']?.toString() ??
        "Looking for someone who shares my love for adventure and laughter.";

    // Normalize list fields safely
    final List<String> preferences = _toStringList(profile['preferences']).isNotEmpty
        ? _toStringList(profile['preferences'])
        : <String>['Non-smoker', 'Active', 'Pet lover'];

    final List<String> hobbies = _toStringList(profile['hobbies']).isNotEmpty
        ? _toStringList(profile['hobbies'])
        : <String>['traveling', 'reading', 'music'];

    final List<String> interests = _toStringList(profile['interests']).isNotEmpty
        ? _toStringList(profile['interests'])
        : <String>['sky diving', 'safari', 'surfing'];

    final List<String> galleryRaw = _toStringList(profile['gallery']);
    final List<String> gallery = galleryRaw.isNotEmpty
        ? galleryRaw
        : (img.isNotEmpty ? [img, img, img, img] : <String>[]);

    final double screenWidth = MediaQuery.of(context).size.width;
    final double imageHeight = MediaQuery.of(context).size.height * 0.48;

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: ProfileDrawer(
        user: profile,
        themeRed: themeRed,
        isarService: isarService,
        onLogout: () {},
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile image top
                  SizedBox(
                    width: screenWidth,
                    height: imageHeight,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(28),
                          bottomRight: Radius.circular(28)),
                      child: Image.network(
                        gallery.isNotEmpty ? gallery[0] : img,
                        width: screenWidth,
                        height: imageHeight,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(
                          color: Colors.grey[200],
                          child: Icon(Icons.person, color: themeRed, size: 80),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Name, Age & Gender
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name, age, gender
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 23,
                                    color: themeRed,
                                    letterSpacing: 0.1,
                                  ),
                                ),
                                if (age.isNotEmpty) ...[
                                  const SizedBox(width: 9),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: themeRed.withOpacity(0.06),
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.cake_outlined, size: 15, color: themeRed.withOpacity(0.7)),
                                        const SizedBox(width: 3),
                                        Text(
                                          age,
                                          style: TextStyle(
                                            color: themeRed.withOpacity(0.85),
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                if (gender.isNotEmpty) ...[
                                  const SizedBox(width: 7),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: themeRed.withOpacity(0.06),
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          gender.toLowerCase() == "male"
                                              ? Icons.male
                                              : gender.toLowerCase() == "female"
                                                  ? Icons.female
                                                  : Icons.transgender,
                                          size: 15,
                                          color: themeRed.withOpacity(0.7),
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          gender,
                                          style: TextStyle(
                                            color: themeRed.withOpacity(0.85),
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 5),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.location_pin, color: themeRed, size: 18),
                                const SizedBox(width: 5),
                                Text(
                                  location,
                                  style: TextStyle(
                                    color: Colors.black87,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        // Edge to the right
                        Container(
                          height: 44,
                          width: 2,
                          margin: const EdgeInsets.only(left: 8, right: 0, top: 2),
                          decoration: BoxDecoration(
                            color: themeRed.withOpacity(0.13),
                            borderRadius: BorderRadius.circular(1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Extra dating info
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 7, 22, 0),
                    child: Wrap(
                      runSpacing: 7,
                      spacing: 18,
                      children: [
                        if (orientation.isNotEmpty) _InfoTile(label: "Orientation", value: orientation),
                        if (lookingFor.isNotEmpty) _InfoTile(label: "Looking for", value: lookingFor),
                        if (status.isNotEmpty) _InfoTile(label: "Status", value: status),
                        if (height.isNotEmpty) _InfoTile(label: "Height", value: height),
                        if (religion.isNotEmpty) _InfoTile(label: "Religion", value: religion),
                        if (education.isNotEmpty) _InfoTile(label: "Education", value: education),
                        if (occupation.isNotEmpty) _InfoTile(label: "Occupation", value: occupation),
                      ],
                    ),
                  ),
                  if (about.trim().isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
                      child: Text(
                        "About Me",
                        style: TextStyle(
                          color: themeRed,
                          fontWeight: FontWeight.bold,
                          fontSize: 17.5,
                        ),
                        textAlign: TextAlign.start,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 7, 22, 0),
                      child: Text(
                        about,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ],
                  // Hobbies
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
                    child: Text(
                      "Hobbies",
                      style: TextStyle(
                        color: themeRed,
                        fontWeight: FontWeight.bold,
                        fontSize: 17.5,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 22, top: 4, right: 22),
                    child: Text(
                      "What I like to do",
                      style: TextStyle(
                        color: Colors.black.withOpacity(0.7),
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 22, right: 22, top: 6),
                    child: Wrap(
                      spacing: 7,
                      runSpacing: 6,
                      children: hobbies.map((hobby) => _TagCard(text: hobby, color: themeRed)).toList(),
                    ),
                  ),
                  // Interests
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                    child: Text(
                      "Interests",
                      style: TextStyle(
                        color: themeRed,
                        fontWeight: FontWeight.bold,
                        fontSize: 17.5,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 22, top: 3, right: 22),
                    child: Text(
                      "What I would like to do",
                      style: TextStyle(
                        color: Colors.black.withOpacity(0.7),
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 22, right: 22, top: 6),
                    child: Wrap(
                      spacing: 7,
                      runSpacing: 6,
                      children: interests
                          .map((interest) => _TagCard(text: interest, color: themeRed.withOpacity(0.7)))
                          .toList(),
                    ),
                  ),
                  // Preference Section
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                    child: Text(
                      "Preference",
                      style: TextStyle(
                        color: themeRed,
                        fontWeight: FontWeight.bold,
                        fontSize: 17.5,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 22, top: 3, right: 22),
                    child: Text(
                      "My ideal match would be...",
                      style: TextStyle(
                        color: Colors.black.withOpacity(0.7),
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 22, top: 6, right: 22),
                    child: Text(
                      preferenceDesc,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 15.2,
                        fontWeight: FontWeight.w400,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 22, right: 22, top: 6),
                    child: Wrap(
                      spacing: 7,
                      runSpacing: 6,
                      children: preferences.map((p) => _TagCard(text: p, color: themeRed.withOpacity(0.7))).toList(),
                    ),
                  ),
                  // Gallery - edge to edge grid
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 18, 0, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                          child: Text(
                            "Gallery",
                            style: TextStyle(
                              color: themeRed,
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                            textAlign: TextAlign.start,
                          ),
                        ),
                        const SizedBox(height: 10),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final double gridWidth = constraints.maxWidth > 0 ? constraints.maxWidth : screenWidth;
                            return SizedBox(
                              width: gridWidth,
                              child: GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 0,
                                  crossAxisSpacing: 0,
                                  childAspectRatio: 1,
                                ),
                                itemCount: gallery.length > 4 ? 4 : gallery.length,
                                itemBuilder: (context, index) {
                                  final url = gallery[index];
                                  return SizedBox(
                                    width: gridWidth / 2,
                                    height: gridWidth / 2,
                                    child: Image.network(
                                      url,
                                      fit: BoxFit.cover,
                                      width: gridWidth / 2,
                                      height: gridWidth / 2,
                                      errorBuilder: (c, e, s) => Container(
                                        color: Colors.grey[200],
                                        child: Icon(Icons.photo, color: themeRed, size: 40),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),
          // Floating back button (top left, unchanged)
          Positioned(
            top: 8,
            left: 6,
            child: SafeArea(
              child: Material(
                color: Colors.white.withOpacity(0.92),
                shape: const CircleBorder(),
                elevation: 2,
                child: IconButton(
                  icon: Icon(Icons.arrow_back, color: themeRed, size: 28),
                  onPressed: () => Navigator.pop(context),
                  splashRadius: 24,
                  padding: const EdgeInsets.all(3),
                  constraints: const BoxConstraints(),
                ),
              ),
            ),
          ),
          // Fixed like and message buttons at bottom right
          Positioned(
            right: 24,
            bottom: 34,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _CircleActionButton(
                  icon: Icons.favorite,
                  color: themeRed,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text("Liked!"),
                        duration: const Duration(milliseconds: 700),
                        backgroundColor: themeRed,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
                const SizedBox(width: 18),
                _CircleActionButton(
                  icon: Icons.message,
                  color: themeRed,
                  onTap: () {
                    if (!isSubscribed) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text("Subscribe to message!"),
                          duration: const Duration(milliseconds: 900),
                          backgroundColor: themeRed,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatPage(
                            thread: {
                              'id': "hk",
                              'name': "hkk",
                              'img': 'img',
                              'messages': [],
                            },
                            themeRed: blendedRed,
                          ),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  const _InfoTile({required this.label, required this.value, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return value.trim().isEmpty
        ? const SizedBox()
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "$label: ",
                style: TextStyle(
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w600,
                  fontSize: 14.2,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                  fontSize: 14.2,
                ),
              ),
            ],
          );
  }
}

class _CircleActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _CircleActionButton({
    required this.icon,
    required this.color,
    required this.onTap,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: color.withOpacity(0.90),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 21,
        ),
      ),
    );
  }
}

class _TagCard extends StatelessWidget {
  final String text;
  final Color color;
  const _TagCard({required this.text, required this.color, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 0),
      decoration: BoxDecoration(
        color: color.withOpacity(0.055),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.28), width: 1.0),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          text.isNotEmpty ? (text[0].toUpperCase() + text.substring(1)) : text,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
            fontSize: 14.5,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}
