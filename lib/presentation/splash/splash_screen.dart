import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/login/login_screen.dart';
import 'package:v3_climatica_app/presentation/main_screen.dart';
import 'package:v3_climatica_app/shared_preferences.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _showSponsor = false;

  @override
  void initState() {
    super.initState();
    _loadSponsorVisibility();

    Future.delayed(const Duration(seconds: 3), () {
      _validateSession();
    });
    
  }

  Future<void> _loadSponsorVisibility() async {
    final prefs = await AuthPreferences.getInstance();
    final value = prefs.getIsGlobalAPP();
    setState(() {
      _showSponsor = value;
    });
  }

  Future<void> _validateSession() async {

   final prefs = await AuthPreferences.getInstance();

    if (!mounted) return;

    final isValid = prefs.isSessionValid();

    if (isValid) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => MainScreen()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.xxl),

              SvgPicture.asset('assets/svg/banner_app.svg', width: 240),

              const SizedBox(height: AppSpacing.lg),

              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                child: Image.asset(
                  'assets/images/splash_banner_onboarding.png',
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
                    'assets/images/sponsor_guatemala.png',
                    fit: BoxFit.contain,
                  ),
                ),

              Text(
                AppLocalizations.of(context)!.splashScreenStartingApp,
                textAlign: TextAlign.center,
                style: AppTextStyles.titleLarge(textColor!),
              ),
              const SizedBox(height: AppSpacing.md),

              /// BARRA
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
  }
}
