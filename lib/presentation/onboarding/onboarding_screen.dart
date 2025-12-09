import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_state_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/core/widgets/carousel_widget.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/choose_user_type/choose_user_type_screen.dart';
import 'package:v3_climatica_app/presentation/interest/interest_screen.dart';
import 'package:v3_climatica_app/presentation/main/main_screen.dart';
import 'package:v3_climatica_app/presentation/onboarding/onboarding_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final onboardingProvider = locator<OnboardingProvider>();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    onboardingProvider.fetchOnboardingData();
    onboardingProvider.addListener(_providerListener);
  }

  void _providerListener() async {
    if (!mounted) return;
    final notif = locator<NotificationService>();
    final l10n = notif.l10n;

    if (onboardingProvider.status == OnboardingStatus.skipped) {
      onboardingProvider.reset();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        final userOnboardingState = onboardingProvider.userOnboardingState;

        if (userOnboardingState == UserOnboardingStateEnum.resgister.value ||
            userOnboardingState ==
                UserOnboardingStateEnum.chooseUserType.value) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const ChooseUserTypeScreen()),
          );
        }

        if (userOnboardingState == UserOnboardingStateEnum.interest.value) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const InterestScreen()),
          );
          return;
        }

        if (userOnboardingState == UserOnboardingStateEnum.completed.value) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MainScreen()),
          );
          return;
        }
      });
    }

    if (onboardingProvider.status == OnboardingStatus.noInternet) {
      onboardingProvider.reset();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notif.showValidationError(
          title: l10n.noInternet,
          message: l10n.noInternetMessage,
          button: l10n.accept,
        );
      });
    }
  }

  void onClickContinue() {
    final onboardingData = onboardingProvider.onboardingData;
    if (_currentPage == onboardingData.length - 1) {
      onboardingProvider.skipOnboarding();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    onboardingProvider.removeListener(_providerListener);
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return AnimatedBuilder(
      animation: onboardingProvider,
      builder: (context, _) {
        if (onboardingProvider.isLoading &&
            onboardingProvider.onboardingData.isEmpty) {
          return AppPage(
            center: true,
            scroll: false,
            padding: EdgeInsets.zero,
            child: CircularProgressIndicator(color: colorScheme.primary),
          );
        }

        final onboardingData = onboardingProvider.onboardingData;

        return AppPage(
          scroll: true,
          footer: SizedBox(
            width: double.infinity,
            height: 58,
            child: ElevatedButton(
              onPressed: onClickContinue,
              child: Text(
                _currentPage == onboardingData.length - 1
                    ? l10n.onboardingStart
                    : l10n.onboardingContinue,
              ),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 24),

              SvgPicture.asset(
                AppSvg.bannerApp,
                width: MediaQuery.of(context).size.width * 0.6,
              ),

              Align(
                alignment: Alignment.centerRight,
                child: IgnorePointer(
                  ignoring: _currentPage == onboardingData.length - 1,
                  child: Opacity(
                    opacity: _currentPage == onboardingData.length - 1
                        ? 0.0
                        : 1.0,
                    child: TextButton(
                      onPressed: () => onboardingProvider.skipOnboarding(),
                      child: Text(
                        l10n.onboardingOmit,
                        style: textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              CarouselWidget<Map<String, String>>(
                controller: _pageController,
                items: onboardingData,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, item, index) {
                  final screenH = MediaQuery.of(context).size.height;
                  final imageH = (screenH * 0.32).clamp(200.0, 280.0);
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CachedImageWidget(
                        path: item['image']!,
                        width: MediaQuery.of(context).size.width * 0.85,
                        height: imageH,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        item['title']!,
                        textAlign: TextAlign.center,
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        softWrap: true,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        item['description']!,
                        textAlign: TextAlign.center,
                        softWrap: true,
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
