import 'package:async/async.dart';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userNameController = TextEditingController();
  final _passwordController = TextEditingController();

  CancelableOperation? _operation;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _userNameController.text = 'dml@agroclimatica.com';
    _passwordController.text = 'utBrGVrYY1';
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // final authProvider = context.watch<AuthenticationProvider>();
    // final orderProvider = context.watch<OrderProvider>();

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // SizedBox(
                //   height: 100,
                //   child: Image.asset(
                //     'assets/icon/logo.png',
                //     fit: BoxFit.contain,
                //   ),
                // ),
                const SizedBox(height: 24),
                TextField(
                  controller: _userNameController,
                  decoration: const InputDecoration(
                    labelText: 'User',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: Size(
                        double.infinity,
                        48,
                      ), // ancho máximo, altura 48
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          6,
                        ), // Borde redondeado menor
                      ),
                    ),
                    onPressed: () async {
                      if (_formKey.currentState?.validate() ?? false) {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) => PopScope(
                            canPop: true,
                            child: const Dialog(
                              backgroundColor: Colors.transparent,
                              elevation: 0,
                              child: Center(child: CircularProgressIndicator()),
                            ),
                          ),
                        ).then((value) {
                          // Aquí detectas que el diálogo se cerró, sea con back o pop programado
                          _operation?.cancel();
                        });

                        // _operation = CancelableOperation.fromFuture(() async {
                        //   final user = _userNameController.text.trim();
                        //   final pass = _passwordController.text.trim();

                        //   final result = authProvider.login(user, pass);

                        //   return result;
                        // }());

                        // final result = await _operation!.value;

                        if (!context.mounted) return;
                      }
                    },
                    child: const Text('LOGIN'),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Align(
                    alignment: Alignment.center,
                    child: GestureDetector(
                      // onTap: () =>
                      //     _launchURL('https://cempos.com/forgot-password'),
                      child: const Text(
                        'Did you forget your password?',
                        style: TextStyle(decoration: TextDecoration.none),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Align(
                    alignment: Alignment.center,
                    child: GestureDetector(
                      // onTap: () => _launchURL('https://cempos.com/signup'),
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
