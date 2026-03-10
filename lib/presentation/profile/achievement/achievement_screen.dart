import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/providers/achievement_provider.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/domain/models/achievement_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/screens/achievement_modal_route.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class AchievementScreen extends StatefulWidget {
  const AchievementScreen({super.key});

  @override
  State<AchievementScreen> createState() => _AchievementScreenState();
}

class _AchievementScreenState extends State<AchievementScreen> {
  late final AchievementProvider achievementProvider;

  @override
  void initState() {
    super.initState();
    achievementProvider = locator<AchievementProvider>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      achievementProvider.reloadAchievements();
    });
  }

  bool _isUnlocked(AchievementModel achievement) {
    return achievementProvider.userAchievements.any(
      (item) => item.achievementId == achievement.achievementId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppPageWidget(
      showAppBar: true,
      appBarTitle: l10n.achievementScreenTitle,
      scroll: true,
      child: AnimatedBuilder(
        animation: achievementProvider,
        builder: (_, __) {
          if (achievementProvider.isLoading &&
              achievementProvider.achievements.isEmpty) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final achievements = achievementProvider.achievements;
          final unlockedCount = achievementProvider.userAchievements.length;

          if (achievements.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(AppDimens.paddingBody),
              child: Center(
                child: Text(
                  l10n.profileScreenEmptyCrops,
                  style: AppTextStyles.bodyMedium(),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingBody,
                ),
                child: Column(
                  children: [
                    Text(
                      'Estás en el top 10% de productores en Guatemala',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium(),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '+$unlockedCount logros desbloqueados',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ListView.separated(
                itemCount: achievements.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingBody,
                ),
                separatorBuilder: (_, __) => const SizedBox(height: 24),
                itemBuilder: (_, index) {
                  final achievement = achievements[index];
                  final isUnlocked = _isUnlocked(achievement);

                  return AchievementItemWidget(
                    achievement: achievement,
                    isUnlocked: isUnlocked,
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          );
        },
      ),
    );
  }
}

class AchievementItemWidget extends StatelessWidget {
  const AchievementItemWidget({
    super.key,
    required this.achievement,
    required this.isUnlocked,
  });

  final AchievementModel achievement;
  final bool isUnlocked;

  void _openAchievementModal(BuildContext context) {
    Navigator.of(
      context,
    ).push(AchievementModalRoute(achievementId: achievement.achievementId));
  }

  @override
  Widget build(BuildContext context) {
    final titleColor = isUnlocked ? AppColors.lightGray : AppColors.text;

    return InkWell(
      onTap: () => _openAchievementModal(context),
      borderRadius: BorderRadius.circular(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _AchievementStatusIcon(isUnlocked: isUnlocked),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          achievement.name,
                          style: AppTextStyles.bodyMedium().copyWith(
                            color: titleColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    achievement.description,
                    style: AppTextStyles.bodyMedium().copyWith(
                      color: titleColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          SizedBox(
            width: 92,
            height: 92,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: isUnlocked
                  ? ColorFiltered(
                      colorFilter: const ColorFilter.matrix(<double>[
                        0.2126, 0.7152, 0.0722, 0, 0,
                        0.2126, 0.7152, 0.0722, 0, 0,
                        0.2126, 0.7152, 0.0722, 0, 0,
                        0,      0,      0,      1, 0,
                      ]),
                      child: Opacity(
                        opacity: 0.55,
                        child: CachedImageWidget(
                          path: achievement.iconUrl.isNotEmpty
                              ? achievement.iconUrl
                              : AppIcons.achievements,
                          fit: BoxFit.contain,
                        ),
                      ),
                    )
                  : CachedImageWidget(
                      path: achievement.iconUrl.isNotEmpty
                          ? achievement.iconUrl
                          : AppIcons.achievements,
                      fit: BoxFit.contain,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AchievementStatusIcon extends StatelessWidget {
  const _AchievementStatusIcon({required this.isUnlocked});

  final bool isUnlocked;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isUnlocked ? const Color(0xFF9E9E9E) : const Color(0xFF57B947),
      ),
      alignment: Alignment.center,
      child: SvgPicture.asset(
        AppSvg.trophy,
        width: 16,
        height: 16,
        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
      ),
    );
  }
}
