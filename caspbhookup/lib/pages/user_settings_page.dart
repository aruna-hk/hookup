import 'package:flutter/material.dart';

class UserSettingsPage extends StatefulWidget {
  const UserSettingsPage({Key? key}) : super(key: key);

  @override
  State<UserSettingsPage> createState() => _UserSettingsPageState();
}

class _UserSettingsPageState extends State<UserSettingsPage> {
  bool _isEditing = false;
  bool _isLoggingOut = false;
  
  // Theme color
  late Color themeRed;
  
  // Predefined options
  final List<String> _availableHobbies = [
    'Traveling', 'Reading', 'Music', 'Dancing', 'Cooking', 'Hiking',
    'Sports', 'Photography', 'Painting', 'Gardening', 'Writing', 'Fishing',
    'Cycling', 'Yoga', 'Knitting', 'Drawing', 'Chess'
  ];
  
  final List<String> _availableInterests = [
    'Sky diving', 'Safari', 'Surfing', 'Yoga', 'Gaming', 'Movies',
    'Art', 'Technology', 'Volunteering', 'Meditation', 'Programming',
    'Fashion', 'Blogging', 'Cooking Classes', 'Board Games', 'Concerts', 'Investing'
  ];
  
  // Controllers
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _locationController;
  late TextEditingController _aboutController;
  late TextEditingController _hobbiesDescController;
  late TextEditingController _interestsDescController;
  late TextEditingController _searchHobbiesController;
  late TextEditingController _searchInterestsController;
  
  // Non-editable fields (visible only)
  String? _dob;
  String? _gender;
  String? _nationality;
  
  // Dropdown/Selection fields
  String? _lookingFor;
  int? _minAge;
  int? _maxAge;
  String? _locationPreference;
  
  // List fields
  List<String> _hobbiesList = [];
  List<String> _interestsList = [];
  List<String> _photos = [];

  @override
  void initState() {
    super.initState();
    themeRed = Color.lerp(Colors.redAccent, Colors.pinkAccent, 0.65)!;
    _initializeControllers();
    _loadMockData();
  }

  void _initializeControllers() {
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _locationController = TextEditingController();
    _aboutController = TextEditingController();
    _hobbiesDescController = TextEditingController();
    _interestsDescController = TextEditingController();
    _searchHobbiesController = TextEditingController();
    _searchInterestsController = TextEditingController();
  }

  void _loadMockData() {
    // Mock data for testing
    _nameController.text = 'John Doe';
    _phoneController.text = '+254712345678';
    _emailController.text = 'john.doe@example.com';
    _locationController.text = 'Nairobi, Kenya';
    _aboutController.text = 'Adventure seeker and tech enthusiast. Love exploring new places and meeting new people!';
    _dob = '1995-05-15';
    _gender = 'Male';
    _nationality = 'Kenyan';
    
    _hobbiesDescController.text = 'I love outdoor activities and creative pursuits that keep me active and inspired.';
    _hobbiesList = ['Traveling', 'Photography', 'Hiking', 'Music'];
    
    _interestsDescController.text = 'Always looking for new experiences and learning opportunities that broaden my horizons.';
    _interestsList = ['Technology', 'Safari', 'Movies', 'Gaming'];
    
    _lookingFor = 'Female';
    _minAge = 18;
    _maxAge = 35;
    _locationPreference = 'Anywhere';
    
    _photos = [
      'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
      'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400',
      'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=400',
      'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=400',
    ];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _locationController.dispose();
    _aboutController.dispose();
    _hobbiesDescController.dispose();
    _interestsDescController.dispose();
    _searchHobbiesController.dispose();
    _searchInterestsController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    // Validate photos (minimum 4)
    if (_photos.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload at least 4 photos'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Simulate saving
    await Future.delayed(const Duration(milliseconds: 500));

    setState(() {
      _isEditing = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Profile updated successfully!'),
          backgroundColor: themeRed,
        ),
      );
    }
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);

              if (_isLoggingOut) return;

              setState(() => _isLoggingOut = true);

              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (progressContext) => WillPopScope(
                  onWillPop: () async => false,
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              );

              // Simulate logout delay
              await Future.delayed(const Duration(seconds: 1));

