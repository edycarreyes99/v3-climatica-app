import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/domain/enum/chose_user_status_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/privacy_policy_text_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/choose_user_type/choose_user_type_provider.dart';
import 'package:v3_climatica_app/presentation/interest/interest_screen.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class ChooseUserTypeScreen extends StatefulWidget {
  const ChooseUserTypeScreen({super.key});

  @override
  State<ChooseUserTypeScreen> createState() => _ChooseUserTypeScreenState();
}

class _ChooseUserTypeScreenState extends State<ChooseUserTypeScreen> {
  late final ChooseUserTypeProvider provider;

  @override
  void initState() {
    super.initState();
    provider = locator<ChooseUserTypeProvider>();
    provider.addListener(_providerListener);
    provider.fetchUserTypeData();
  }

  void _providerListener() async {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = notif.l10n;

    switch (provider.status) {
      case ChoseUserStatusEnum.loading:
        notif.showLoading();
        break;

      case ChoseUserStatusEnum.loaded:
        notif.hideLoading();
        break;

      case ChoseUserStatusEnum.error:
        notif.hideLoading();
        notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
        break;

      case ChoseUserStatusEnum.noInternet:
        notif.hideLoading();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notif.showValidationError(
            title: l10n.noInternet,
            message: l10n.noInternetMessage,
            button: l10n.accept,
          );
        });
        break;

      default:
        break;
    }
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return AnimatedBuilder(
      animation: provider,
      builder: (context, _) {
        if (provider.isLoading && provider.userList.isEmpty) {
          return AppPageWidget(
            showAppBar: false,
            scroll: false,
            padding: EdgeInsets.zero,
            child: Center(
              child: CircularProgressIndicator(color: colorScheme.primary),
            ),
          );
        }

        final userTypes = provider.userList;

        return AppPageWidget(
          showAppBar: false, 
          scroll: false,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: ListView(
            children: [
              const SizedBox(height: AppSpacing.sm),
              SvgPicture.asset(
                AppSvg.bannerApp,
                width: MediaQuery.of(context).size.width * 0.6,
              ),

              const SizedBox(height: AppSpacing.sm),

              Text(
                l10n.chooseUserTypeKeepSafeCrops,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              Text(
                l10n.chooseUserTypeChooseIdentificationUserType,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              for (final userType in userTypes) ...[
                InkWell(
                  onTap: () async {
                    final ok = await provider.updateUserType(
                      userType.userTypeId,
                    );
                    if (!ok || !mounted) return;

                    final notif = locator<NotificationService>();
                    notif.hideLoading();

                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) => const InterestScreen(),
                        ),
                        (_) => false,
                      );
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: colorScheme.primary, width: 2),
                    ),
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      children: [
                        Expanded(
                          child: CachedImageWidget(
                            path: userType.imageUrl,
                            height: 160,
                            fit: BoxFit.fitWidth,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.only(
                              left: 12,
                              top: 10,
                              bottom: 20,
                            ),
                            decoration: BoxDecoration(
                              border: Border(
                                left: BorderSide(
                                  color: colorScheme.primary,
                                  width: 5,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  userType.name,
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  userType.description,
                                  style: textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],

              const SizedBox(height: AppSpacing.sm),

              Text(
                l10n.chooseUserTypeIfYouHaveAnyProblem,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.muted,
                ),
              ),

              const SizedBox(height: AppSpacing.xxl),

              const PrivacyPolicyWidget(),

              const SizedBox(height: AppSpacing.md),
            ],
          ),
        );
      },
    );
  }
}
