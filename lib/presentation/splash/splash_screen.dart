import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_enum.dart';
import 'package:v3_climatica_app/domain/enum/sync_error_enum.dart';
import 'package:v3_climatica_app/domain/enum/sync_status_enum.dart';
import 'package:v3_climatica_app/domain/providers/user_provider.dart';
import 'package:v3_climatica_app/presentation/choose_user_type/choose_user_type_screen.dart';
import 'package:v3_climatica_app/presentation/interest/interest_screen.dart';
import 'package:v3_climatica_app/presentation/main_screen.dart';
import 'package:v3_climatica_app/presentation/onboarding/onboarding_screen.dart';
import 'package:v3_climatica_app/presentation/phone_registration/phone_registration_screen.dart';
import 'package:v3_climatica_app/presentation/sync_screen.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';
import 'package:v3_climatica_app/domain/providers/sync_provider.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _showSponsor = false;
  int _userOnboardingState = 0;

  @override
  void initState() {
    super.initState();
    _loadSponsorVisibility();

    Future.delayed(const Duration(milliseconds: 500), () async {
      await _startAppInitialization();
    });
  }

  /// Loads sponsor visibility from preferences
  Future<void> _loadSponsorVisibility() async {
    final prefs = await AuthPreferences.getInstance();
    final value = prefs.getIsGlobalAPP();
    setState(() {
      _showSponsor = value;
    });
  }

  /// Starts the initialization and synchronization process
  Future<void> _startAppInitialization() async {
    final l10n = AppLocalizations.of(context)!;
    final prefs = await AuthPreferences.getInstance();
    final syncProvider = locator<SyncProvider>();
    final userProvider = locator<UserProvider>();
    _userOnboardingState = (await userProvider.getUserOboardingState())!;

    //  If user already has a valid token → skip sync
    if (prefs.isSessionValid()) {
      syncProvider.showValidatingSession();
      await Future.delayed(const Duration(seconds: 1));
      await _validateSession();
      return;
    }

    // Try synchronization
    SyncErrorEnum result = await syncProvider.syncInitialCatalogs();

    // Handle errors
    while (result != SyncErrorEnum.none) {
      if (!mounted) return;

      if (result == SyncErrorEnum.noInternet) {
        await _showExitDialog(
          title: l10n.noInternet,
          message: l10n.noInternetMessage,
          exitLabel: l10n.exit,
        );
        exit(0);
      }

      if (result == SyncErrorEnum.serverError) {
        final retry = await _showRetryExitDialog(
          title: l10n.connectionError,
          message: l10n.serverErrorMessage,
          retryLabel: l10n.retry,
          exitLabel: l10n.exit,
        );

        if (retry == true) {
          result = await syncProvider.syncInitialCatalogs();
        } else {
          exit(0);
        }
      }
    }

    // Validate session after successful sync
    syncProvider.showValidatingSession();
    await Future.delayed(const Duration(seconds: 1));
    await _validateSession();
  }

  /// Validates user session
  Future<void> _validateSession() async {
    final prefs = await AuthPreferences.getInstance();
    if (!mounted) return;

    final sessionValid = prefs.isSessionValid();
    final initialSyncDone = prefs.getInitialSyncCompleted();
    final omitOnboarding = prefs.getOmitOnboarding();

    if (!sessionValid) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PhoneRegistrationScreen()),
      );
      return;
    }

    if (!initialSyncDone) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SyncScreen(forceSync: true)),
      );
      return;
    }

    if (!omitOnboarding) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    } else {
      int userOnboardingState = _userOnboardingState;

      if (userOnboardingState == UserOnboardingStepEnum.loggedIn.value ||
          userOnboardingState == UserOnboardingStepEnum.chooseUserType.value) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => ChooseUserTypeScreen()),
        );
      }

      if (userOnboardingState == UserOnboardingStepEnum.interest.value) {
        Navigator.of(
          context,
        ).pushReplacement(MaterialPageRoute(builder: (_) => InterestScreen()));
        return;
      }

      if (userOnboardingState == UserOnboardingStepEnum.completed.value) {
        Navigator.of(
          context,
        ).pushReplacement(MaterialPageRoute(builder: (_) => MainScreen()));
        return;
      }
    }
  }

  /// Popup with single “EXIT” option (no internet)
  Future<void> _showExitDialog({
    required String title,
    required String message,
    required String exitLabel,
  }) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message, textAlign: TextAlign.center),
        actions: [TextButton(onPressed: () => exit(0), child: Text(exitLabel))],
      ),
    );
  }

  /// Popup with “Retry” and “Exit” options (server or timeout error)
  Future<bool?> _showRetryExitDialog({
    required String title,
    required String message,
    required String retryLabel,
    required String exitLabel,
  }) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message, textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(retryLabel),
          ),
          TextButton(onPressed: () => exit(0), child: Text(exitLabel)),
        ],
      ),
    );
  }

  /// Maps SyncStatusEnum to localized text
  String _getStatusMessage(SyncStatusEnum status, AppLocalizations l10n) {
    switch (status) {
      case SyncStatusEnum.checkingConnection:
        return l10n.splashScreenCheckingConnection;
      case SyncStatusEnum.noInternet:
        return l10n.splashScreenNoInternetConnection;
      case SyncStatusEnum.preparingSync:
        return l10n.splashScreenPreparingSync;
      case SyncStatusEnum.syncingCountries:
        return l10n.splashScreenSyncingCountries;
      case SyncStatusEnum.success:
        return l10n.splashScreenAllSynced;
      case SyncStatusEnum.errorServer:
        return l10n.splashScreenSyncError;
      case SyncStatusEnum.validatingSession:
        return l10n.splashScreenValidatingSession;
      default:
        return l10n.splashScreenStartingApp;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final textColor = theme.textTheme.bodyLarge?.color;
    final l10n = AppLocalizations.of(context)!;

    return ChangeNotifierProvider.value(
      value: locator<SyncProvider>(),
      child: Consumer<SyncProvider>(
        builder: (context, syncProvider, _) {
          final message = _getStatusMessage(syncProvider.status, l10n);

          return Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Column(
                  children: [
                    const SizedBox(height: AppSpacing.xxl),
                    SvgPicture.asset(AppSvg.bannerApp, width: 240),
                    const SizedBox(height: AppSpacing.lg),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      child: Image.asset(
                        AppImages.splashBannerOnboarding,
                        width: double.infinity,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const Spacer(),
                    if (!_showSponsor)
                      SizedBox(
                        height: 90,
                        width: double.infinity,
                        child: Image.asset(
                          AppImages.sponsorGT,
                          fit: BoxFit.contain,
                        ),
                      ),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.titleLarge(textColor!),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppSpacing.radius),
                      child: LinearProgressIndicator(
                        minHeight: 8,
                        backgroundColor: AppColors.muted.withValues(alpha: 0.2),
                        valueColor: AlwaysStoppedAnimation(primary),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
