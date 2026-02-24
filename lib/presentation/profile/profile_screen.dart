import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/enums/item_horizontal_type_enum.dart';
import 'package:v3_climatica_app/core/providers/user_provider.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/farm/farm_screen.dart';
import 'package:v3_climatica_app/presentation/interest/interest_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_crop/library_crop_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock/library_livestock_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_pasture/library_pasture_screen.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/notification_settings/notification_settings_screen.dart';
import 'package:v3_climatica_app/presentation/privacy_policy/privacy_policy_screen.dart';
import 'package:v3_climatica_app/presentation/profile/widgets/profile_farms_grid_widget.dart';
import 'package:v3_climatica_app/presentation/profile/widgets/profile_header_card_widgets.dart';
import 'package:v3_climatica_app/presentation/profile/widgets/profile_section_header_widget.dart';
import 'package:v3_climatica_app/presentation/profile/widgets/profile_settings_list_widget.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/list_horizontal_widget.dart';
import 'package:v3_climatica_app/presentation/term_and_condition/term_and_condition_screen.dart';
import 'package:v3_climatica_app/presentation/update-user-phone-number/update_user_phone_number_screen.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final userProvider = locator<UserProvider>();
  final mainProvider = locator<MainProvider>();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AnimatedBuilder(
      animation: Listenable.merge([userProvider, mainProvider]),
      builder: (_, __) {
        final crops = _cropItems(mainProvider);
        final livestock = _livestockItems(mainProvider);
        final pastures = _pastureItems(mainProvider);

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.paddingBody,
                  ),
                  child: ProfileHeaderCard(userProvider: userProvider),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),

              // farm
              SliverToBoxAdapter(
                child: ProfileSectionHeader(
                  title: l10n.profileScreenSectionFarms,
                  count: mainProvider.farms.length,
                  actionText: l10n.profileScreenActionAddNew,
                  onAction: () => _goToFarmScreen(context),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingBody,
                ),
                sliver: ProfileFarmsGrid(farms: mainProvider.farms),
              ),

              // crops
              SliverToBoxAdapter(
                child: ProfileSectionHeader(
                  title: l10n.profileScreenSectionCrops,
                  count: crops.length,
                  actionText: l10n.profileScreenActionAddNew,
                  onAction: () {
                    _goToInterestScreen(
                      context: context,
                      tab: InterestTab.crops,
                    );
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: crops.isEmpty
                    ? Center(
                        child: Text(
                          l10n.profileScreenEmptyCrops,
                          style: AppTextStyles.bodyMedium(),
                        ),
                      )
                    : ListHorizontalWidget(
                        items: crops,
                        onTap: (item) => _onHorizontalItemTap(context, item),
                      ),
              ),

              // Livestock
              SliverToBoxAdapter(
                child: ProfileSectionHeader(
                  title: l10n.profileScreenSectionLivestock,
                  count: livestock.length,
                  actionText: l10n.profileScreenActionAddNew,
                  onAction: () {
                    _goToInterestScreen(
                      context: context,
                      tab: InterestTab.livestock,
                    );
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: livestock.isEmpty
                    ? Center(
                        child: Text(
                          l10n.profileScreenEmptyLivestock,
                          style: AppTextStyles.bodyMedium(),
                        ),
                      )
                    : ListHorizontalWidget(
                        items: livestock,
                        onTap: (item) => _onHorizontalItemTap(context, item),
                      ),
              ),

              // Pasture
              SliverToBoxAdapter(
                child: ProfileSectionHeader(
                  title: l10n.profileScreenSectionPastures,
                  count: pastures.length,
                  actionText: l10n.profileScreenActionAddNew,
                  onAction: () {
                    _goToInterestScreen(
                      context: context,
                      tab: InterestTab.pastures,
                    );
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: pastures.isEmpty
                    ? Center(
                        child: Text(
                          l10n.profileScreenEmptyPastures,
                          style: AppTextStyles.bodyMedium(),
                        ),
                      )
                    : ListHorizontalWidget(
                        items: pastures,
                        onTap: (item) => _onHorizontalItemTap(context, item),
                      ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),

              // Settings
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
                          builder: (_) => const UpdateUserPhoneNumberScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
            ],
          ),
        );
      },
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
    final updated = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => FarmScreen()));

    if (updated != null) {
      await locator<AppBootstrapper>().refreshMainData();
    }
  }

  Future<void> _goToInterestScreen({
    required BuildContext context,
    required InterestTab tab,
  }) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            InterestScreen(flow: InterestFlow.editProfile, initialTab: tab),
      ),
    );

    if (updated == true) {
      await locator<AppBootstrapper>().refreshMainData();
    }
  }
}
