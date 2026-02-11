import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/library_livestock_parasite_section_enum.dart';
import 'package:v3_climatica_app/core/providers/favorite_provider.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_control_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock_parasite/library_livestock_parasite_provider.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/library/widgets/library_image_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/filled_card_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class LibraryLivestockParasiteScreen extends StatefulWidget {
  final int parasiteLivestockId;

  const LibraryLivestockParasiteScreen({
    super.key,
    required this.parasiteLivestockId,
  });

  @override
  State<LibraryLivestockParasiteScreen> createState() =>
      _LibraryLivestockParasiteScreenState();
}

class _LibraryLivestockParasiteScreenState
    extends State<LibraryLivestockParasiteScreen>
    with SingleTickerProviderStateMixin {
  late final LibraryLivestockParasiteProvider provider;
  late final LibraryProvider libraryProvider;
  late final FavoriteProvider favoriteProvider;
  late final TabController _tabController;

  @override
  void initState() {
    provider = locator<LibraryLivestockParasiteProvider>();
    libraryProvider = locator<LibraryProvider>();
    favoriteProvider = locator<FavoriteProvider>();

    provider.addListener(_providerListener);
    libraryProvider.addListener(_providerListener);
    favoriteProvider.addListener(_providerListener);

    provider.parasiteLivestockId = widget.parasiteLivestockId;

    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await provider.fetchInitialData();
      if (mounted) setState(() {});
    });

    super.initState();
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    libraryProvider.removeListener(_providerListener);
    favoriteProvider.removeListener(_providerListener);

    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();

    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      final l10n = AppLocalizations.of(context)!;
      _updateConfiguration(l10n);
    }
  }

  void _providerListener() async {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;
    final status = provider.status;

    setState(() {});

    if (status == LibraryParasiteLivestockStateEnum.error) {
      notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
    }
  }

  void _updateConfiguration(AppLocalizations l10n) {
    if (_tabController.index ==
        LibraryLivestockParasiteSectionEnum.damageType.value) {
      provider.selectedSection =
          LibraryLivestockParasiteSectionEnum.damageType.value;
    } else if (_tabController.index ==
        LibraryLivestockParasiteSectionEnum.controlMeasures.value) {
      provider.selectedSection =
          LibraryLivestockParasiteSectionEnum.controlMeasures.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final String appBarTitle =
        provider.status == LibraryParasiteLivestockStateEnum.loading
        ? ''
        : provider.selectedParasiteLivestock?.name ?? '';

    return AppPageWidget(
      padding: EdgeInsets.zero,
      scroll: false,
      appBarTitle: appBarTitle,
      child:
          provider.status ==
              LibraryParasiteLivestockStateEnum.loadingInitialData
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppDimens.paddingBody,
                  ),
                  child: TabGroupWidget<int>(
                    showLabel: false,
                    scrollable: false,
                    initialSelectedValue: _tabController.index, 
                    onSelectionChange: (value) {
                      _tabController.animateTo(value);
                      provider.selectedSection = value;
                      setState(() {});
                    },
                    children: [
                      TabGroupButtonWidget<int>(
                        label: l10n
                            .libraryParasiteLivestockDamageTypeSectionTabLabel,
                        value: LibraryLivestockParasiteSectionEnum
                            .damageType
                            .value,
                      ),
                      TabGroupButtonWidget<int>(
                        label: l10n
                            .libraryParasiteLivestockControlMeasureSectionTabLabel,
                        value: LibraryLivestockParasiteSectionEnum
                            .controlMeasures
                            .value,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppSpacing.xxs),
                Expanded(
                  child: ListView(
                    children: [
                      LibraryImageWidget(
                        items: provider.buildParasiteLivestockImages(),
                        actionText: '',
                        isFavorite: provider.getIsParasiteLivestockFavorite(),
                        onFavoriteTap: (id) async {
                          await favoriteProvider
                              .toggleUserParasiteLivestockFavorite(
                                provider.parasiteLivestockId,
                              );
                        },
                      ),
                      SizedBox(height: AppSpacing.sm),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppDimens.paddingBody,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${provider.parasiteLivestockName} (${provider.selectedParasiteLivestock?.scientificallyName ?? ''})',
                              style: AppTextStyles.bodyLargeBold(),
                            ),
                            SizedBox(height: AppSpacing.xxs),
                            Text(
                              '${l10n.libraryParasiteLivestockClassificationLabel} ${provider.getParasiteLivestockClassificationName()}',
                              style: AppTextStyles.bodyMedium(),
                            ),
                            Text(
                              '${l10n.libraryParasiteLivestockScientificallyNameLabel} ${provider.selectedParasiteLivestock?.scientificallyName ?? ''}',
                              style: AppTextStyles.bodyMedium(),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: AppSpacing.sm),
                      const Divider(),
                      SizedBox(height: AppSpacing.sm),
                      Padding(
                        padding: EdgeInsets.only(
                          left: AppDimens.paddingBody,
                          right: AppDimens.paddingBody,
                          bottom: AppDimens.paddingBody,
                        ),
                        child: _buildLibraryParasiteLivestockSection(l10n),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildLibraryParasiteLivestockSection(AppLocalizations l10n) {
    if (_tabController.index ==
        LibraryLivestockParasiteSectionEnum.damageType.value) {
      final damages = [...provider.parasiteLivestockDamages]
        ..sort((a, b) => a.position.compareTo(b.position));

      return FilledCardWidget(
        child: ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: damages.length,
          itemBuilder: (context, index) {
            final livestockDamage = damages[index];
            return ListTile(
              minLeadingWidth: 25,
              titleAlignment: ListTileTitleAlignment.center,
              horizontalTitleGap: 10,
              contentPadding: EdgeInsets.zero,
              minTileHeight: 0,
              leading: SizedBox(
                width: 25,
                child: Text(
                  '${livestockDamage.position}. ',
                  textAlign: TextAlign.end,
                  style: AppTextStyles.listMedium(color: AppColors.orange),
                ),
              ),
              title: Text(
                livestockDamage.description,
                style: AppTextStyles.bodyMedium(),
              ),
            );
          },
        ),
      );
    } else if (_tabController.index ==
        LibraryLivestockParasiteSectionEnum.controlMeasures.value) {
      return Column(
        spacing: AppSpacing.md,
        children: libraryProvider.parasiteLivestockControlTypes.map((pLC) {
          final List<ParasiteLivestockControlModel>
          parasiteLivestockControlByControlType = provider
              .parasiteLivestockControls
              .where(
                (lC) =>
                    lC.parasiteLivestockControlTypeId ==
                    pLC.parasiteLivestockControlTypeId,
              )
              .toList();

          final controls = [...parasiteLivestockControlByControlType]
            ..sort((a, b) => a.position.compareTo(b.position));

          if (controls.isEmpty) return const SizedBox.shrink();

          return FilledCardWidget(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pLC.name, style: AppTextStyles.bodyMediumBold()),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controls.length,
                  itemBuilder: (context, index) {
                    final parasiteLivestockControl = controls[index];
                    return ListTile(
                      minLeadingWidth: 25,
                      titleAlignment: ListTileTitleAlignment.center,
                      horizontalTitleGap: 10,
                      contentPadding: EdgeInsets.zero,
                      minTileHeight: 0,
                      leading: SizedBox(
                        width: 25,
                        child: Text(
                          '${parasiteLivestockControl.position}. ',
                          textAlign: TextAlign.end,
                          style: AppTextStyles.listMedium(
                            color: AppColors.orange,
                          ),
                        ),
                      ),
                      title: Text(
                        parasiteLivestockControl.description,
                        style: AppTextStyles.listMedium(),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        }).toList(),
      );
    }

    return const SizedBox.shrink();
  }
}