              if (mounted) {
                Navigator.pop(context); // Close progress dialog
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Logged out successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
                
                setState(() => _isLoggingOut = false);
              }
            },
            child: Text('Logout', style: TextStyle(color: themeRed)),
          ),
        ],
      ),
    );
  }

  void _toggleHobby(String hobby) {
    setState(() {
      if (_hobbiesList.contains(hobby)) {
        _hobbiesList.remove(hobby);
      } else {
        _hobbiesList.add(hobby);
      }
    });
  }

  void _toggleInterest(String interest) {
    setState(() {
      if (_interestsList.contains(interest)) {
        _interestsList.remove(interest);
      } else {
        _interestsList.add(interest);
      }
    });
  }

  void _addPhoto() {
    // Simulate adding a photo
    setState(() {
      _photos.add('https://images.unsplash.com/photo-${DateTime.now().millisecondsSinceEpoch}?w=400');
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Photo added (mock)')),
    );
  }

  void _removePhoto(int index) {
    setState(() {
      _photos.removeAt(index);
    });
  }

  List<String> _getFilteredHobbies() {
    if (_searchHobbiesController.text.isEmpty) {
      return _availableHobbies;
    }
    return _availableHobbies
        .where((hobby) => hobby.toLowerCase().contains(_searchHobbiesController.text.toLowerCase()))
        .toList();
  }

  List<String> _getFilteredInterests() {
    if (_searchInterestsController.text.isEmpty) {
      return _availableInterests;
    }
    return _availableInterests
        .where((interest) => interest.toLowerCase().contains(_searchInterestsController.text.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: themeRed.withOpacity(0.94),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My Profile',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.white),
              onPressed: () => setState(() => _isEditing = true),
            ),
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.check, color: Colors.white),
              onPressed: _saveProfile,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header
            _buildProfileHeader(),

            // Profile Details
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Basic Information
                  _buildSectionCard(
                    title: 'Basic Information',
                    children: [
                      _buildInfoField(
                        label: 'Name',
                        controller: _nameController,
                        icon: Icons.person,
                        enabled: _isEditing,
                      ),
                      const SizedBox(height: 16),
                      _buildInfoField(
                        label: 'Phone',
                        controller: _phoneController,
                        icon: Icons.phone,
                        enabled: _isEditing,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 16),
                      _buildInfoField(
                        label: 'Email',
                        controller: _emailController,
                        icon: Icons.email,
                        enabled: _isEditing,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      _buildReadOnlyField(
                        label: 'Date of Birth',
                        value: _dob ?? 'Not set',
                        icon: Icons.cake,
                      ),
                      const SizedBox(height: 16),
                      _buildReadOnlyField(
                        label: 'Gender',
                        value: _gender ?? 'Not set',
                        icon: Icons.wc,
                      ),
                      const SizedBox(height: 16),
                      _buildReadOnlyField(
                        label: 'Nationality',
                        value: _nationality ?? 'Not set',
                        icon: Icons.flag,
                      ),
                      const SizedBox(height: 16),
                      _buildInfoField(
                        label: 'Current Location',
                        controller: _locationController,
                        icon: Icons.location_on,
                        enabled: _isEditing,
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // About Me
                  _buildSectionCard(
                    title: 'About Me',
                    children: [
                      _buildInfoField(
                        label: 'Bio',
                        controller: _aboutController,
                        icon: Icons.info,
                        enabled: _isEditing,
                        maxLines: 4,
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Preferences
                  _buildSectionCard(
                    title: 'Preferences',
                    children: [
                      _buildDropdownField(
                        label: 'Looking For',
                        value: _lookingFor,
                        items: ['Male', 'Female', 'Other'],
                        icon: Icons.favorite,
                        onChanged: _isEditing
                            ? (value) => setState(() => _lookingFor = value)
                            : null,
                      ),
                      const SizedBox(height: 16),
                      _buildAgeRangeField(),
                      const SizedBox(height: 16),
                      _buildDropdownField(
                        label: 'Location Preference',
                        value: _locationPreference,
                        items: ['Anywhere', 'My Country', 'Within My Location'],
                        icon: Icons.public,
                        onChanged: _isEditing
                            ? (value) => setState(() => _locationPreference = value)
                            : null,
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Hobbies
                  _buildSectionCard(
                    title: 'Hobbies',
                    children: [
                      Text(
                        'What I like to do',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _hobbiesDescController,
                        enabled: _isEditing,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'e.g., I love outdoor activities and creative pursuits that keep me active and inspired.',
                          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                          filled: true,
                          fillColor: _isEditing ? Colors.grey[100] : Colors.grey[50],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: themeRed, width: 2),
                          ),
                          contentPadding: const EdgeInsets.all(16),
                        ),
                      ),
                      if (_isEditing) ...[
                        const SizedBox(height: 16),
                        Text(
                          'Select your hobbies',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _searchHobbiesController,
                          onChanged: (value) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Search hobbies...',
                            prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _getFilteredHobbies().map((hobby) {
                            final isSelected = _hobbiesList.contains(hobby);
                            return GestureDetector(
                              onTap: () => _toggleHobby(hobby),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected 
                                      ? themeRed.withOpacity(0.2) 
                                      : Colors.pink[50],
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected 
                                        ? themeRed 
                                        : Colors.transparent,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  hobby,
                                  style: TextStyle(
                                    color: isSelected 
                                        ? themeRed 
                                        : Colors.grey[800],
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ] else ...[
                        const SizedBox(height: 12),
                        if (_hobbiesList.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey[300]!),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline, color: Colors.grey[500], size: 20),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'No hobbies selected yet. Tap edit to add some!',
                                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _hobbiesList.map((hobby) {
                              return Chip(
                                label: Text(hobby),
                                backgroundColor: themeRed.withOpacity(0.1),
                                labelStyle: TextStyle(color: themeRed),
                              );
                            }).toList(),
                          ),
                      ],
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Interests
                  _buildSectionCard(
                    title: 'Interests',
                    children: [
                      Text(
                        'What I would like to do',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _interestsDescController,
                        enabled: _isEditing,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'e.g., Always looking for new experiences and learning opportunities that broaden my horizons.',
                          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                          filled: true,
                          fillColor: _isEditing ? Colors.grey[100] : Colors.grey[50],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: themeRed, width: 2),
                          ),
                          contentPadding: const EdgeInsets.all(16),
                        ),
                      ),
                      if (_isEditing) ...[
                        const SizedBox(height: 16),
                        Text(
                          'Select your interests',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _searchInterestsController,
                          onChanged: (value) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Search interests...',
                            prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _getFilteredInterests().map((interest) {
                            final isSelected = _interestsList.contains(interest);
                            return GestureDetector(
                              onTap: () => _toggleInterest(interest),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected 
                                      ? themeRed.withOpacity(0.2) 
                                      : Colors.pink[50],
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected 
                                        ? themeRed 
                                        : Colors.transparent,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  interest,
                                  style: TextStyle(
                                    color: isSelected 
                                        ? themeRed 
                                        : Colors.grey[800],
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ] else ...[
                        const SizedBox(height: 12),
                        if (_interestsList.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey[300]!),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline, color: Colors.grey[500], size: 20),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'No interests selected yet. Tap edit to add some!',
                                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _interestsList.map((interest) {
                              return Chip(
                                label: Text(interest),
                                backgroundColor: themeRed.withOpacity(0.1),
                                labelStyle: TextStyle(color: themeRed),
                              );
                            }).toList(),
                          ),
                      ],
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Photos
                  _buildSectionCard(
                    title: 'Photos (Minimum 4)',
                    children: [
                      _buildPhotosGrid(),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Logout Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isLoggingOut ? null : _handleLogout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: themeRed,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: themeRed, width: 2),
                        ),
                        elevation: 0,
                      ),
                      icon: _isLoggingOut
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: themeRed),
                            )
                          : const Icon(Icons.logout),
                      label: Text(
                        _isLoggingOut ? 'Logging out...' : 'Logout',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            themeRed.withOpacity(0.94),
            themeRed.withOpacity(0.7),
          ],
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Stack(
            children: [
              CircleAvatar(
                radius: 60,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: 57,
                  backgroundImage: _photos.isNotEmpty 
                      ? NetworkImage(_photos[0]) 
                      : const NetworkImage('https://via.placeholder.com/150'),
                ),
              ),
              if (_isEditing)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: Icon(Icons.camera_alt, color: themeRed, size: 20),
                      onPressed: _addPhoto,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _nameController.text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _locationController.text,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionCard({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: themeRed,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required bool enabled,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: enabled,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: themeRed.withOpacity(0.7)),
            filled: true,
            fillColor: enabled ? Colors.grey[100] : Colors.grey[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: themeRed, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.grey[600]),
              const SizedBox(width: 12),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required IconData icon,
    required void Function(String?)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: _isEditing ? Colors.grey[100] : Colors.grey[50],
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Row(
            children: [
              Icon(icon, color: themeRed.withOpacity(0.7)),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: value,
                    isExpanded: true,
                    items: items.map((String item) {
                      return DropdownMenuItem<String>(
                        value: item,
                        child: Text(item),
                      );
                    }).toList(),
                    onChanged: onChanged,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAgeRangeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Age Preference',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _isEditing ? Colors.grey[100] : Colors.grey[50],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _minAge,
                    isExpanded: true,
                    items: List.generate(63, (index) => index + 18)
                        .map((age) => DropdownMenuItem(
                              value: age,
                              child: Text('$age'),
                            ))
                        .toList(),
                    onChanged: _isEditing
                        ? (value) => setState(() => _minAge = value)
                        : null,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'to',
                style: TextStyle(color: Colors.grey[700]),
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _isEditing ? Colors.grey[100] : Colors.grey[50],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _maxAge,
                    isExpanded: true,
                    items: List.generate(63, (index) => index + 18)
                        .map((age) => DropdownMenuItem(
                              value: age,
                              child: Text('$age'),
                            ))
                        .toList(),
                    onChanged: _isEditing
                        ? (value) => setState(() => _maxAge = value)
                        : null,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPhotosGrid() {
    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1,
          ),
          itemCount: _isEditing ? _photos.length + 1 : _photos.length,
          itemBuilder: (context, index) {
            if (_isEditing && index == _photos.length) {
              return GestureDetector(
                onTap: _addPhoto,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: themeRed, width: 2, style: BorderStyle.solid),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo, color: themeRed, size: 32),
                      const SizedBox(height: 4),
                      Text(
                        'Add Photo',
                        style: TextStyle(
                          color: themeRed,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            return Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(
                      image: NetworkImage(_photos[index]),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                if (_isEditing)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => _removePhoto(index),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: Colors.white, size: 16),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        if (_photos.length < 4)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.red[700], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'You need ${4 - _photos.length} more photo(s) to complete your profile',
                      style: TextStyle(
                        color: Colors.red[700],
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green[700], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Great! You have ${_photos.length} photos',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
