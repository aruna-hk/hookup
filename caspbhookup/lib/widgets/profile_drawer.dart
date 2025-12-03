import 'package:flutter/material.dart';
import '../pages/start_page.dart';
import '../services/isar_service.dart';

class ProfileDrawer extends StatelessWidget {
  final Map<String, dynamic> user;
  final Color themeRed;
  final VoidCallback? onLogout;
  final IsarService isarService;

  const ProfileDrawer({
    Key? key,
    required this.user,
    required this.themeRed,
    required this.isarService,
    this.onLogout,
  }) : super(key: key);

  String getFlagEmoji(String? country) {
    // Use emoji as a fallback for country flags
    Map<String, String> flags = {
      "Kenya": "🇰🇪",
      "United States": "🇺🇸",
      "United Kingdom": "🇬🇧",
      "India": "🇮🇳",
      "Nigeria": "🇳🇬",
      "Tanzania": "🇹🇿",
      "Uganda": "🇺🇬",
      "South Africa": "🇿🇦",
      "Rwanda": "🇷🇼",
      "Ghana": "🇬🇭",
      "Canada": "🇨🇦",
      "Germany": "🇩🇪",
      "France": "🇫🇷",
      "Spain": "🇪🇸",
      "Italy": "🇮🇹",
      "Japan": "🇯🇵",
      "China": "🇨🇳",
      "Brazil": "🇧🇷",
    };
    if (country == null) return "🏳️";
    return flags[country] ?? "🏳️";
  }

  @override
  Widget build(BuildContext context) {
    final String name = user['name'] ?? '';
    final String email = user['email'] ?? '';
    final String phone = user['phone'] ?? '';
    final String nationality = user['nationality'] ?? '';
    final String location = user['location'] ?? '';
    final String gender = user['gender'] ?? '';
    final String dob = user['dob'] != null
        ? user['dob'].toString().split('T')[0]
        : '';
    final String about = user['about'] ?? '';
    final String zone = user['zone'] ?? '';
    final String hobbiesDesc = user['hobbiesDesc'] ?? '';
    final String interestsDesc = user['interestsDesc'] ?? '';
    final List lookingFor = user['lookingFor'] ?? [];
    final Map? agePreference =
        (user['agePreference'] is Map) ? user['agePreference'] : null;
    final List selectedHobbies = user['selectedHobbies'] ?? [];
    final List selectedInterests = user['selectedInterests'] ?? [];
    final List gallery = user['gallery'] ?? [];
    final String createdAt = user['createdAt'] != null
        ? user['createdAt'].toString().split('T')[0]
        : '';

    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: themeRed.withOpacity(0.15),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundImage: (gallery.isNotEmpty &&
                          gallery[0] != null &&
                          gallery[0].toString().isNotEmpty)
                      ? NetworkImage(gallery[0])
                      : null,
                  child: (gallery.isEmpty ||
                          gallery[0] == null ||
                          gallery[0].toString().isEmpty)
                      ? Icon(Icons.person, color: themeRed, size: 40)
                      : null,
                  backgroundColor: Colors.white,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 19,
                                color: themeRed,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (nationality.isNotEmpty)
                            Text(
                              getFlagEmoji(nationality),
                              style: const TextStyle(fontSize: 20),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        nationality,
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w500,
                          fontSize: 13.5,
                        ),
                      ),
                      if (location.isNotEmpty)
                        Text(
                          location,
                          style: TextStyle(
                            color: Colors.grey[800],
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                _DrawerInfo(
                    label: "Email",
                    value: email,
                    icon: Icons.email,
                    themeRed: themeRed),
                _DrawerInfo(
                    label: "Phone",
                    value: phone,
                    icon: Icons.phone,
                    themeRed: themeRed),
                _DrawerInfo(
                    label: "Gender",
                    value: gender,
                    icon: Icons.person,
                    themeRed: themeRed),
                if (dob.isNotEmpty)
                  _DrawerInfo(
                      label: "DOB",
                      value: dob,
                      icon: Icons.cake,
                      themeRed: themeRed),
                if (zone.isNotEmpty)
                  _DrawerInfo(
                      label: "Zone",
                      value: zone,
                      icon: Icons.public,
                      themeRed: themeRed),
                if (lookingFor.isNotEmpty)
                  _DrawerInfo(
                    label: "Looking For",
                    value: lookingFor.join(', '),
                    icon: Icons.favorite,
                    themeRed: themeRed,
                  ),
                if (agePreference != null)
                  _DrawerInfo(
                    label: "Age Preference",
                    value:
                        "${agePreference['min'] ?? ''} - ${agePreference['max'] ?? ''}",
                    icon: Icons.cake_outlined,
                    themeRed: themeRed,
                  ),
                if (createdAt.isNotEmpty)
                  _DrawerInfo(
                    label: "Member Since",
                    value: createdAt,
                    icon: Icons.calendar_today,
                    themeRed: themeRed,
                  ),
                if (about.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0, left: 5, right: 5),
                    child: Text(
                      "About: $about",
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                if (hobbiesDesc.isNotEmpty)
                  _DrawerInfo(
                    label: "Hobbies",
                    value: hobbiesDesc,
                    icon: Icons.surfing,
                    themeRed: themeRed,
                  ),
                if (selectedHobbies.isNotEmpty)
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 3, horizontal: 6),
                    child: Wrap(
                      runSpacing: 2,
                      spacing: 4,
                      children: selectedHobbies
                          .map<Widget>((h) => Chip(
                                label: Text(h.toString()),
                                backgroundColor: themeRed.withOpacity(0.09),
                                labelStyle: TextStyle(
                                    color: themeRed,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13),
                              ))
                          .toList(),
                    ),
                  ),
                if (interestsDesc.isNotEmpty)
                  _DrawerInfo(
                    label: "Interests",
                    value: interestsDesc,
                    icon: Icons.interests,
                    themeRed: themeRed,
                  ),
                if (selectedInterests.isNotEmpty)
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 3, horizontal: 6),
                    child: Wrap(
                      runSpacing: 2,
                      spacing: 4,
                      children: selectedInterests
                          .map<Widget>((i) => Chip(
                                label: Text(i.toString()),
                                backgroundColor: themeRed.withOpacity(0.09),
                                labelStyle: TextStyle(
                                    color: themeRed,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13),
                              ))
                          .toList(),
                    ),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: themeRed,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 45),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.logout),
              label: const Text("Logout"),
              onPressed: () async {
                Navigator.pop(context); // Close drawer
                await isarService.removeCurrentUser();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          StartPage(isarService: isarService)),
                  (Route<dynamic> route) => false,
                );
                if (onLogout != null) onLogout!();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text("Logged out!"),
                    backgroundColor: themeRed,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerInfo extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color themeRed;
  const _DrawerInfo({
    required this.label,
    required this.value,
    required this.icon,
    required this.themeRed,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (value.trim().isEmpty) return const SizedBox();
    return ListTile(
      dense: true,
      leading: Icon(icon, color: themeRed, size: 21),
      title: Text(
        label,
        style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14.7,
            color: themeRed.withOpacity(0.97)),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(color: Colors.black87, fontSize: 14),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
    );
  }
}
