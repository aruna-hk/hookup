import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../widgets/love_button.dart';
import '../widgets/love_text_field.dart';
import 'signup_page.dart';
import 'home_page.dart';
import '../models/user.dart';
import '../utils/user_local_storage.dart';
import '../services/isar_service.dart';

// You can extract this to a separate file for reuse
const List<Map<String, String>> countries = [
  {'code': '+254', 'flag': '🇰🇪', 'name': 'Kenya'},
  {'code': '+255', 'flag': '🇹🇿', 'name': 'Tanzania'},
  {'code': '+256', 'flag': '🇺🇬', 'name': 'Uganda'},
  {'code': '+1', 'flag': '🇺🇸', 'name': 'USA'},
];

// TODO: Update with your actual backend API endpoint
const String loginApiUrl = "http://localhost:8000/api/auth/login";

class LoginPage extends StatefulWidget {
  final BuildContext parentContext;
  final IsarService isarService;

  const LoginPage({
    Key? key,
    required this.parentContext,
    required this.isarService,
  }) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

enum LoginMethod { email, phone }

class _LoginPageState extends State<LoginPage> {
  LoginMethod _loginMethod = LoginMethod.email;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // country code for phone input
  String selectedFlag = countries[0]['flag']!;
  String selectedCode = countries[0]['code']!;

  // For forgot password
  final TextEditingController forgotPhoneController = TextEditingController();
  final TextEditingController forgotCodeController = TextEditingController();
  String forgotSelectedFlag = countries[0]['flag']!;
  String forgotSelectedCode = countries[0]['code']!;
  bool _showForgotPassword = false;
  bool _isSendingCode = false;
  bool _showForgotCodeEntry = false;
  bool _isLoggingIn = false;

  Color get blendedRed =>
      Color.lerp(Colors.redAccent, Colors.pinkAccent, 0.65)!;

