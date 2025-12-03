import 'package:flutter/material.dart';
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import '../widgets/love_button.dart';
import '../widgets/love_text_field.dart';
import '../services/isar_service.dart';

enum Gender { male, female, nonBinary, other }

class SignupPage extends StatefulWidget {
  final BuildContext parentContext;
  final IsarService isarService;
  SignupPage({Key? key, required this.parentContext, required this.isarService}) : super(key: key);

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  int currentStep = 0;

  // Step 0: Verification API Data
  List<Map<String, String>> countries = [];
  bool countriesLoading = true;
  String? countriesLoadError;

  // Step 4: Hobbies
  List<String> hobbyOptions = [];
  bool hobbiesLoading = false;
  String? hobbiesLoadError;

  // Step 5: Interests
  List<String> interestOptions = [];
  bool interestsLoading = false;
  String? interestsLoadError;

  // Step 0: Verification
  String selectedFlag = '';
  String selectedCode = '';
  String selectedCountryName = '';
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController codeController = TextEditingController();
  final TextEditingController emailCodeController = TextEditingController();
  bool codeSent = false;
  bool isVerifying = false;
  bool isRegistering = false;
  bool emailVerified = false;

  // Step 1: Who are you?
  final TextEditingController nameController = TextEditingController();
  DateTime? dob;
  Gender? selectedGender;
  String? selectedCountry;
  String? selectedCity;
  String? selectedEducation;
  String? selectedStatus;
  String? selectedOccupation;
  String? selectedZone;
  final TextEditingController cityController = TextEditingController();
  String hobbiesSearchQuery = '';
  bool showMoreHobbies = false;
  String interestsSearchQuery = '';
  bool showMoreInterests = false;

  // Step 2: Who are you really?
  final TextEditingController aboutController = TextEditingController();

  // Step 3: Who do you prefer?
  List<Gender> lookingFor = [];
  RangeValues agePreference = const RangeValues(18, 35);

  // Step 4: Hobbies
  final TextEditingController hobbiesDescController = TextEditingController();
  List<String> selectedHobbies = [];

  // Step 5: Interests
  final TextEditingController interestsDescController = TextEditingController();
  List<String> selectedInterests = [];

  // Step 6: Photos
  List<File?> photos = List<File?>.filled(4, null);

  // Step 7: Password
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  // Background images and hints for each section
  final List<String> bgImages = [
    'assets/tile_profile.png',
    'assets/tile_profile.png',
    'assets/tile_about.png',
    'assets/tile_prefer.png',
    'assets/tile_profile.png',
    'assets/tile_about.png',
    'assets/tile_photos.png',
    'assets/tile_profile.png',
  ];
  final List<String> bgHints = [
    "Enter your phone number and email to begin registration. We'll send you codes to verify.",
    "Let us know who you are! Name, date of birth, gender, nationality, and current location to help us connect you better.",
    "Describe yourself in a few words so others can know you! (max 30 words)",
    "Who are you looking for? Set your preferences to find your match.",
    "What I like to do. Describe your hobbies, then select a few!",
    "What I would like to do. Describe your interests, then select a few!",
    "Upload 4 photos to make your profile stand out. Tap to capture or pick a photo for each spot.",
    "Almost done! Set your password.",
  ];

  @override
  void initState() {
    super.initState();
    _fetchCountries();
  }

