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
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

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
          return;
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
    if (onboardingData.isEmpty) return;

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
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: onboardingProvider,
      builder: (context, _) {
        if (onboardingProvider.isLoading &&
            onboardingProvider.onboardingData.isEmpty) {
          return AppPageWidget(
            scroll: false,
            padding: EdgeInsets.zero,
            showAppBar: false,
            child: Center(
              child: CircularProgressIndicator(color: colorScheme.primary),
            ),
          );
        }

        final onboardingData = onboardingProvider.onboardingData;

        return AppPageWidget(
          scroll: true, 
          showAppBar: false,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          footer: _buildFooterButton(
            text: _currentPage == onboardingData.length - 1
                ? l10n.onboardingStart
                : l10n.onboardingContinue,
            onPressed: onClickContinue,
          ),
          footerHeight: AppDimens.footerHeight,
          footerPadding: AppDimens.footerPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.xxl),

              SvgPicture.asset(
                AppSvg.bannerApp,
                width: MediaQuery.of(context).size.width * 0.6,
              ),

              const SizedBox(height: AppSpacing.sm),

              Align(
                alignment: Alignment.centerRight,
                child: IgnorePointer(
                  ignoring: _currentPage == onboardingData.length - 1,
                  child: Opacity(
                    opacity: _currentPage == onboardingData.length - 1
                        ? 0.0
                        : 1.0,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 0),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => onboardingProvider.skipOnboarding(),
                      child: Text(
                        l10n.onboardingOmit,
                        style: AppTextStyles.bodyLargeBold(),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              CarouselWidget<Map<String, String>>(
                controller: _pageController,
                height: (MediaQuery.of(context).size.height * 0.52).clamp(
                  320.0,
                  520.0,
                ),
                items: onboardingData,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, item, index) {
                  final screenH = MediaQuery.of(context).size.height;
                  final imageH = (screenH * 0.26).clamp(160.0, 250.0);

                  return Column(
                    mainAxisSize: MainAxisSize.min, 
                    children: [
                      CachedImageWidget(
                        path: item['image']!,
                        width: MediaQuery.of(context).size.width * 0.85,
                        height: imageH,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        item['title']!,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyLargeBold(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          item['description']!,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium(),
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: AppSpacing.md),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFooterButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(onPressed: onPressed, child: Text(text)),
    );
  }
}
