 
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/presentation/phone_registration/phone_registration_screen.dart';
import 'package:v3_climatica_app/presentation/main_screen.dart'; 
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  bool? _isLoggedIn;
  late AuthPreferences _authPrefs;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    _authPrefs = await AuthPreferences.getInstance();
    final session = _authPrefs.getSession();
    print('Checking session: token = ${session?.token}');
    setState(() {
      _isLoggedIn = session != null && session.token.isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoggedIn == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return _isLoggedIn == false ? MainScreen() : const PhoneRegistrationScreen();
  }
}