  void _pickCountry({required bool forForgot}) async {
    final selected = await showModalBottomSheet<Map<String, String>>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: countries.map((c) {
            return ListTile(
              leading: Text(c['flag']!, style: const TextStyle(fontSize: 24)),
              title: Text('${c['name']} (${c['code']})'),
              onTap: () => Navigator.pop(context, c),
            );
          }).toList(),
        ),
      ),
    );
    if (selected != null) {
      setState(() {
        if (forForgot) {
          forgotSelectedFlag = selected['flag']!;
          forgotSelectedCode = selected['code']!;
        } else {
          selectedFlag = selected['flag']!;
          selectedCode = selected['code']!;
        }
      });
    }
  }

  void _requestForgotCode() async {
    setState(() {
      _isSendingCode = true;
    });
    // Simulate a request to your backend for sending an SMS code.
    try {
      final resp = await http.post(
        Uri.parse("$loginApiUrl/request-code"), // adjust endpoint if needed
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "phone": forgotSelectedCode + forgotPhoneController.text.trim(),
        }),
      );
      if (resp.statusCode == 200) {
        setState(() {
          _isSendingCode = false;
          _showForgotCodeEntry = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Login code sent to your phone.")),
        );
      } else {
        setState(() => _isSendingCode = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to send code: ${resp.body}")),
        );
      }
    } catch (e) {
      setState(() => _isSendingCode = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  Future<void> _loginWithCode() async {
    setState(() => _isLoggingIn = true);
    try {
      final resp = await http.post(
        Uri.parse(loginApiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "phone": forgotSelectedCode + forgotPhoneController.text.trim(),
          "code": forgotCodeController.text.trim(),
          "countryCode": forgotSelectedCode,
        }),
      );
      if (resp.statusCode == 200) {
        // Optionally handle user/token here
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (ctx) => HomePage(isarService: widget.isarService),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Login failed: ${resp.body}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => _isLoggingIn = false);
    }
  }

  Future<void> _login() async {
    setState(() => _isLoggingIn = true);
    try {
      Map<String, String> data;
      if (_loginMethod == LoginMethod.email) {
        data = {
          "email": emailController.text.trim(),
          "password": passwordController.text.trim(),
        };
      } else {
        data = {
          "phone": selectedCode + phoneController.text.trim(),
          "password": passwordController.text.trim(),
          "countryCode": selectedCode,
        };
      }
      final resp = await http.post(
        Uri.parse(loginApiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );
      if (resp.statusCode == 200) {
        // Optionally handle user/token here
        final decoded = jsonDecode(resp.body);
        final user = User.fromJson(decoded);
        await saveUser(user);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomePage(isarService: widget.isarService),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Login failed: ${resp.body}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => _isLoggingIn = false);
    }
  }

  Widget _buildPhoneInput({
    required TextEditingController controller,
    required String flag,
    required String code,
    required VoidCallback onTapFlag,
    bool enabled = true,
    String? hint,
  }) {
    return Row(
      children: [
        GestureDetector(
          onTap: onTapFlag,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.redAccent.withOpacity(0.09),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.redAccent),
            ),
            child: Row(
              children: [
                Text(flag, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 7),
                Text(
                  code,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                    fontSize: 15,
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.redAccent),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: LoveTextField(
            label: hint ?? "Phone",
            controller: controller,
            keyboardType: TextInputType.phone,
            enabled: enabled,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginContent(BuildContext context, BoxConstraints constraints) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Login method toggle (pill style)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _LoginOptionChip(
              text: "Email",
              selected: _loginMethod == LoginMethod.email,
              onTap: () => setState(() {
                _loginMethod = LoginMethod.email;
                _showForgotPassword = false;
                _showForgotCodeEntry = false;
              }),
              blendedRed: blendedRed,
            ),
            const SizedBox(width: 14),
            _LoginOptionChip(
              text: "Phone",
              selected: _loginMethod == LoginMethod.phone,
              onTap: () => setState(() {
                _loginMethod = LoginMethod.phone;
                _showForgotPassword = false;
                _showForgotCodeEntry = false;
              }),
              blendedRed: blendedRed,
            ),
          ],
        ),
        const SizedBox(height: 28),
        // Form fields
        if (_loginMethod == LoginMethod.email) ...[
          LoveTextField(
            label: "Email",
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
          ),
          LoveTextField(
            label: "Password",
            controller: passwordController,
            obscureText: true,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              TextButton(
                onPressed: () {
                  setState(() {
                    _showForgotPassword = true;
                    _showForgotCodeEntry = false;
                  });
                },
                child: const Text(
                  "Forgot Password?",
                  style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w500),
                ),
              ),
              const Spacer(),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 110,
                  minWidth: 80,
                ),
                child: LoveButton(
                  text: _isLoggingIn ? "..." : "Login",
                  onPressed: _isLoggingIn
                      ? null
                      : () {
                          if (emailController.text.isNotEmpty &&
                              passwordController.text.isNotEmpty) {
                            _login();
                          }
                        },
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ] else ...[
          _buildPhoneInput(
            controller: phoneController,
            flag: selectedFlag,
            code: selectedCode,
            onTapFlag: () => _pickCountry(forForgot: false),
          ),
          LoveTextField(
            label: "Password",
            controller: passwordController,
            obscureText: true,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              TextButton(
                onPressed: () {
                  setState(() {
                    _showForgotPassword = true;
                    _showForgotCodeEntry = false;
                  });
                },
                child: const Text(
                  "Forgot Password?",
                  style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w500),
                ),
              ),
              const Spacer(),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 110,
                  minWidth: 80,
                ),
                child: LoveButton(
                  text: _isLoggingIn ? "..." : "Login",
                  onPressed: _isLoggingIn
                      ? null
                      : () {
                          if (phoneController.text.isNotEmpty &&
                              passwordController.text.isNotEmpty) {
                            _login();
                          }
                        },
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              "Don't have an account?",
              style: TextStyle(color: Colors.redAccent.withOpacity(0.9)),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (ctx) =>
                        SignupPage(parentContext: context, isarService: widget.isarService),
                  ),
                );
              },
              child: const Text(
                "Sign up",
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildForgotPasswordContent(BuildContext context, BoxConstraints constraints) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.redAccent),
              tooltip: "Back to login",
              onPressed: () {
                setState(() {
                  _showForgotPassword = false;
                  _showForgotCodeEntry = false;
                  forgotPhoneController.clear();
                  forgotCodeController.clear();
                });
              },
            ),
            const Text(
              "Forgot Password",
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (!_showForgotCodeEntry) ...[
          _buildPhoneInput(
            controller: forgotPhoneController,
            flag: forgotSelectedFlag,
            code: forgotSelectedCode,
            onTapFlag: () => _pickCountry(forForgot: true),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: LoveButton(
              text: _isSendingCode ? "Sending..." : "Request Code",
              onPressed: _isSendingCode
                  ? null
                  : () {
                      if (forgotPhoneController.text.isNotEmpty) {
                        _requestForgotCode();
                      }
                    },
            ),
          ),
        ] else ...[
          _buildPhoneInput(
            controller: forgotPhoneController,
            flag: forgotSelectedFlag,
            code: forgotSelectedCode,
            onTapFlag: () {}, // disabled
            enabled: false,
          ),
          LoveTextField(
            label: "Login Code",
            controller: forgotCodeController,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: LoveButton(
              text: _isLoggingIn ? "..." : "Login",
              onPressed: _isLoggingIn
                  ? null
                  : () {
                      if (forgotPhoneController.text.isEmpty ||
                          forgotCodeController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("All fields required.")),
                        );
                        return;
                      }
                      _loginWithCode();
                    },
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(52),
        child: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: blendedRed.withOpacity(0.94),
          elevation: 1.6,
          centerTitle: false,
          toolbarHeight: 52,
          titleSpacing: 0,
          leading: Padding(
            padding: const EdgeInsets.only(left: 0, top: 2),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
              onPressed: () => Navigator.pop(widget.parentContext),
              padding: const EdgeInsets.only(left: 2, top: 2, right: 0, bottom: 0),
              constraints: const BoxConstraints(),
            ),
          ),
          title: Padding(
            padding: const EdgeInsets.only(left: 0, top: 8, bottom: 0),
            child: Transform(
              alignment: Alignment.centerLeft,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..scale(0.94, 1.0)
                ..rotateZ(-0.09),
              child: Text(
                "casbLove",
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: "Pacifico",
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                  fontSize: 19.8,
                  decoration: TextDecoration.none,
                  shadows: [
                    Shadow(
                      color: blendedRed.withOpacity(0.39),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                    const Shadow(
                      color: Colors.black26,
                      blurRadius: 3,
                      offset: Offset(1, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(10),
              bottomRight: Radius.circular(10),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 420,
                  ),
                  child: _showForgotPassword
                      ? _buildForgotPasswordContent(context, constraints)
                      : _buildLoginContent(context, constraints),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginOptionChip extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback onTap;
  final Color blendedRed;
  const _LoginOptionChip({
    required this.text,
    required this.selected,
    required this.onTap,
    required this.blendedRed,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 170),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? blendedRed : Colors.grey[100],
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
              color: blendedRed.withOpacity(selected ? 0.7 : 0.18), width: 1.5),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: blendedRed.withOpacity(0.11),
                    blurRadius: 7,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Text(
          text,
          style: TextStyle(
            color: selected ? Colors.white : blendedRed,
            fontWeight: FontWeight.bold,
            fontSize: 15.2,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}
