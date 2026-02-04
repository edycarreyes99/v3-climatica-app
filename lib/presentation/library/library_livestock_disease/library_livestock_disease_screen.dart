import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/library_livestock_disease_section_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/favorite_provider.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock_disease/library_livestock_disease_provider.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/library/widgets/library_image_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/filled_card_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class LibraryLivestockDiseaseScreen extends StatefulWidget {
  final int diseaseLivestockId;

  const LibraryLivestockDiseaseScreen({super.key, required this.diseaseLivestockId});

  @override
  State<LibraryLivestockDiseaseScreen> createState() => _LibraryLivestockDiseaseScreenState();
}

class _LibraryLivestockDiseaseScreenState extends State<LibraryLivestockDiseaseScreen>
    with SingleTickerProviderStateMixin {
  late final LibraryLivestockDiseaseProvider provider;
  late final LibraryProvider libraryProvider;
  late final FavoriteProvider favoriteProvider;
  late final TabController _tabController;

  @override
  void initState() {
    provider = locator<LibraryLivestockDiseaseProvider>();
    libraryProvider = locator<LibraryProvider>();
    favoriteProvider = locator<FavoriteProvider>();

    provider.addListener(_providerListener);
    libraryProvider.addListener(_providerListener);
    favoriteProvider.addListener(_providerListener);

    provider.diseaseLivestockId = widget.diseaseLivestockId;

    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        libraryProvider.mainProvider.setShowSearchBar(false);
        libraryProvider.mainProvider.setShowSearchButton(false);
        await provider.fetchInitialData();
        if (mounted) setState(() {});
      }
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
      _updateSearchConfiguration(l10n);
    }
  }

  void _providerListener() async {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;
    final status = provider.status;

    setState(() {});

    if (status == LibraryLivestockDiseaseStateEnum.error) {
      notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
    }
  }

  void _updateSearchConfiguration(AppLocalizations l10n) {
    if (_tabController.index == LibraryLivestockDiseaseSectionEnum.symptoms.value) {
      provider.selectedSection = LibraryLivestockDiseaseSectionEnum.symptoms.value;
    } else if (_tabController.index == LibraryLivestockDiseaseSectionEnum.transmission.value) {
      provider.selectedSection = LibraryLivestockDiseaseSectionEnum.transmission.value;
    } else if (_tabController.index == LibraryLivestockDiseaseSectionEnum.prevention.value) {
      provider.selectedSection = LibraryLivestockDiseaseSectionEnum.prevention.value;
    } else if (_tabController.index == LibraryLivestockDiseaseSectionEnum.treatment.value) {
      provider.selectedSection = LibraryLivestockDiseaseSectionEnum.treatment.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final String appBarTitle = provider.status == LibraryLivestockDiseaseStateEnum.loading
        ? ''
        : provider.selectedDiseaseLivestock?.name ?? '';

    return AppPageWidget(
      padding: EdgeInsets.zero,
      scroll: false,
      appBarTitle: appBarTitle,
      enableSearch: libraryProvider.mainProvider.showSearchButton,
      searchHintText: libraryProvider.mainProvider.searchBarHintText,
      child: provider.status == LibraryLivestockDiseaseStateEnum.loadingInitialData
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelColor: colorScheme.primary,
                  unselectedLabelColor: colorScheme.onSurfaceVariant,
                  labelStyle: theme.textTheme.labelLarge,
                  unselectedLabelStyle: theme.textTheme.labelLarge,
                  tabs: [
                    Tab(text: l10n.libraryDiseaseLivestockTransmissionTabLabel),
                    Tab(text: l10n.libraryDiseaseLivestockSymptomsTabLabel),
                    Tab(text: l10n.libraryDiseaseLivestockPreventionTabLabel),
                    Tab(text: l10n.libraryDiseaseLivestockTreatmentTabLabel),
                  ],
                ),
                Expanded(
                  child: ListView(
                    children: [
                      LibraryImageWidget(
                        items: provider.buildDiseaseLivestockImages(),
                        actionText: '',
                        isFavorite: provider.getIsDiseaseLivestockFavorite(),
                        onFavoriteTap: (id) async {
                          await favoriteProvider.toggleUserDiseaseLivestockFavorite(
                            provider.diseaseLivestockId,
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${provider.diseaseLivestockName} (${provider.selectedDiseaseLivestock?.causalAgent ?? ''})',
                              style: AppTextStyles.bodyLargeBold(),
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              '${l10n.libraryLivestockParasiteDiseaseClassificationLabel}: ${provider.getDiseaseLivestockClassificationName()}',
                              style: AppTextStyles.bodyMedium(),
                            ),
                            Text(
                              '${l10n.libraryDiseaseLivestockCausalAgentLabel}: ${provider.selectedDiseaseLivestock?.causalAgent ?? ''}',
                              style: AppTextStyles.bodyMedium(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const Divider(),
                      const SizedBox(height: AppSpacing.sm),
                      Padding(
                        padding: const EdgeInsets.only(
                          left: AppDimens.paddingBody,
                          right: AppDimens.paddingBody,
                          bottom: AppDimens.paddingBody,
                        ),
                        child: _buildLibraryDiseaseLivestockSection(l10n),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildLibraryDiseaseLivestockSection(AppLocalizations l10n) {
    List data = [];
    if (_tabController.index == LibraryLivestockDiseaseSectionEnum.symptoms.value) {
      data = provider.diseaseSymptoms;
    } else if (_tabController.index == LibraryLivestockDiseaseSectionEnum.transmission.value) {
      data = provider.diseaseTransmissions;
    } else if (_tabController.index == LibraryLivestockDiseaseSectionEnum.prevention.value) {
      data = provider.diseasePreventions;
    } else if (_tabController.index == LibraryLivestockDiseaseSectionEnum.treatment.value) {
      data = provider.diseaseTreatments;
    }

    if (data.isEmpty) {
      return Center(child: Text(l10n.itemsNotFound));
    }

    return FilledCardWidget(
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: data.length,
        itemBuilder: (context, index) {
          final item = data.firstWhere(
            (element) => element.position == index + 1
          );
          return ListTile(
            minLeadingWidth: 25,
            titleAlignment: ListTileTitleAlignment.center,
            horizontalTitleGap: 10,
            contentPadding: EdgeInsets.zero,
            minTileHeight: 0,
            leading: SizedBox(
              width: 25,
              child: Text(
                '${index + 1}. ',
                textAlign: TextAlign.end,
                style: AppTextStyles.bodyMedium(color: AppColors.orange).copyWith(height: 1.2),
              ),
            ),
            title: Text(item.description, style: AppTextStyles.bodyMedium()),
          );
        },
      ),
    );
  }
}
