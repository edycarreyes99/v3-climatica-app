import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/loading_status_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/privacy_policy_text_widget.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/choose_user_type/choose_user_type_screen_provider.dart';
import 'package:v3_climatica_app/presentation/interest/interest_screen.dart';
import 'package:v3_climatica_app/presentation/main_screen.dart';

class ChooseUserTypeScreen extends StatefulWidget {
  const ChooseUserTypeScreen({super.key});

  @override
  State<ChooseUserTypeScreen> createState() => _ChooseUserTypeScreenState();
}

class _ChooseUserTypeScreenState extends State<ChooseUserTypeScreen> {
  late final ChooseUserTypeScreenProvider provider;

  @override
  void initState() {
    super.initState();
    provider = locator<ChooseUserTypeScreenProvider>();

    provider.addListener(_providerListener);
    provider.fetchUserTypeData();
  }

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = notif.l10n;
    final status = provider.status;

    if (status == LoadingStatusEnum.loading) {
      notif.showLoading();
    } else {
      if (status == LoadingStatusEnum.loaded) {
        notif.hideLoading();
      }

      if (status == LoadingStatusEnum.error) {
        notif.hideLoading();
        notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
      }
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
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: colorScheme.primary),
            ),
          );
        }

        final userTypes = provider.userList;

        return Scaffold(
          body: ListView(
            padding: const EdgeInsets.fromLTRB(15, 60, 15, 0),
            children: [
              SvgPicture.asset(AppSvg.bannerApp, width: 240),
              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 45.0),
                child: Text(
                  l10n.chooseUserTypeKeepSafeCrops,
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(top: 25, bottom: 8),
                child: Text(
                  l10n.chooseUserTypeChooseIdentificationUserType,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ),

              for (var userType in userTypes) ...{
                InkWell(
                  onTap: () async {
                    final ok = await provider.updateMyUserType(
                      userType.userTypeId,
                    );
                    if (ok && mounted) {
                      final notif = locator<NotificationService>();
                      notif.hideLoading();
                      final prefs = await AuthPreferences.getInstance();

                      if (prefs.getCompleteInterest()) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (_) => MainScreen()),
                            (_) => false,
                          );
                        });
                      } else {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (_) => const InterestScreen(),
                            ),
                            (_) => false,
                          );
                        });
                      }
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: colorScheme.primary, width: 2),
                    ),
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      children: [
                        Expanded(
                          child: Image.asset(
                            userType.imageUrl,
                            height: 160,
                            fit: BoxFit.fitWidth,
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
                                    color: colorScheme.primary,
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
                const SizedBox(height: 10),
              },

              const SizedBox(height: 20),
              Text(
                l10n.chooseUserTypeIfYouHaveAnyProblem,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
              ),

              const Padding(
                padding: EdgeInsets.only(top: 100.0),
                child: PrivacyPolicyWidget(),
              ),
            ],
          ),
        );
      },
    );
  }
}
