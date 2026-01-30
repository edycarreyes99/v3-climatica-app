import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/bottom_navigation_enum.dart';
import 'package:v3_climatica_app/core/enums/library_livestock_info_type_enum.dart';
import 'package:v3_climatica_app/core/enums/library_livestock_section_enum.dart';
import 'package:v3_climatica_app/core/enums/livestock_gender_enum.dart';
import 'package:v3_climatica_app/core/enums/purpose_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/domain/models/livestock_birth_weight_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_productivity_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock_disease/library_livestock_disease_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock_parasite/library_livestock_parasite_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/library/widgets/library_image_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/filled_card_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/library_card_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/outline_card_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:collection/collection.dart';

import 'library_livestock_provider.dart';

class LibraryLivestockScreen extends StatefulWidget {
  final int livestockId;

  const LibraryLivestockScreen({super.key, required this.livestockId});

  @override
  State<LibraryLivestockScreen> createState() => _LibraryLivestockScreenState();
}

class _LibraryLivestockScreenState extends State<LibraryLivestockScreen>
    with SingleTickerProviderStateMixin {
  late final LibraryLivestockProvider provider;
  late final LibraryProvider libraryProvider;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();

    provider = locator<LibraryLivestockProvider>();
    libraryProvider = locator<LibraryProvider>();

    provider.addListener(_providerListener);

    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      // (si esto lo necesitas para tu bottom nav global, lo dejamos)
      libraryProvider.mainProvider.bottomNavigationSelection =
          BottomNavigationEnum.library;

      // ✅ Inicialmente: buscador apagado (tab 0 = breed)
      provider.mainProvider.setShowSearchButton(false);

      provider.livestockId = widget.livestockId;
      await provider.fetchInitialData();
      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;
      _updateSearchConfiguration(l10n);
      setState(() {});
    });
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _providerListener() async {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;

    setState(() {});

    switch (provider.status) {
      case LibraryLivestockEnum.loaded:
        await notif.hideLoading();
        break;
      case LibraryLivestockEnum.error:
        await notif.hideLoading();
        notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
        break;
      default:
        break;
    }
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    if (!mounted) return;

    final l10n = AppLocalizations.of(context)!;

    _updateSearchConfiguration(l10n);

    // ✅ limpia el query al cambiar de tab
    provider.setSearchQuery('');

    setState(() {
      provider.showInfoTypeTabs =
          _tabController.index == LibraryLivestockSectionEnum.breed.value;
    });
  }

  void _updateSearchConfiguration(AppLocalizations l10n) {
    final isParasites =
        _tabController.index == LibraryLivestockSectionEnum.parasites.value;
    final isDiseases =
        _tabController.index == LibraryLivestockSectionEnum.diseases.value;

    if (isParasites) {
      provider.mainProvider.setShowSearchButton(true);
      provider.mainProvider.setSearchBarHintText(
        l10n.libraryLivestockSearchLivestockParasitesHintText,
      );
      return;
    }

    if (isDiseases) {
      provider.mainProvider.setShowSearchButton(true);
      provider.mainProvider.setSearchBarHintText(
        l10n.libraryLivestockSearchLivestockDiseasesHintText,
      );
      return;
    }

    // Breed tab: no search
    provider.mainProvider.setShowSearchButton(false);
    provider.setSearchQuery('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    final appBarTitle =
        provider.status == LibraryLivestockEnum.loadingInitialData
        ? ''
        : (provider.selectedLivestock?.name ?? '');

    return AppPageWidget(
      padding: EdgeInsets.zero,
      scroll: false, // ✅ porque ya usas ListView interno
      appBarTitle: appBarTitle,

      // ✅ buscador nuevo (AppBarWidget)
      enableSearch: provider.mainProvider.showSearchButton,
      searchHintText: provider.mainProvider.searchBarHintText,
      onSearchChanged: (value) {
        provider.setSearchQuery(value);
      },
      onSearchClosed: () {
        provider.setSearchQuery('');
      },

      child: PopScope(
        canPop: true,
        child: AnimatedBuilder(
          animation: provider,
          builder: (context, _) {
            return provider.status == LibraryLivestockEnum.loadingInitialData
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      TabBar(
                        controller: _tabController,
                        labelColor: colorScheme.primary,
                        unselectedLabelColor: colorScheme.onSurfaceVariant,
                        labelStyle: theme.textTheme.labelLarge,
                        unselectedLabelStyle: theme.textTheme.labelLarge,
                        tabs: [
                          Tab(text: l10n.libraryLivestockInfoBreedTabLabel),
                          Tab(text: l10n.libraryLivestockInfoParasitesTabLabel),
                          Tab(text: l10n.libraryLivestockInfoDiseasesTabLabel),
                        ],
                      ),
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.zero,
                          children: [
                            LibraryImageWidget(
                              items: provider.buildLivestockImages(),
                              actionText: '',
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppDimens.paddingBody,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (provider.showInfoTypeTabs)
                                    const SizedBox(height: AppSpacing.sm),

                                  if (provider.showInfoTypeTabs)
                                    TabGroupWidget<
                                      LibraryLivestockInfoTypeEnum
                                    >(
                                      initialSelectedValue: provider
                                          .selectedLibraryLivestockInfoTypeEnum,
                                      showLabel: false,
                                      labelSpacing: 0,
                                      children: LibraryLivestockInfoTypeEnum
                                          .values
                                          .map((libraryLivestockInfoType) {
                                            return TabGroupButtonWidget<
                                              LibraryLivestockInfoTypeEnum
                                            >(
                                              label: provider
                                                  .buildLibraryLivestockInfoTypeLabel(
                                                    libraryLivestockInfoType,
                                                    l10n,
                                                  ),
                                              value: libraryLivestockInfoType,
                                            );
                                          })
                                          .toList(),
                                      onSelectionChange: (value) {
                                        setState(() {
                                          provider.selectedLibraryLivestockInfoTypeEnum =
                                              value;
                                        });
                                      },
                                    ),

                                  const SizedBox(height: AppSpacing.sm),

                                  Text(
                                    provider.selectedLivestock?.name ?? '',
                                    style: textTheme.titleLarge,
                                    textAlign: TextAlign.start,
                                  ),

                                  RichText(
                                    text: TextSpan(
                                      style: textTheme.titleLarge,
                                      text:
                                          '${l10n.libraryLivestockPurposeLabel}: ',
                                      children: [
                                        TextSpan(
                                          text: provider.getPurposeName(
                                            provider
                                                .selectedLivestock
                                                ?.purposeId,
                                          ),
                                          style: textTheme.titleLarge?.copyWith(
                                            color: AppColors.gray,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimens.paddingBody,
                              ),
                              child: _buildCurrentTabContent(l10n, theme),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                          ],
                        ),
                      ),
                    ],
                  );
          },
        ),
      ),
    );
  }

  Widget _buildCurrentTabContent(AppLocalizations l10n, ThemeData theme) {
    final textTheme = theme.textTheme;

    if (_tabController.index == LibraryLivestockSectionEnum.breed.value) {
      return _buildLibraryLivestockInfoType(l10n, textTheme);
    }

    if (_tabController.index == LibraryLivestockSectionEnum.parasites.value) {
      return _buildLibraryParasitesSection(l10n, theme);
    }

    if (_tabController.index == LibraryLivestockSectionEnum.diseases.value) {
      return _buildLibraryDiseasesSection(l10n, theme);
    }

    return const SizedBox.shrink();
  }

  Widget _buildLibraryParasitesSection(AppLocalizations l10n, ThemeData theme) {
    final isEmpty = provider.parasiteLivestock.isEmpty;
    final isProcessing = provider.status == LibraryLivestockEnum.processing;

    return Column(
      children: [
        Stack(
          children: [
            if (isEmpty && !isProcessing)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Center(
                  child: Text(
                    l10n.itemsNotFound,
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                ),
                itemCount: provider.parasiteLivestock.length,
                itemBuilder: (context, index) {
                  final parasite = provider.parasiteLivestock[index];
                  return LibraryCardWidget(
                    title: parasite.name,
                    description: Text(
                      '${l10n.libraryLivestockParasiteParasiteClassificationLabel}: ${provider.getParasiteClassificationName(parasite.parasiteLivestockClassificationId)}',
                      style: theme.textTheme.bodySmall,
                    ),
                    imageUrl: parasite.thumbnail ?? '',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LibraryLivestockParasiteScreen(
                            parasiteLivestockId: parasite.parasiteLivestockId,
                          ),
                        ),
                      );
                    },
                    isFavorite: provider.isParasiteFavorite(
                      parasite.parasiteLivestockId,
                    ),
                    onFavoriteToggle: () => provider.toggleParasiteFavorite(
                      parasite.parasiteLivestockId,
                    ),
                  );
                },
              ),
            if (isProcessing)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.xl),
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildLibraryDiseasesSection(AppLocalizations l10n, ThemeData theme) {
    final isEmpty = provider.diseaseLivestock.isEmpty;
    final isProcessing = provider.status == LibraryLivestockEnum.processing;

    return Column(
      children: [
        Stack(
          children: [
            if (isEmpty && !isProcessing)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Center(
                  child: Text(
                    l10n.itemsNotFound,
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                ),
                itemCount: provider.diseaseLivestock.length,
                itemBuilder: (context, index) {
                  final disease = provider.diseaseLivestock[index];
                  return LibraryCardWidget(
                    title: disease.name,
                    description: Text(
                      '${l10n.libraryLivestockParasiteDiseaseClassificationLabel}: ${provider.getDiseaseClassificationName(disease.diseaseLivestockClassificationId)}',
                      style: theme.textTheme.bodySmall,
                    ),
                    imageUrl: disease.thumbnail,
                    isFavorite: provider.isDiseaseLivestockFavorite(
                      disease.diseaseLivestockId,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LibraryLivestockDiseaseScreen(
                            diseaseLivestockId: disease.diseaseLivestockId,
                          ),
                        ),
                      );
                    },
                    onFavoriteToggle: () =>
                        provider.toggleDiseaseLivestockFavorite(
                          disease.diseaseLivestockId,
                        ),
                  );
                },
              ),
            if (isProcessing)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.xl),
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildLibraryLivestockInfoType(
    AppLocalizations l10n,
    TextTheme textTheme,
  ) {
    switch (provider.selectedLibraryLivestockInfoTypeEnum) {
      case LibraryLivestockInfoTypeEnum.description:
        return _buildLivestockDescriptionInfoType(l10n, textTheme);
      case LibraryLivestockInfoTypeEnum.characteristics:
        return _buildLivestockCharacteristicsInfoType(l10n, textTheme);
      case LibraryLivestockInfoTypeEnum.management:
        return _buildLivestockManagementInfoType(l10n, textTheme);
    }
  }

  Widget _buildLivestockDescriptionInfoType(
    AppLocalizations l10n,
    TextTheme textTheme,
  ) {
    final productivityGroups = groupBy(
      provider.productivity,
      (lP) => lP.purposeId,
    );
    final birthWeights = provider.birthWeights;

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: OutlinedCardWidget(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.xs,
                    children: [
                      Text(
                        l10n.libraryLivestockDescriptionPerformanceLabel,
                        style: textTheme.titleLarge,
                      ),
                      ...productivityGroups.entries.toList().reversed.map((
                        entry,
                      ) {
                        return _buildProductivityGroup(entry, textTheme);
                      }),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: OutlinedCardWidget(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.md,
                    children: [
                      Text(
                        l10n.libraryLivestockDescriptionBirthWeightLabel,
                        style: textTheme.titleLarge,
                      ),
                      ...birthWeights.map((entry) {
                        return _buildBirthWeightGroup(entry, textTheme);
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedCardWidget(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Row(
                spacing: AppSpacing.xs,
                children: [
                  SvgPicture.asset(AppSvg.climate, width: 30, height: 30),
                  Text(
                    l10n.libraryLivestockDescriptionClimateLabel,
                    style: textTheme.titleLarge,
                  ),
                ],
              ),
              Text(
                provider.selectedLivestock?.climateDescription ?? '',
                style: textTheme.bodyLarge?.copyWith(color: AppColors.gray),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLivestockCharacteristicsInfoType(
    AppLocalizations l10n,
    TextTheme textTheme,
  ) {
    return Column(
      spacing: AppSpacing.sm,
      children: provider.characteristicTypes.map((lCT) {
        int characteristicIndex = 0;
        return SizedBox(
          width: double.infinity,
          child: FilledCardWidget(
            child: Column(
              spacing: AppSpacing.xs,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.libraryLivestockCharacteristicsTabLabel} ${lCT.name}',
                  style: textTheme.titleLarge,
                ),
                ...provider.characteristics
                    .where(
                      (lC) =>
                          lC.livestockCharacteristicTypeId ==
                          lCT.livestockCharacteristicTypeId,
                    )
                    .map((lC) {
                      ++characteristicIndex;
                      return RichText(
                        text: TextSpan(
                          text: '$characteristicIndex. ',
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.orange,
                          ),
                          children: [
                            TextSpan(
                              text: lC.description,
                              style: textTheme.titleMedium,
                            ),
                          ],
                        ),
                      );
                    }),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLivestockManagementInfoType(
    AppLocalizations l10n,
    TextTheme textTheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        TabGroupWidget<int>(
          initialSelectedValue: provider.selectedTechnologyLevel,
          onSelectionChange: (value) {
            setState(() {
              provider.selectedTechnologyLevel = value;
            });
          },
          scrollable: true,
          labelSpacing: 0,
          showLabel: false,
          children: provider.technologyLevels.map((tL) {
            return TabGroupButtonWidget<int>(
              label: tL.name,
              value: tL.technologyLevelId,
            );
          }).toList(),
        ),
        ...provider.managementTypes.map((o) {
          return SizedBox(
            width: double.infinity,
            child: FilledCardWidget(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xxs,
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: AppSpacing.xs),
                    child: Text(o.name, style: textTheme.titleLarge),
                  ),
                  ListView.builder(
                    itemCount: provider.managements
                        .where(
                          (m) =>
                              m.managementTypeId == o.managementTypeId &&
                              m.technologyLevelId ==
                                  provider.selectedTechnologyLevel,
                        )
                        .length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      final managementIndex = index + 1;
                      final item = provider.managements
                          .where(
                            (m) =>
                                m.managementTypeId == o.managementTypeId &&
                                m.technologyLevelId ==
                                    provider.selectedTechnologyLevel &&
                                m.position == managementIndex,
                          )
                          .first;

                      return ListTile(
                        leading: SizedBox(
                          width: 25,
                          child: Text(
                            '$managementIndex. ',
                            textAlign: TextAlign.end,
                            style: textTheme.titleMedium?.copyWith(
                              color: AppColors.orange,
                            ),
                          ),
                        ),
                        minLeadingWidth: 25,
                        titleAlignment: ListTileTitleAlignment.top,
                        horizontalTitleGap: 10,
                        contentPadding: EdgeInsets.zero,
                        minTileHeight: 0,
                        title: Text(
                          item.description,
                          style: textTheme.titleMedium,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildProductivityGroup(
    MapEntry<int, List<LivestockProductivityModel>> entry,
    TextTheme textTheme,
  ) {
    final firstItem = entry.value.first;
    final isMilk = firstItem.purposeId == PurposeEnum.milk.value;
    final purposeName = provider.getPurposeName(firstItem.purposeId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Row(
          spacing: AppSpacing.sm,
          children: [
            SvgPicture.asset(
              isMilk ? AppSvg.milk : AppSvg.meat,
              width: isMilk ? 30 : 20,
              height: isMilk ? 30 : 20,
            ),
            Expanded(
              child: Text(
                purposeName,
                style: textTheme.titleMedium,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        ...entry.value.map(
          (p) => Text(
            '${provider.getGenderName(p.genderId)}: ${p.min.toInt()} - ${p.max.toInt()} ${provider.getMeasurementUnitAbbr(p.measurementUnitId)}',
            style: textTheme.titleMedium?.copyWith(color: AppColors.gray),
          ),
        ),
      ],
    );
  }

  Widget _buildBirthWeightGroup(
    LivestockBirthWeightModel entry,
    TextTheme textTheme,
  ) {
    final genderName = provider.getGenderName(entry.genderId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Row(
          spacing: AppSpacing.sm,
          children: [
            SvgPicture.asset(
              entry.genderId == LivestockGenderEnum.male.value
                  ? AppSvg.male
                  : AppSvg.female,
              width: entry.genderId == LivestockGenderEnum.female.value
                  ? 34
                  : 40,
              height: entry.genderId == LivestockGenderEnum.female.value
                  ? 35
                  : 40,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    genderName,
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.gray,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${entry.min.toInt()} - ${entry.max.toInt()} kg',
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.gray,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
