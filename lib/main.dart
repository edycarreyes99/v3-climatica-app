import 'package:flutter/material.dart';
import 'package:v3_climatica_app/app_initializer.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/locale_provider.dart';
import 'package:v3_climatica_app/presentation/database_viewer/database_viewer_screen.dart';

import 'package:v3_climatica_app/presentation/choose_user_type/choose_user_type_screen.dart';
import 'package:v3_climatica_app/presentation/code_verification/code_verification_screen.dart';
import 'package:v3_climatica_app/presentation/interest/interest_screen.dart';
import 'package:v3_climatica_app/presentation/market_price/market_price_screen.dart';
import 'package:v3_climatica_app/presentation/onboarding/onboarding_screen.dart';
import 'package:v3_climatica_app/presentation/phone_registration/phone_registration_screen.dart';
import 'theme/app_theme.dart';
import 'presentation/splash/splash_screen.dart';
import 'locator.dart';
import 'l10n/app_localizations.dart';
import 'presentation/main/main_screen.dart';
import 'presentation/sycn/sync_screen.dart';
import 'package:v3_climatica_app/presentation/farm/choose_farm_location_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();
  await AppInitializer.initializeAppSettings();
  //Language configuration
  locator<LocaleProvider>().loadlocale();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final localeProvider = locator<LocaleProvider>();
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: localeProvider,
      builder: (context, _) {
        return MaterialApp(
          navigatorKey: locator<NotificationService>().navigatorKey,
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: localeProvider.locale,
          theme: AppTheme.lightTheme(),
          themeMode: ThemeMode.light,
          home: const SplashScreen(),
          routes: {
            '/onboarding': (context) => const OnboardingScreen(),
            '/phoneregistration': (context) => const PhoneRegistrationScreen(),
            '/codeverification': (context) =>
            const CodeVerificationScreen(entryNumber: 0, phone: ""),
            '/sync': (context) => SyncScreen(forceSync: false),
            '/chooseUserType': (context) => ChooseUserTypeScreen(),
            '/main': (context) => MainScreen(),
            '/databaseviewer': (context) => const DatabaseViewerScreen(),
            '/interest': (context) => const InterestScreen(),
            '/chooseFarmLocation': (context) =>
                ChooseFarmLocationScreen(showSuccessModal: true),
            '/marketprice': (context) => MarketPriceScreen(),
          },
        );
      },
    );
  }
}
