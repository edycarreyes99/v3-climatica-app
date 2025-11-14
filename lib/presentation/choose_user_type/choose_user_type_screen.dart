import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/choose_user_type/choose_user_type_provider.dart';
import 'package:v3_climatica_app/presentation/main_screen.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';

class ChooseUserTypeScreen extends StatefulWidget {
  const ChooseUserTypeScreen({super.key});

  @override
  State<ChooseUserTypeScreen> createState() => _ChooseUserTypeScreenState();
}

class _ChooseUserTypeScreenState extends State<ChooseUserTypeScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final provider = ChooseUserTypeProvider(l10n: l10n, context: context);

    return ChangeNotifierProvider(
      create: (_) => ChooseUserTypeProvider(l10n: l10n, context: context),
      builder: (context, _) {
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
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ),

              for (var userType in provider.userTypes) ...{
                InkWell(
                  onTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => MainScreen()),
                      (Route<dynamic> route) => false,
                    );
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
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
              ),

              SizedBox(height: 20),

              TextButton(
                onPressed: () {
                  SystemNavigator.pop();
                },
                child: Text(
                  l10n.back,
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                    color: Colors.orange,
                  ),
                ),
              ),

              SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.normal,
                      color: AppColors.muted,
                    ),
                    children: [
                      TextSpan(text: l10n.chooseUserTypePrivacyPolicy),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
