import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:v3_climatica_app/app_initializer.dart';
import 'theme/app_theme.dart';
import 'presentation/splash/splash_screen.dart';
import 'package:v3_climatica_app/domain/providers/category_provider.dart';
import 'locator.dart';
import 'l10n/app_localizations.dart';
import 'constants.dart';
import 'presentation/login/login_screen.dart';
import 'presentation/main_screen.dart';
import 'presentation/root_page.dart';
import 'presentation/sync_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();
  await AppInitializer.initializeAppSettings();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => locator<CategoryProvider>()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.lightTheme(),
        darkTheme: AppTheme.darkTheme(),
        themeMode: ThemeMode.system,
        home: const SplashScreen(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/sync': (context) =>  SyncScreen(),
          '/main': (context) =>  MainScreen(),
          '/root': (context) => const RootPage(),
        },
      ),
    );
  }
}
