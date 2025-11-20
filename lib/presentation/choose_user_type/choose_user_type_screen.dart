import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/loading_status_enum.dart';
import 'package:v3_climatica_app/core/utils/modals.dart';
import 'package:v3_climatica_app/core/widgets/privacy_policy_text_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/choose_user_type/choose_user_type_screen_provider.dart';
import 'package:v3_climatica_app/presentation/main_screen.dart';
import 'package:v3_climatica_app/presentation/interest/interest_screen.dart';

class ChooseUserTypeScreen extends StatefulWidget {
  const ChooseUserTypeScreen({super.key});

  @override
  State<ChooseUserTypeScreen> createState() => _ChooseUserTypeScreenState();
}

class _ChooseUserTypeScreenState extends State<ChooseUserTypeScreen> {
  late final ChooseUserTypeScreenProvider chooseUserTypeScreenProvider;

  @override
  void initState() {
    super.initState();
    chooseUserTypeScreenProvider = locator<ChooseUserTypeScreenProvider>();
    chooseUserTypeScreenProvider.addListener(_providerListener);
    chooseUserTypeScreenProvider.fetchUserTypeData();
  }

  void _providerListener() {
    if (!mounted) return;

    final status = chooseUserTypeScreenProvider.status;

    if (status == LoadingStatusEnum.loading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showLoadingModal(context: context);
      });
    } else if (status == LoadingStatusEnum.loaded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        hideLoadingModal(context: context);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const InterestScreen()),
        );
      });
    } else if (status == LoadingStatusEnum.error) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        hideLoadingModal(context: context);
        showErrorModal(context: context);
      });
    }
  }

  @override
  void dispose() {
    chooseUserTypeScreenProvider.removeListener(_providerListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.fromLTRB(15, 60, 15, 0),
        children: [
          SvgPicture.asset(AppSvg.bannerApp, width: 240),

          SizedBox(height: 20),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 45.0),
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
            padding: EdgeInsets.only(top: 25, bottom: 8),
            child: Text(
              l10n.chooseUserTypeChooseIdentificationUserType,
              textAlign: TextAlign.start,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
          ),

          for (var userType in chooseUserTypeScreenProvider.userTypes) ...{
            InkWell(
              onTap: () async {
                final result = await chooseUserTypeScreenProvider
                    .updateMyUserType(userType.value);
                if (result) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => MainScreen()),
                    (Route<dynamic> route) => false,
                  );
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colorScheme.primary, width: 2),
                ),
                padding: EdgeInsets.all(15),
                child: Row(
                  children: [
                    Expanded(
                      child: Image.asset(
                        userType.imageUrl,
                        fit: BoxFit.fitWidth,
                        height: 160,
                      ),
                    ),

                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: 8.0),
                        child: Container(
                          padding: EdgeInsets.only(
                            left: 8,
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
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                userType.type,
                                textAlign: TextAlign.start,
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                ),
                              ),

                              Text(
                                userType.description,
                                textAlign: TextAlign.start,
                                style: textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),
          },

          SizedBox(height: 20),

          Text(
            l10n.chooseUserTypeIfYouHaveAnyProblem,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey,
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(top: 100.0),
            child: PrivacyPolicyWidget(),
          ),
        ],
      ),
    );
  }
}
