import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/enums/item_horizontal_type_enum.dart';
import 'package:v3_climatica_app/core/providers/user_provider.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/farm/farm_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_crop/library_crop_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock/library_livestock_screen.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/profile/widgets/profile_farms_grid_widget.dart';
import 'package:v3_climatica_app/presentation/profile/widgets/profile_header_card_widgets.dart';
import 'package:v3_climatica_app/presentation/profile/widgets/profile_section_header_widget.dart';
import 'package:v3_climatica_app/presentation/profile/widgets/profile_settings_list_widget.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/list_horizontal_widget.dart';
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
              // PARCELAS
              SliverToBoxAdapter(
                child: ProfileSectionHeader(
                  title: 'Mis parcelas',
                  count: mainProvider.farms.length,
                  actionText: 'Agregar nuevo',
                  onAction: () {
                    _goToFarmScreen(context);
                  },
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingBody,
                ),
                sliver: ProfileFarmsGrid(farms: mainProvider.farms),
              ),

              // CULTIVOS
              SliverToBoxAdapter(
                child: ProfileSectionHeader(
                  title: 'Mis cultivos',
                  count: crops.length,
                  actionText: 'Agregar nuevo',
                  onAction: () {
                    // TODO: navegar a crear cultivo
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: crops.isEmpty
                    ? Center(
                        child: Text(
                          'Aún no tienes cultivos',
                          style: AppTextStyles.bodyMedium(),
                        ),
                      )
                    : ListHorizontalWidget(
                        items: crops,
                        itemSize: 72,
                        padding: 16,
                        onTap: (item) => _onHorizontalItemTap(context, item),
                      ),
              ),

              // GANADO
              SliverToBoxAdapter(
                child: ProfileSectionHeader(
                  title: 'Mi ganado',
                  count: livestock.length,
                  actionText: 'Agregar nuevo',
                  onAction: () {},
                ),
              ),
              SliverToBoxAdapter(
                child: livestock.isEmpty
                    ? Center(
                        child: Text(
                          'Aún no tienes ganado',
                          style: AppTextStyles.bodyMedium(),
                        ),
                      )
                    : ListHorizontalWidget(
                        items: livestock,
                        itemSize: 72,
                        padding: 16,
                        onTap: (item) => _onHorizontalItemTap(context, item),
                      ),
              ),

              // PASTOS
              SliverToBoxAdapter(
                child: ProfileSectionHeader(
                  title: 'Mis pastos y forrajes',
                  count: pastures.length,
                  actionText: 'Agregar nuevo',
                  onAction: () {},
                ),
              ),
              SliverToBoxAdapter(
                child: pastures.isEmpty
                    ? Center(
                        child: Text(
                          'Aún no tienes pastos',
                          style: AppTextStyles.bodyMedium(),
                        ),
                      )
                    : ListHorizontalWidget(
                        items: pastures,
                        itemSize: 72,
                        padding: 16,
                        onTap: (item) => _onHorizontalItemTap(context, item),
                      ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
              // OPCIONES
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.paddingBody,
                  ),
                  child: ProfileSettingsList(
                    onNotifications: () {},
                    onPrivacy: () {},
                    onTerms: () {},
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
      //send screen pasture
      return;
    }
  }

  Future<void> _goToFarmScreen(BuildContext context) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const FarmScreen()));
    await locator<AppBootstrapper>().refreshMainData();
  }
}
