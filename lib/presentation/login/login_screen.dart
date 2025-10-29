import 'package:async/async.dart';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/api/services/auth_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/main_screen.dart';
import 'package:v3_climatica_app/shared_preferences.dart'; // your AuthPreferences class

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userNameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isVerifying = false;

  CancelableOperation? _operation;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Pre-fill default credentials (for testing)
    _userNameController.text = 'dml@agroclimatica.com';
    _passwordController.text = 'utBrGVrYY1';
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// 🔹 Simulated login verification using OTP-like logic
  Future<void> _verifyOtp() async {
    setState(() => _isVerifying = true);

    // Simulate authentication (replace with real API call if needed)
    final token = await AuthService.verifyOtp("+505", "88888888", "444444");

    setState(() => _isVerifying = false);

    if (!mounted) return;
    Navigator.pop(context); // Close loading dialog

    if (token != null) {
      // 🔹 Save session in SharedPreferences
      final prefs = await AuthPreferences.getInstance();
      await prefs.saveSession(token);

      // 🔹 Redirect to main screen
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => MainScreen()),
        (_) => false,
      );
    } else {
      // 🔹 Show error if token is null
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid code or login failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 24),

                // Username input
                TextField(
                  controller: _userNameController,
                  decoration: const InputDecoration(
                    labelText: 'User',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                // Password input
                TextField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                ),

                const SizedBox(height: 16),

                // 🔹 LOGIN button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    onPressed: () async {
                      if (_formKey.currentState?.validate() ?? true) {
                        // 🔹 Show loading dialog
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) => const Dialog(
                            backgroundColor: Colors.transparent,
                            elevation: 0,
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        );

                        // 🔹 Simulate login verification
                        await _verifyOtp();
                      }
                    },
                    child: const Text('LOGIN'),
                  ),
                ),

                const SizedBox(height: 12),

                // Forgot password link
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Align(
                    alignment: Alignment.center,
                    child: GestureDetector(
                      child: const Text(
                        'Did you forget your password?',
                        style: TextStyle(decoration: TextDecoration.none),
                      ),
                    ),
                  ),
                ),

                // Create account link
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Align(
                    alignment: Alignment.center,
                    child: GestureDetector(
                      child: const Text(
                        'Create account',
                        style: TextStyle(decoration: TextDecoration.none),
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

  /// Returns localized error message based on code
  String getErrorMessage(BuildContext context, int? errorCode) {
    final loc = AppLocalizations.of(context)!;

    switch (errorCode) {
      case 1:
        return loc.authenticationErrorCodeInvalidUser;
      case 2:
        return loc.authenticationErrorCodeUserPasswordIncorrect;
      case 9:
        return loc.authenticationErrorCodeUserSuspended;
      default:
        return loc.authenticationErrorCodeInvalidUser;
    }
  }
}
