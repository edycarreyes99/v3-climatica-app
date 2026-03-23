import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:share_plus/share_plus.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/providers/achievement_provider.dart';
import 'package:v3_climatica_app/core/providers/user_provider.dart';
import 'package:v3_climatica_app/domain/enum/event_enum.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/user/update_user_info_screen.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class ProfileHeaderCard extends StatelessWidget {
  final UserProvider userProvider;
  final AchievementProvider achievementProvider;

  const ProfileHeaderCard({
    super.key,
    required this.userProvider,
    required this.achievementProvider,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final user = userProvider.currentUser;

    final fullName = '${user?.firstName ?? ''} ${user?.lastName ?? ''}'.trim();
    final imageUrl = user?.profileImageUrl;
    final hasImage = imageUrl != null && imageUrl.startsWith('http');

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(AppDimens.radius),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 44,
            backgroundColor: Colors.white,
            backgroundImage: hasImage
                ? CachedNetworkImageProvider(imageUrl)
                : null,
            child: !hasImage
                ? const Icon(Icons.person, color: AppColors.gray, size: 44)
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),

          Text(
            fullName.isEmpty
                ? l10n.profileScreenHeaderNamePlaceholder
                : fullName,
            style: AppTextStyles.titleLarge(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xxs),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.local_phone_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Text(user?.phoneNumber ?? '-', style: AppTextStyles.bodyMedium()),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const UpdateUserInfoScreen(),
                    ),
                  );
                  if (result == true) {
                    await userProvider.refresh();
                    await locator<AppBootstrapper>().refreshAchievement();
                  }
                },
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.profileScreenHeaderEditUserButton),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 12,
                  ),
                ),
              ),

              ElevatedButton.icon(
                onPressed: () async {
                  await dotenv.load(fileName: ".env");
                  final url = dotenv.env['GOOGLE_PLAY_URL'] ?? '';
                  if (url.isEmpty) return;

                  achievementProvider.registerEvent(EventEnum.sharedApp);
                  await SharePlus.instance.share(
                    ShareParams(uri: Uri.parse(url)),
                  );
                },
                icon: const Icon(Icons.share_outlined),
                label: Text(l10n.profileScreenHeaderShareAppButton),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
