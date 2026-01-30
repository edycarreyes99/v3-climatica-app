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
          return AppPageWidget(
            scroll: true,
            padding: EdgeInsets.zero,
            child: CircularProgressIndicator(color: colorScheme.primary),
          );
        }

        final onboardingData = onboardingProvider.onboardingData;

        return AppPageWidget(
          scroll: false,
          showAppBar: false,
          footer: _buildFooterButton(
            text: _currentPage == onboardingData.length - 1
                ? l10n.onboardingStart
                : l10n.onboardingContinue,
            onPressed: onClickContinue,
          ),
          footerHeight: AppDimens.footerHeight, 
          footerPadding: AppDimens.footerPadding,
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.xxl),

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
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 0),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => onboardingProvider.skipOnboarding(),
                      child: Text(
                        l10n.onboardingOmit,
                        style: textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              Expanded(
                child: CarouselWidget<Map<String, String>>(
                  controller: _pageController,
                  items: onboardingData,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemBuilder: (context, item, index) {
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final screenH = MediaQuery.of(context).size.height;
                        final imageH = (screenH * 0.32).clamp(200.0, 280.0);

                        return SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          child: Column(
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
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                item['description']!,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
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
