import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_state_enum.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/choose_user_type/choose_user_type_screen.dart';
import 'package:v3_climatica_app/presentation/farm/farm_screen.dart';
import 'package:v3_climatica_app/presentation/interest/interest_screen.dart';
import 'package:v3_climatica_app/presentation/main/main_screen.dart';
import 'package:v3_climatica_app/presentation/onboarding/onboarding_screen.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/presentation/sycn/sync_provider.dart';

class SyncScreen extends StatefulWidget {
  final bool forceSync;

  const SyncScreen({super.key, required this.forceSync});

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startSync();
    });
  }

  void _handleNavigation() {
    final syncProvider = locator<SyncProvider>();
    final state = syncProvider.userOnboardingState;

    if (state == UserOnboardingStateEnum.resgister.value) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => OnboardingScreen()),
      );
      return;
    }

    if (state == UserOnboardingStateEnum.chooseUserType.value) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ChooseUserTypeScreen()),
      );
      return;
    }

    if (state == UserOnboardingStateEnum.interest.value) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => InterestScreen()),
      );
      return;
    }

    if (state == UserOnboardingStateEnum.addFirstFarm.value) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => FarmScreen(showContinueWithoutSavingModal: true),
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => MainScreen()),
    );
  }

  Future<void> _startSync() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final syncProvider = locator<SyncProvider>();
      bool result = await syncProvider.syncInitialCatalogs();

      if (!result) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.unexpectedErrorOccurredTryAgainLater),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final prefs = await AuthPreferences.getInstance();
      await prefs.setInitialSyncCompleted(true);
      await locator<AppBootstrapper>().init();
      
      if (!mounted) return;

      _handleNavigation();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.unexpectedErrorOccurredTryAgainLater),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: !widget.forceSync,
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text(l10n.syncScreenDataSynchronization),
            ],
          ),
        ),
      ),
    );
  }
}
