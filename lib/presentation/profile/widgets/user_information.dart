import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:share_plus/share_plus.dart';
import 'package:v3_climatica_app/core/providers/user_provider.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/profile/profile_provider.dart';
import 'package:v3_climatica_app/presentation/user/update_user_info_screen.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class UserInformation extends StatefulWidget {
  const UserInformation({super.key});

  @override
  State<UserInformation> createState() => _UserInformationState();
}

class _UserInformationState extends State<UserInformation> {
  late final ProfileProvider provider;
  late final UserProvider userProvider;

  @override
  void initState() {
    super.initState();
    provider = locator<ProfileProvider>();
    userProvider = locator<UserProvider>();
    provider.addListener(_providerListener);
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (provider.status == ProfileState.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.status == ProfileState.error) {
      return Center(child: Text(l10n.unexpectedErrorOccurredTryAgainLater));
    }

    return AnimatedBuilder(
      animation: userProvider,
      builder: (_, __) {
        final currentUser = userProvider.currentUser;

        final fullName =
            '${currentUser?.firstName ?? ''} ${currentUser?.lastName ?? ''}'
                .trim();

        final hasName = fullName.isNotEmpty;
        final hasImage =
            (currentUser?.profileImageUrl != null &&
            currentUser!.profileImageUrl!.startsWith('http'));

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 30),
          child: Column(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: AppColors.cardColor,
                backgroundImage: hasImage
                    ? CachedNetworkImageProvider(currentUser.profileImageUrl!)
                    : null,
                child: !hasImage
                    ? const Icon(Icons.person, color: AppColors.gray, size: 70)
                    : null,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  hasName ? fullName : l10n.profileUserNameLabelPlaceholder,
                  style: AppTextStyles.bodyMedium(),
                  textAlign: TextAlign.center,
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
                    currentUser?.phoneNumber ?? '-',
                    style: AppTextStyles.bodyMedium(),
                  ),
                ],
              ),
              TextButton(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const UpdateUserInfoScreen(),
                    ),
                  );

                  if (result == true) {
                    await userProvider.refresh();
                  }
                },
                child: Text(
                  l10n.profileEditUserInfoBtnText,
                  style: AppTextStyles.bodyMedium(color: AppColors.orange)
                      .copyWith(
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.orange,
                      ),
                ),
              ),
              SizedBox(
                width: 220,
                child: FilledButton(
                  onPressed: () async {
                    await dotenv.load(fileName: ".env");
                    final googlePlayUrl = dotenv.env['GOOGLE_PLAY_URL'] ?? '';
                    if (googlePlayUrl.isEmpty) return;

                    await SharePlus.instance.share(
                      ShareParams(uri: Uri.parse(googlePlayUrl)),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.cardColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimens.radius),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        l10n.profileShareAppBtnText,
                        style: AppTextStyles.bodyMedium(),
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
      },
    );
  }
}
