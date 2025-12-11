import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/main/main_screen.dart';
import 'package:v3_climatica_app/presentation/profile/profile_provider.dart';
import 'package:v3_climatica_app/presentation/user/update_user_info_screen.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';

class UserInformation extends StatefulWidget {
  const UserInformation({super.key});

  @override
  State<UserInformation> createState() => _UserInformationState();
}

class _UserInformationState extends State<UserInformation> {
  late final ProfileProvider provider;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    provider = locator<ProfileProvider>();
    provider.addListener(_providerListener);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        await provider.loadInitialData(context);
        if (mounted) setState(() {});
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
    }
  }

  void _providerListener() {}

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 30),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.cardColor,
            child: Icon(Icons.person, color: AppColors.gray, size: 70),
          ),

          Padding(
            padding: EdgeInsets.only(top: 8.0),
            child: Text(
              provider.currentUser?.firstName == '' &&
                      provider.currentUser?.lastName == ''
                  ? l10n.profileUserNameLabelPlaceholder
                  : '${provider.currentUser?.firstName ?? ''} ${provider.currentUser?.lastName ?? ''}',
              style: textTheme.titleLarge?.copyWith(color: AppColors.primary),
            ),
          ),

          Divider(indent: 100, endIndent: 100, color: AppColors.lightGray),

          Row(
            spacing: 5,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.local_phone_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              Text(
                provider.phoneNumber,
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ],
          ),

          TextButton(
            onPressed: () async {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ManageUserInfoScreen()),
              );
            },
            child: Text(
              l10n.profileEditUserInfoBtnText,
              style: textTheme.titleMedium?.copyWith(
                color: AppColors.orange,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.orange,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          SizedBox(
            width: 220,
            child: FilledButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const MainScreen()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.cardColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadiusGeometry.circular(50),
                ),
              ),
              child: Row(
                spacing: 5,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    l10n.profileShareAppBtnText,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Icon(Icons.send, color: AppColors.primary),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
