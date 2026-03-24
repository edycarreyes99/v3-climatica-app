import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/enums/item_horizontal_type_enum.dart';
import 'package:v3_climatica_app/core/providers/achievement_provider.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/core/providers/user_provider.dart';
import 'package:v3_climatica_app/domain/enum/achievement_source_enum.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/farm_form/farm_form_screen.dart';
import 'package:v3_climatica_app/presentation/interest/interest_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_crop/library_crop_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock/library_livestock_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_pasture/library_pasture_screen.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/notification_settings/notification_settings_screen.dart';
import 'package:v3_climatica_app/presentation/privacy_policy/privacy_policy_screen.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/achievement_screen.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/screens/achievement_modal_route.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/widgets/achievement_horizontal_list_widget.dart';
import 'package:v3_climatica_app/presentation/profile/widgets/profile_farms_grid_widget.dart';
import 'package:v3_climatica_app/presentation/profile/widgets/profile_header_card_widgets.dart';
import 'package:v3_climatica_app/presentation/profile/widgets/profile_section_header_widget.dart';
import 'package:v3_climatica_app/presentation/profile/widgets/profile_settings_list_widget.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/list_horizontal_widget.dart';
import 'package:v3_climatica_app/presentation/term_and_condition/term_and_condition_screen.dart';
import 'package:v3_climatica_app/presentation/user-update-phone-number/user_update_phone_number_screen.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with AutomaticKeepAliveClientMixin {
  final userProvider = locator<UserProvider>();
  final mainProvider = locator<MainProvider>();
  final farmProvider = locator<FarmProvider>();
  final achievementProvider = locator<AchievementProvider>();

  final ScrollController _scrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final l10n = AppLocalizations.of(context)!;

    return CustomScrollView(
      key: const PageStorageKey<String>('profile_scroll'),
      controller: _scrollController,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.paddingBody,
            ),
            child: AnimatedBuilder(
              animation: userProvider,
              builder: (_, __) {
                return ProfileHeaderCard(
                  userProvider: userProvider,
                  achievementProvider: achievementProvider,
                );
              },
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),

        // Achievements
        AnimatedBuilder(
          animation: achievementProvider,
          builder: (_, __) {
            final achievements = achievementProvider.userAchievements.map((c) {
              return ItemHorizontalModel(
                id: c.achievementId,
                name: c.name,
                imageUrl: c.iconUrl,
                typeId: 0,
              );
            }).toList();

            return SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProfileSectionHeader(
                    title: l10n.profileScreenSectionAchievements,
                    count: achievementProvider.userAchievements.length,
                    actionText: l10n.profileScreenActionSeeAchievements,
                    onAction: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AchievementScreen(),
                        ),
                      );
                    },
                  ),
                  achievements.isEmpty
                      ? Center(
                          child: Text(
                            l10n.profileScreenEmptyAchievements,
                            style: AppTextStyles.bodyMedium(),
                          ),
                        )
                      : AchievementHorizontalListWidget(
                          items: achievements,
                          onTap: (item) {
                            Navigator.of(context).push(
                              AchievementModalRoute(
                                achievementId: item.id!,
                                source: AchievementSourceEnum.profile,
                              ),
                            );
                          },
                        ),
                ],
              ),
            );
          },
        ),

        // FARMS
        SliverToBoxAdapter(
          child: AnimatedBuilder(
            animation: farmProvider,
            builder: (_, __) {
              return ProfileSectionHeader(
                title: l10n.profileScreenSectionFarms,
                count: farmProvider.farms.length,
                actionText: l10n.profileScreenActionAddNew,
                onAction: () => _goToFarmScreen(context),
              );
            },
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingBody,
          ),
          sliver: AnimatedBuilder(
            animation: farmProvider,
            builder: (_, __) {
              return ProfileFarmsGrid(farms: farmProvider.farms);
            },
          ),
        ),

        // CROPS
        SliverToBoxAdapter(
          child: AnimatedBuilder(
            animation: mainProvider,
            builder: (_, __) {
              final crops = _cropItems(mainProvider);
              return ProfileSectionHeader(
                title: l10n.profileScreenSectionCrops,
                count: crops.length,
                actionText: l10n.profileScreenActionAddNew,
                onAction: () {
                  _goToInterestScreen(context: context, tab: InterestTab.crops);
                },
              );
            },
          ),
        ),
        SliverToBoxAdapter(
          child: AnimatedBuilder(
            animation: mainProvider,
            builder: (_, __) {
              final crops = _cropItems(mainProvider);
              return crops.isEmpty
                  ? Center(
                      child: Text(
                        l10n.profileScreenEmptyCrops,
                        style: AppTextStyles.bodyMedium(),
                      ),
                    )
                  : ListHorizontalWidget(
                      items: crops,
                      onTap: (item) => _onHorizontalItemTap(context, item),
                    );
            },
          ),
        ),

        // LIVESTOCK
        SliverToBoxAdapter(
          child: AnimatedBuilder(
            animation: mainProvider,
            builder: (_, __) {
              final livestock = _livestockItems(mainProvider);
              return ProfileSectionHeader(
                title: l10n.profileScreenSectionLivestock,
                count: livestock.length,
                actionText: l10n.profileScreenActionAddNew,
                onAction: () {
                  _goToInterestScreen(
                    context: context,
                    tab: InterestTab.livestock,
                  );
                },
              );
            },
          ),
        ),
        SliverToBoxAdapter(
          child: AnimatedBuilder(
            animation: mainProvider,
            builder: (_, __) {
              final livestock = _livestockItems(mainProvider);
              return livestock.isEmpty
                  ? Center(
                      child: Text(
                        l10n.profileScreenEmptyLivestock,
                        style: AppTextStyles.bodyMedium(),
                      ),
                    )
                  : ListHorizontalWidget(
                      items: livestock,
                      onTap: (item) => _onHorizontalItemTap(context, item),
                    );
            },
          ),
        ),

        // PASTURE
        SliverToBoxAdapter(
          child: AnimatedBuilder(
            animation: mainProvider,
            builder: (_, __) {
              final pastures = _pastureItems(mainProvider);
              return ProfileSectionHeader(
                title: l10n.profileScreenSectionPastures,
                count: pastures.length,
                actionText: l10n.profileScreenActionAddNew,
                onAction: () {
                  _goToInterestScreen(
                    context: context,
                    tab: InterestTab.pastures,
                  );
                },
              );
            },
          ),
        ),
        SliverToBoxAdapter(
          child: AnimatedBuilder(
            animation: mainProvider,
            builder: (_, __) {
              final pastures = _pastureItems(mainProvider);
              return pastures.isEmpty
                  ? Center(
                      child: Text(
                        l10n.profileScreenEmptyPastures,
                        style: AppTextStyles.bodyMedium(),
                      ),
                    )
                  : ListHorizontalWidget(
                      items: pastures,
                      onTap: (item) => _onHorizontalItemTap(context, item),
                    );
            },
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),

        // SETTINGS
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.paddingBody,
            ),
            child: ProfileSettingsList(
              onNotifications: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const NotificationSettingsScreen(),
                  ),
                );
              },
              onPrivacy: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PrivacyPolicyScreen(),
                  ),
                );
              },
              onTerms: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const TermAndConditionScreen(),
                  ),
                );
              },
              onUpdatePhone: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const UserUpdatePhoneNumberScreen(),
                  ),
                );
              },
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
      ],
    );
  }

  List<ItemHorizontalModel> _cropItems(MainProvider mainProvider) {
    return mainProvider.userCrop.map((c) {
      return ItemHorizontalModel(
        id: c.cropId,
        name: c.name,
        imageUrl: c.iconUrl,
        typeId: ItemHorizontalTypeEnum.crop.value,
      );
    }).toList();
  }

  List<ItemHorizontalModel> _livestockItems(MainProvider mainProvider) {
    return mainProvider.userLivestock.map((l) {
      return ItemHorizontalModel(
        id: l.livestockId,
        name: l.name,
        imageUrl: l.iconUrl ?? '',
        typeId: ItemHorizontalTypeEnum.livestock.value,
      );
    }).toList();
  }

  List<ItemHorizontalModel> _pastureItems(MainProvider mainProvider) {
    return mainProvider.userPasture.map((p) {
      return ItemHorizontalModel(
        id: p.pastureId,
        name: p.name,
        imageUrl: p.iconUrl,
        typeId: ItemHorizontalTypeEnum.pasture.value,
      );
    }).toList();
  }

  void _onHorizontalItemTap(BuildContext context, ItemHorizontalModel item) {
    if (item.id == null) return;

    if (item.typeId == ItemHorizontalTypeEnum.crop.value) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => LibraryCropScreen(cropId: item.id!)),
      );
      return;
    }

    if (item.typeId == ItemHorizontalTypeEnum.livestock.value) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => LibraryLivestockScreen(livestockId: item.id!),
        ),
      );
      return;
    }

    if (item.typeId == ItemHorizontalTypeEnum.pasture.value) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => LibraryPastureScreen(pastureId: item.id!),
        ),
      );
      return;
    }
  }

  Future<void> _goToFarmScreen(BuildContext context) async {
    final currentOffset = _scrollController.hasClients
        ? _scrollController.offset
        : 0.0;

    final updated = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => FarmFormScreen()));

    if (updated == true) {
      await farmProvider.reloadFarms();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scrollController.hasClients) return;

        final maxScrollExtent = _scrollController.position.maxScrollExtent;
        final safeOffset = currentOffset.clamp(0.0, maxScrollExtent);

        _scrollController.jumpTo(safeOffset);
      });
    }
  }

  Future<void> _goToInterestScreen({
    required BuildContext context,
    required InterestTab tab,
  }) async {
    final currentOffset = _scrollController.hasClients
        ? _scrollController.offset
        : 0.0;

    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            InterestScreen(flow: InterestFlow.editProfile, initialTab: tab),
      ),
    );

    if (updated == true) {
      await locator<AppBootstrapper>().refreshMainData();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scrollController.hasClients) return;

        final maxScrollExtent = _scrollController.position.maxScrollExtent;
        final safeOffset = currentOffset.clamp(0.0, maxScrollExtent);

        _scrollController.jumpTo(safeOffset);
      });
    }
  }
}