  Future<void> _fetchCountries() async {
    setState(() {
      countriesLoading = true;
      countriesLoadError = null;
    });
    try {
      final response = await http.get(
        Uri.parse('http://localhost:8000/api/countries'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        countries = data.map((country) => {
          'code': country['code']?.toString() ?? '',
          'flag': country['flag']?.toString() ?? '',
          'name': country['name']?.toString() ?? '',
        }).toList();
        if (countries.isNotEmpty) {
          selectedFlag = countries[0]['flag']!;
          selectedCode = countries[0]['code']!;
          selectedCountryName = countries[0]['name']!;
        }
        countriesLoading = false;
      } else {
        throw Exception('Failed to load countries: ${response.statusCode}');
      }
    } catch (e) {
      countriesLoadError = "Failed to load countries: ${e.toString()}";
      countries = [];
    }
    setState(() {
      countriesLoading = false;
    });
  }

  Future<void> _fetchHobbies() async {
    setState(() {
      hobbiesLoading = true;
      hobbiesLoadError = null;
    });
    try {
      final response = await http.get(
        Uri.parse('http://localhost:8000/api/hobbies'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        hobbyOptions = data.map((hobby) => hobby.toString()).toList();
        hobbiesLoading = false;
      } else {
        throw Exception('Failed to load hobbies: ${response.statusCode}');
      }
    } catch (e) {
      hobbiesLoadError = "Failed to load hobbies: $e";
      hobbyOptions = [];
    }
    setState(() {
      hobbiesLoading = false;
    });
  }

  Future<void> _fetchInterests() async {
    setState(() {
      interestsLoading = true;
      interestsLoadError = null;
    });
    try {
      final response = await http.get(
        Uri.parse('http://localhost:8000/api/interests'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        interestOptions = data.map((interest) => interest.toString()).toList();
        interestsLoading = false;
      } else {
        throw Exception('Failed to load interests: ${response.statusCode}');
      }
    } catch (e) {
      interestsLoadError = "Failed to load interests: $e";
      interestOptions = [];
    }
    setState(() {
      interestsLoading = false;
    });
  }

  Future<void> requestSmsCode() async {
    setState(() => isVerifying = true);
    try {
      final response = await http.post(
        Uri.parse('http://localhost:8000/api/auth/send-verification'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone': '$selectedCode${phoneController.text.trim()}',
          'email': emailController.text.trim(),
        }),
      );
      if (response.statusCode == 200) {
        setState(() {
          codeSent = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Verification codes sent!")),
        );
      } else {
        final body = jsonDecode(response.body);
        throw Exception(body['message'] ?? 'Failed to send codes');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    }
    setState(() => isVerifying = false);
  }

  Future<void> submitRegistration() async {
    setState(() => isRegistering = true);
    try {
      var uri = Uri.parse('http://localhost:8000/api/auth/register');
      var request = http.MultipartRequest('POST', uri);
      request.fields['phone'] = '$selectedCode${phoneController.text.trim()}';
      request.fields['email'] = emailController.text.trim();
      request.fields['code'] = codeController.text.trim();
      request.fields['emailCode'] = emailCodeController.text.trim();
      request.fields['name'] = nameController.text.trim();
      if (dob != null) request.fields['dob'] = dob!.toIso8601String();
      if (selectedGender != null) {
        request.fields['gender'] = selectedGender.toString().split('.').last;
      }
      if (selectedCountry != null) request.fields['nationality'] = selectedCountry!;
      request.fields['location'] = cityController.text.trim();
      request.fields['about'] = aboutController.text.trim();
      request.fields['zone'] = selectedZone ?? '';
      request.fields['hobbiesDesc'] = hobbiesDescController.text.trim();
      request.fields['interestsDesc'] = interestsDescController.text.trim();
      request.fields['password'] = passwordController.text;
      request.fields['lookingFor'] = jsonEncode(lookingFor.map((g) => g.toString().split('.').last).toList());
      request.fields['agePreference'] = jsonEncode({
        'min': agePreference.start.round(),
        'max': agePreference.end.round(),
      });
      request.fields['selectedHobbies'] = jsonEncode(selectedHobbies);
      request.fields['selectedInterests'] = jsonEncode(selectedInterests);
      for (int i = 0; i < photos.length; i++) {
        final photo = photos[i];
        if (photo != null) {
          final fileName = photo.path.split('/').last;
          request.files.add(await http.MultipartFile.fromPath(
            'gallery',
            photo.path,
            filename: fileName,
          ));
        }
      }
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(widget.parentContext).showSnackBar(
          const SnackBar(content: Text("Registration successful! Please login.")),
        );
        await Future.delayed(const Duration(milliseconds: 400));
        if (mounted) {
          Navigator.pop(context);
        }
      } else {
        String message;
        try {
          final body = jsonDecode(response.body);
          message = (body['message'] ?? body['error'] ?? response.body).toString();
        } catch (_) {
          message = response.body;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Registration failed: $message")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Network error. Try again. (${e.toString()})")),
      );
    } finally {
      if (mounted) setState(() => isRegistering = false);
    }
  }

  void nextStep() {
    if (currentStep == 1) {
      if (nameController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please enter your name.")),
        );
        return;
      }
      if (dob == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please select your date of birth.")),
        );
        return;
      }
      if (selectedGender == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please select your gender.")),
        );
        return;
      }
      if (selectedCountry == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please select your nationality.")),
        );
        return;
      }
      if (cityController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please enter your location.")),
        );
        return;
      }
    }

    if (currentStep == 2) {
      if (aboutController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please write a brief description about yourself.")),
        );
        return;
      }
    }

    if (currentStep == 3) {
      if (lookingFor.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please select who you're looking for.")),
        );
        return;
      }
      if (selectedZone == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please select location preference.")),
        );
        return;
      }
    }

    if (currentStep == 4 && hobbyOptions.isEmpty && !hobbiesLoading) {
      _fetchHobbies();
      return;
    }
    if (currentStep == 5 && interestOptions.isEmpty && !interestsLoading) {
      _fetchInterests();
      return;
    }

    if (currentStep == 6) {
      final photoCount = photos.where((p) => p != null).length;
      if (photoCount < 4) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please upload all 4 photos.")),
        );
        return;
      }
    }

    if (currentStep < 7) {
      setState(() => currentStep++);
    } else {
      if (passwordController.text.isEmpty || confirmPasswordController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please enter password and confirm.")),
        );
        return;
      }
      if (passwordController.text != confirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Passwords do not match.")),
        );
        return;
      }
      submitRegistration();
    }
  }

  void previousStepOrBack() {
    if (currentStep > 0) {
      setState(() => currentStep--);
    } else {
      Navigator.pop(widget.parentContext);
    }
  }

  void _pickCountry() async {
    if (countriesLoading || countries.isEmpty) return;
    final selected = await showModalBottomSheet<Map<String, String>>(
      context: context,
      builder: (context) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: countries.map((c) {
            return ListTile(
              leading: Text(c['flag'] ?? '', style: TextStyle(fontSize: 24)),
              title: Text('${c['name']} (${c['code']})'),
              onTap: () => Navigator.pop(context, c),
            );
          }).toList(),
        ),
      ),
    );
    if (selected != null) {
      setState(() {
        selectedFlag = selected['flag']!;
        selectedCode = selected['code']!;
        selectedCountryName = selected['name']!;
      });
    }
  }

  void _pickProfileCountry() async {
    if (countriesLoading || countries.isEmpty) return;
    final selected = await showModalBottomSheet<Map<String, String>>(
      context: context,
      builder: (context) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: countries.map((c) {
            return ListTile(
              leading: Text(c['flag'] ?? '', style: TextStyle(fontSize: 24)),
              title: Text('${c['name']}'),
              onTap: () => Navigator.pop(context, c),
            );
          }).toList(),
        ),
      ),
    );
    if (selected != null) {
      setState(() {
        selectedCountry = selected['name']!;
      });
    }
  }

  Future<void> _pickPhoto(int index) async {
    final ImagePicker picker = ImagePicker();
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt, color: Colors.redAccent),
              title: Text("Take a photo"),
              onTap: () async {
                Navigator.pop(context);
                final XFile? image = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
                if (image != null) {
                  setState(() => photos[index] = File(image.path));
                }
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library, color: Colors.redAccent),
              title: Text("Pick from gallery"),
              onTap: () async {
                Navigator.pop(context);
                final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
                if (image != null) {
                  setState(() => photos[index] = File(image.path));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    return Positioned(
      top: 14,
      left: 10,
      child: SafeArea(
        child: Material(
          color: Colors.white.withOpacity(0.92),
          shape: const CircleBorder(),
          elevation: 2,
          child: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.redAccent, size: 26),
            onPressed: previousStepOrBack,
            splashRadius: 22,
            padding: const EdgeInsets.all(2),
            constraints: const BoxConstraints(),
            tooltip: currentStep == 0 ? "Back" : "Previous",
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content;
    String header;
    int bgIndex = currentStep.clamp(0, 7);

    // STEP 0: Verification - loading states
    if (currentStep == 0) {
      if (countriesLoading) {
        return _buildLoadingScreen("Loading countries for phone selection...");
      }
      if (countriesLoadError != null) {
        return _buildErrorScreen(
          countriesLoadError!,
          retry: _fetchCountries,
        );
      }
    }
    // STEP 4: Hobbies loading states
    if (currentStep == 4) {
      if (hobbiesLoading) {
        return _buildLoadingScreen("Loading hobbies...");
      }
      if (hobbiesLoadError != null) {
        return _buildErrorScreen(
          hobbiesLoadError!,
          retry: _fetchHobbies,
        );
      }
    }
    // STEP 5: Interests loading states
    if (currentStep == 5) {
      if (interestsLoading) {
        return _buildLoadingScreen("Loading interests...");
      }
      if (interestsLoadError != null) {
        return _buildErrorScreen(
          interestsLoadError!,
          retry: _fetchInterests,
        );
      }
    }

    switch (currentStep) {
      case 0:
        header = "Verify your contact";
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Phone Number", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            SizedBox(height: 14),
            Row(
              children: [
                GestureDetector(
                  onTap: _pickCountry,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.09),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.redAccent),
                    ),
                    child: countriesLoading
                        ? Row(children: [CircularProgressIndicator(), SizedBox(width: 8), Text("Loading...")])
                        : Row(
                      children: [
                        Text(selectedFlag, style: TextStyle(fontSize: 22)),
                        SizedBox(width: 7),
                        Text(
                          selectedCode,
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.redAccent,
                              fontSize: 15),
                        ),
                        Icon(Icons.arrow_drop_down, color: Colors.redAccent),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: LoveTextField(
                    label: "Phone",
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    enabled: !codeSent,
                  ),
                ),
              ],
            ),
            SizedBox(height: 18),
            LoveTextField(
              label: "Email",
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              enabled: !codeSent,
            ),
            SizedBox(height: 18),
            if (!codeSent)
              LoveButton(
                text: "Request Codes",
                onPressed: isVerifying ? null : requestSmsCode,
                height: 38,
                fontSize: 15,
                padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
              ),
            if (codeSent) ...[
              Text("Enter Phone Code", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              SizedBox(height: 7),
              LoveTextField(
                label: "Phone Code",
                controller: codeController,
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 10),
              Text("Enter Email Code", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              SizedBox(height: 7),
              LoveTextField(
                label: "Email Code",
                controller: emailCodeController,
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 10),
              LoveButton(
                text: "Verify",
                onPressed: () {
                  if (codeController.text.trim().length >= 4 && emailCodeController.text.trim().length >= 4) {
                    nextStep();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Both codes required.")),
                    );
                  }
                },
                height: 38,
                fontSize: 15,
                padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
              ),
              TextButton(
                onPressed: () => setState(() => codeSent = false),
                child: Text("Change contact", style: TextStyle(color: Colors.redAccent, fontSize: 13.5)),
              ),
            ]
          ],
        );
        break;
      // STEP 1-3 unchanged (you can optimize fetches for dropdowns if needed)
      case 1:
        header = "Who are you?";
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LoveTextField(
              label: "Name",
              controller: nameController,
            ),
            SizedBox(height: 14),
            Text("Date of Birth", style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime(2000, 1, 1),
                  firstDate: DateTime(1900),
                  lastDate: DateTime.now().subtract(Duration(days: 365 * 18)),
                );
                if (date != null) setState(() => dob = date);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.redAccent),
                ),
                child: Text(
                  dob == null ? "Select your birth date" : "${dob!.toLocal()}".split(' ')[0],
                  style: TextStyle(
                    color: dob == null ? Colors.grey : Colors.redAccent,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            SizedBox(height: 14),
            Text("Gender", style: TextStyle(fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 10,
              children: [Gender.male, Gender.female].map((g) {
                final label = g == Gender.male ? "Male" : "Female";
                return ChoiceChip(
                  label: Text(label),
                  selected: selectedGender == g,
                  onSelected: (_) => setState(() => selectedGender = g),
                );
              }).toList(),
            ),
            SizedBox(height: 18),
            Text("Nationality", style: TextStyle(fontWeight: FontWeight.bold)),
            GestureDetector(
              onTap: _pickProfileCountry,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                margin: const EdgeInsets.only(top: 6, bottom: 4),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.redAccent),
                ),
                child: Row(
                  children: [
                    Text(
                      selectedCountry != null ? selectedCountry! : "Select country",
                      style: TextStyle(
                        color: selectedCountry != null ? Colors.redAccent : Colors.grey,
                        fontSize: 16,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.arrow_drop_down, color: Colors.redAccent),
                  ],
                ),
              ),
            ),
            SizedBox(height: 12),
            Text("Location", style: TextStyle(fontWeight: FontWeight.bold)),
            Row(
              children: [
                Expanded(
                  child: Autocomplete<String>(
                    optionsBuilder: (TextEditingValue textEditingValue) async {
                      if (textEditingValue.text.isEmpty) {
                        return const Iterable<String>.empty();
                      }
                      final response = await http.get(Uri.parse(
                        'https://nominatim.openstreetmap.org/search?format=json&q=${Uri.encodeComponent(textEditingValue.text)}&addressdetails=1&limit=5'
                      ));
                      if (response.statusCode == 200) {
                        final List data = jsonDecode(response.body);
                        return data.map<String>((item) {
                          final address = item['display_name'];
                          return address;
                        }).toSet();
                      }
                      return const Iterable<String>.empty();
                    },
                    fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
                      controller.text = cityController.text;
                      return LoveTextField(
                        label: "Search or enter location",
                        controller: controller,
                        focusNode: focusNode,
                        onChanged: (val) {
                          cityController.text = val;
                        },
                      );
                    },
                    onSelected: (String selection) {
                      cityController.text = selection;
                    },
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.my_location, color: Colors.redAccent),
                  tooltip: "Use current location",
                  onPressed: () async {
                    Position? position;
                    try {
                      LocationPermission permission = await Geolocator.requestPermission();
                      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Location permission denied.")));
                        return;
                      }
                      position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Failed to get location: $e")));
                      return;
                    }
                    if (position != null) {
                      final url = 'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${position.latitude}&lon=${position.longitude}';
                      final response = await http.get(Uri.parse(url));
                      if (response.statusCode == 200) {
                        final data = jsonDecode(response.body);
                        final address = data['address'];
                        String loc = '';
                        if (address != null) {
                          loc = [
                            address['town'] ?? address['city'] ?? address['village'],
                            address['road'] ?? address['suburb'],
                          ].where((v) => v != null).join(', ');
                        }
                        if (loc.isNotEmpty) {
                          cityController.text = loc;
                        }
                      }
                    }
                  },
                ),
              ],
            ),
          ],
        );
        break;

      case 2:
        header = "Quick description about you";
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              constraints: BoxConstraints(
                minHeight: 80,
                maxHeight: 140,
              ),
              child: LoveTextField(
                label: "Quick About/Description",
                controller: aboutController,
                maxLines: 5,
              ),
            ),
          ],
        );
        break;

      case 3:
        header = "Who do you prefer?";
        final List<String> locationZones = [
          "Anywhere",
          "My Country",
          "within my location"
        ];
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Looking for (You can choose more than one)", style: TextStyle(fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 10,
              children: [Gender.male, Gender.female].map((g) {
                final label = g == Gender.male ? "Male" : "Female";
                return FilterChip(
                  label: Text(label),
                  selected: lookingFor.contains(g),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        lookingFor.add(g);
                      } else {
                        lookingFor.remove(g);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            SizedBox(height: 24),
            Text("Preferred Age Range", style: TextStyle(fontWeight: FontWeight.bold)),
            RangeSlider(
              min: 18,
              max: 100,
              divisions: 82,
              values: agePreference,
              labels: RangeLabels(
                "${agePreference.start.round()}",
                "${agePreference.end.round()}",
              ),
              onChanged: (val) {
                setState(() => agePreference = val);
              },
            ),
            SizedBox(height: 24),
            Text("Location Preference", style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButtonFormField<String>(
              value: selectedZone,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.redAccent.withOpacity(0.08),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.redAccent),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
              items: locationZones
                  .map((zone) => DropdownMenuItem(
                value: zone,
                child: Text(zone),
              ))
                  .toList(),
              onChanged: (val) => setState(() => selectedZone = val),
              hint: const Text("Select zone"),
            ),
          ],
        );
        break;

      case 4:
        header = "Hobbies";
        final int primaryCount = (hobbyOptions.length * 0.6).round();
        final List<String> primaryHobbies = hobbyOptions.take(primaryCount).toList();
        final List<String> moreHobbies = hobbyOptions.skip(primaryCount).toList();
        List<String> displayedHobbies = List<String>.from(primaryHobbies);
        if (showMoreHobbies) {
          displayedHobbies.addAll(moreHobbies);
        }
        List<String> filteredHobbies = hobbiesSearchQuery.isEmpty
            ? displayedHobbies
            : displayedHobbies
            .where((hobby) =>
            hobby.toLowerCase().contains(hobbiesSearchQuery.toLowerCase()) &&
                !selectedHobbies.contains(hobby))
            .toList();
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("What I like to do", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 7),
            LoveTextField(
              label: "Describe your hobbies",
              controller: hobbiesDescController,
              maxLines: 3,
            ),
            SizedBox(height: 10),
            Text("Select your hobbies", style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            TextField(
              decoration: InputDecoration(
                labelText: "Search hobbies...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onChanged: (val) => setState(() => hobbiesSearchQuery = val),
            ),
            SizedBox(height: 12),
            if (hobbiesSearchQuery.isNotEmpty)
              Wrap(
                spacing: 7,
                children: filteredHobbies.map((hobby) {
                  return ActionChip(
                    label: Text(hobby),
                    onPressed: () {
                      setState(() {
                        selectedHobbies.add(hobby);
                        hobbiesSearchQuery = '';
                      });
                    },
                    backgroundColor: Colors.redAccent.withOpacity(0.10),
                  );
                }).toList(),
              ),
            if (hobbiesSearchQuery.isEmpty)
              Wrap(
                spacing: 7,
                children: displayedHobbies.map((hobby) {
                  final selected = selectedHobbies.contains(hobby);
                  return FilterChip(
                    label: Text(hobby),
                    selected: selected,
                    onSelected: (val) {
                      setState(() {
                        if (val) {
                          selectedHobbies.add(hobby);
                        } else {
                          selectedHobbies.remove(hobby);
                        }
                      });
                    },
                    selectedColor: Colors.pinkAccent.withOpacity(0.23),
                    checkmarkColor: Colors.pink,
                    backgroundColor: Colors.redAccent.withOpacity(0.08),
                  );
                }).toList(),
              ),
            if (!showMoreHobbies && hobbiesSearchQuery.isEmpty && moreHobbies.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: TextButton.icon(
                  onPressed: () => setState(() => showMoreHobbies = true),
                  icon: Icon(Icons.more_horiz, color: Colors.redAccent),
                  label: Text("More hobbies", style: TextStyle(color: Colors.redAccent, fontSize: 13)),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                  ),
                ),
              ),
          ],
        );
        break;

      case 5:
        header = "Interests";
        final int primaryCount = (interestOptions.length * 0.6).round();
        final List<String> primaryInterests = interestOptions.take(primaryCount).toList();
        final List<String> moreInterests = interestOptions.skip(primaryCount).toList();
        List<String> displayedInterests = List<String>.from(primaryInterests);
        if (showMoreInterests) {
          displayedInterests.addAll(moreInterests);
        }
        List<String> filteredInterests = interestsSearchQuery.isEmpty
            ? displayedInterests
            : displayedInterests
            .where((interest) =>
            interest.toLowerCase().contains(interestsSearchQuery.toLowerCase()) &&
                !selectedInterests.contains(interest))
            .toList();
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("What I would like to do", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 7),
            LoveTextField(
              label: "Describe your interests",
              controller: interestsDescController,
              maxLines: 3,
            ),
            SizedBox(height: 10),
            Text("Select your interests", style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            TextField(
              decoration: InputDecoration(
                labelText: "Search interests...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onChanged: (val) => setState(() => interestsSearchQuery = val),
            ),
            SizedBox(height: 12),
            if (interestsSearchQuery.isNotEmpty)
              Wrap(
                spacing: 7,
                children: filteredInterests.map((interest) {
                  return ActionChip(
                    label: Text(interest),
                    onPressed: () {
                      setState(() {
                        selectedInterests.add(interest);
                        interestsSearchQuery = '';
                      });
                    },
                    backgroundColor: Colors.redAccent.withOpacity(0.10),
                  );
                }).toList(),
              ),
            if (interestsSearchQuery.isEmpty)
              Wrap(
                spacing: 7,
                children: displayedInterests.map((interest) {
                  final selected = selectedInterests.contains(interest);
                  return FilterChip(
                    label: Text(interest),
                    selected: selected,
                    onSelected: (val) {
                      setState(() {
                        if (val) {
                          selectedInterests.add(interest);
                        } else {
                          selectedInterests.remove(interest);
                        }
                      });
                    },
                    selectedColor: Colors.pinkAccent.withOpacity(0.23),
                    checkmarkColor: Colors.pink,
                    backgroundColor: Colors.redAccent.withOpacity(0.08),
                  );
                }).toList(),
              ),
            if (!showMoreInterests && interestsSearchQuery.isEmpty && moreInterests.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: TextButton.icon(
                  onPressed: () => setState(() => showMoreInterests = true),
                  icon: Icon(Icons.more_horiz, color: Colors.redAccent),
                  label: Text("More interests", style: TextStyle(color: Colors.redAccent, fontSize: 13)),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                  ),
                ),
              ),
          ],
        );
        break;

      case 6:
        header = "Show yourself!";
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Upload at least 4 photos", style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            GridView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: 4,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemBuilder: (context, i) => GestureDetector(
                onTap: () => _pickPhoto(i),
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.redAccent),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.redAccent.withOpacity(0.08),
                  ),
                  child: photos[i] == null
                      ? Icon(Icons.add_a_photo, color: Colors.redAccent, size: 32)
                      : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(photos[i]!, fit: BoxFit.cover),
                  ),
                ),
              ),
            ),
          ],
        );
        break;

      case 7:
        header = "Set your password";
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LoveTextField(
              label: "Password",
              controller: passwordController,
              obscureText: true,
            ),
            SizedBox(height: 14),
            LoveTextField(
              label: "Confirm Password",
              controller: confirmPasswordController,
              obscureText: true,
            ),
            SizedBox(height: 14),
            if (passwordController.text.isNotEmpty && confirmPasswordController.text.isNotEmpty && passwordController.text != confirmPasswordController.text)
              Text("Passwords do not match", style: TextStyle(color: Colors.redAccent)),
          ],
        );
        break;

      default:
        header = "";
        content = Container();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0.12,
                child: Image.asset(
                  bgImages[bgIndex],
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(color: Colors.white),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.redAccent.withOpacity(0.97), Colors.pinkAccent.withOpacity(0.92)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(18),
                        bottomRight: Radius.circular(18),
                      ),
                    ),
                    padding: const EdgeInsets.only(left: 58, top: 16, bottom: 14, right: 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          header,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (bgHints[bgIndex].isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(left: 2.0, top: 6.0, right: 2.0),
                            child: Text(
                              bgHints[bgIndex],
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.90),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28.0),
                      child: SingleChildScrollView(child: content),
                    ),
                  ),
                  if (currentStep != 0)
                    Row(
                      children: [
                        Expanded(child: Container()),
                        SizedBox(
                          width: 120,
                          height: 36,
                          child: LoveButton(
                            text: currentStep == 7
                                ? (isRegistering ? "Signing Up..." : "Sign Up")
                                : "Next",
                            onPressed: isRegistering
                                ? null
                                : () {
                              if (currentStep == 4 && hobbyOptions.isEmpty) {
                                _fetchHobbies();
                                return;
                              }
                              if (currentStep == 5 && interestOptions.isEmpty) {
                                _fetchInterests();
                                return;
                              }
                              if (currentStep == 7) {
                                if (passwordController.text.isEmpty || confirmPasswordController.text.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text("Please enter password and confirm.")),
                                  );
                                  return;
                                }
                                if (passwordController.text != confirmPasswordController.text) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text("Passwords do not match.")),
                                  );
                                  return;
                                }
                              }
                              nextStep();
                            },
                            fontSize: 15,
                            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
                          ),
                        ),
                      ],
                    ),
                  SizedBox(height: 16),
                ],
              ),
            ),
            _buildBackButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingScreen(String message) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.redAccent),
            SizedBox(height: 20),
            Text(message, style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorScreen(String error, {required VoidCallback retry}) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: Colors.redAccent, size: 64),
              SizedBox(height: 20),
              Text(
                error,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 20),
              LoveButton(
                text: "Retry",
                onPressed: retry,
                height: 42,
                fontSize: 16,
              ),
              SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(widget.parentContext),
                child: Text("Go Back", style: TextStyle(color: Colors.redAccent)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
