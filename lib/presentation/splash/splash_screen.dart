import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_state_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/domain/enum/sync_status_enum.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/choose_user_type/choose_user_type_screen.dart';
import 'package:v3_climatica_app/presentation/farm/farm_screen.dart';
import 'package:v3_climatica_app/presentation/interest/interest_screen.dart';
import 'package:v3_climatica_app/presentation/main/main_screen.dart';
import 'package:v3_climatica_app/presentation/onboarding/onboarding_screen.dart';
import 'package:v3_climatica_app/presentation/phone_registration/phone_registration_screen.dart';
import 'package:v3_climatica_app/presentation/splash/splash_provider.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/presentation/sycn/sync_screen.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';

// ✅ NUEVO: importa tu bootstrapper
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final SplashProvider provider;
  bool showSponsor = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    provider = locator<SplashProvider>();
    provider.addListener(_providerListener);

    _loadSponsorVisibility();
    provider.init();
  }

  void _providerListener() async {
    if (!mounted) return;
    if (_hasNavigated) return;

    final notif = locator<NotificationService>();
    final l10n = notif.l10n;
    final status = provider.status;

    switch (status) {
      case SyncStatusEnum.noInternet:
        notif.hideLoading();
        await notif.showValidationError(
          title: l10n.noInternet,
          message: l10n.noInternetMessage,
          button: l10n.accept,
          onConfirm: () => exit(0),
        );
        break;

      case SyncStatusEnum.errorServer:
        notif.hideLoading();
        final retry = await notif.showConfirmDialog(
          title: l10n.connectionError,
          message: l10n.serverErrorMessage,
          confirmText: l10n.retry,
          cancelText: l10n.exit,
        );

        if (retry == true) {
          provider.init();
        } else {
          exit(0);
        }
        break;

      case SyncStatusEnum.success:
        notif.hideLoading();
        await _runBootstrapSafely();
        _handleNavigation();
        break;

      default:
        break;
    }
  }

  Future<void> _runBootstrapSafely() async {
    try {
      if (!provider.isSessionValid) return;
      if (!provider.initialSyncCompleted) return;
      await locator<AppBootstrapper>().init();
    } catch (_) {
    }
  }

  void _handleNavigation() {
    if (_hasNavigated) return;

    final state = provider.userOnboardingState;

    if (!provider.isSessionValid) {
      _hasNavigated = true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => PhoneRegistrationScreen()),
      );
      return;
    }

    if (!provider.initialSyncCompleted) {
      _hasNavigated = true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => SyncScreen(forceSync: true)),
      );
      return;
    }

    if (state == UserOnboardingStateEnum.resgister.value) {
      _hasNavigated = true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => OnboardingScreen()),
      );
      return;
    }

    if (state == UserOnboardingStateEnum.chooseUserType.value) {
      _hasNavigated = true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ChooseUserTypeScreen()),
      );
      return;
    }

    if (state == UserOnboardingStateEnum.interest.value) {
      _hasNavigated = true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => InterestScreen()),
      );
      return;
    }

    if (state == UserOnboardingStateEnum.addFirstFarm.value) {
      _hasNavigated = true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => FarmScreen(
            lockScreen: true,
            showContinueWithoutSavingModal: true,
          ),
        ),
      );
      return;
    }

    _hasNavigated = true;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => MainScreen()),
    );
  }

  Future<void> _loadSponsorVisibility() async {
    final prefs = await AuthPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      showSponsor = prefs.getIsGlobalAPP();
    });
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    super.dispose();
  }

  String _mapStatusToText(SyncStatusEnum status, AppLocalizations l10n) {
    switch (status) {
      case SyncStatusEnum.checkingConnection:
        return l10n.splashScreenCheckingConnection;
      case SyncStatusEnum.noInternet:
        return l10n.splashScreenNoInternetConnection;
      case SyncStatusEnum.preparingSync:
        return l10n.splashScreenPreparingSync;
      case SyncStatusEnum.syncingCountries:
        return l10n.splashScreenSyncingCountries;
      case SyncStatusEnum.syncingFarms:
        return l10n.splashScreenSyncingFarms;
      case SyncStatusEnum.validatingSession:
        return l10n.splashScreenValidatingSession;
      case SyncStatusEnum.success:
        return l10n.splashScreenAllSynced;
      default:
        return l10n.splashScreenStartingApp;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final textColor = AppColors.text;
    final l10n = AppLocalizations.of(context)!;

    return AnimatedBuilder(
      animation: provider,
      builder: (_, __) {
        final message = _mapStatusToText(provider.status, l10n);

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: SafeArea(
            child: SingleChildScrollView(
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
                    const SizedBox(height: AppSpacing.xl),

                    if (!showSponsor)
                      Image.asset(AppImages.sponsorGT, height: 90),

                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.titleLarge(color: textColor),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    LinearProgressIndicator(
                      minHeight: 8,
                      backgroundColor: AppColors.muted.withValues(alpha: 0.2),
                      valueColor: AlwaysStoppedAnimation(primary),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
