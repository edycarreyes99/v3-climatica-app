import 'dart:async';
import 'dart:io';
 
import 'package:flutter/material.dart'; 
import 'package:v3_climatica_app/domain/providers/category_provider.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/login_screen.dart';
import 'package:v3_climatica_app/presentation/main_screen.dart';
import 'package:v3_climatica_app/presentation/root_page.dart';
import 'package:v3_climatica_app/presentation/sync_screen.dart';
import 'package:provider/provider.dart';
import 'constants.dart';
import 'locator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();

  // Inicia el inspector (solo en desarrollo)

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> { 

  @override
  void initState() {
    super.initState(); 
  }
 
  Future<bool> _hasInternet() async {
    try {
      final result = await InternetAddress.lookup('example.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() { 
    super.dispose();
  }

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
        theme: ThemeData(
          scaffoldBackgroundColor: kBackgroundColor,
          // colorScheme: ColorScheme.fromSeed(seedColor: kPrimaryColor),
          colorScheme:
              ColorScheme.fromSeed(
                seedColor: kPrimaryColor, // Tu color primario
                brightness: Brightness.light,
              ).copyWith(
                primary: kPrimaryColor, // Sobrescribe el color primario exacto
              ),
          primaryColor: kPrimaryColor,
          textTheme: Theme.of(context).textTheme.apply(bodyColor: kTextColor),
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: const RootPage(),
        routes: {
          '/login': (context) => LoginScreen(),
          '/sync': (context) => SyncScreen(),
          '/main': (context) => MainScreen(),
        },
      ),
    );
  }
}
