import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:share_plus/share_plus.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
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

  @override
  void initState() {
    super.initState();
    provider = locator<ProfileProvider>();
    provider.addListener(_providerListener);
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;

    if (provider.status == ProfileState.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.status == ProfileState.error) {
      return Center(child: Text(l10n.unexpectedErrorOccurredTryAgainLater));
    }

    final currentUser = provider.currentUser;
    final phoneNumber = provider.phoneNumber;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.cardColor,
            backgroundImage:
                (currentUser?.profileImageUrl != null &&
                    currentUser!.profileImageUrl!.startsWith('http')
                ? CachedNetworkImageProvider(currentUser.profileImageUrl!)
                : null),
            child: currentUser?.profileImageUrl == null
                ? const Icon(Icons.person, color: AppColors.gray, size: 70)
                : null,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              currentUser?.firstName == '' && currentUser?.lastName == ''
                  ? l10n.profileUserNameLabelPlaceholder
                  : '${currentUser?.firstName ?? ''} ${currentUser?.lastName ?? ''}',
              style: textTheme.titleLarge?.copyWith(color: AppColors.primary),
            ),
          ),
          const Divider(
            indent: 100,
            endIndent: 100,
            color: AppColors.lightGray,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(
                Icons.local_phone_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 5),
              Text(
                phoneNumber,
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ManageUserInfoScreen()),
              );

              if (result == true) {
                provider.loadInitialData();
              }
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
              onPressed: () async {
                await dotenv.load(fileName: ".env");
                final googlePlayUrl = dotenv.env['GOOGLE_PLAY_URL'] ?? '';
                await SharePlus.instance.share(
                  ShareParams(uri: Uri.parse(googlePlayUrl)),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.cardColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
              child: Row(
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
                  const SizedBox(width: 5),
                  const Icon(Icons.send, color: AppColors.primary),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
