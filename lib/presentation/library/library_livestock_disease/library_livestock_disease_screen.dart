import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/library_livestock_disease_section_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/core/providers/favorite_provider.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock_disease/library_livestock_disease_provider.dart';
import 'package:v3_climatica_app/presentation/library/widgets/library_image_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/filled_card_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';

class LibraryLivestockDiseaseScreen extends StatefulWidget {
  final int diseaseLivestockId;

  const LibraryLivestockDiseaseScreen({
    super.key,
    required this.diseaseLivestockId,
  });

  @override
  State<LibraryLivestockDiseaseScreen> createState() =>
      _LibraryLivestockDiseaseScreenState();
}

class _LibraryLivestockDiseaseScreenState
    extends State<LibraryLivestockDiseaseScreen>
    with SingleTickerProviderStateMixin {
  late final LibraryLivestockDiseaseProvider provider;
  late final FavoriteProvider favoriteProvider;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();

    provider = locator<LibraryLivestockDiseaseProvider>();
    favoriteProvider = locator<FavoriteProvider>();

    provider.addListener(_providerListener);
    favoriteProvider.addListener(_providerListener);

    provider.diseaseLivestockId = widget.diseaseLivestockId;

    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      await provider.fetchInitialData();

      if (!mounted) return;
      _updateConfiguration(AppLocalizations.of(context)!);

      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    favoriteProvider.removeListener(_providerListener);

    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();

    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    if (!mounted) return;

    _updateConfiguration(AppLocalizations.of(context)!);
    setState(() {});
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

  void _updateConfiguration(AppLocalizations l10n) {
    if (_tabController.index ==
        LibraryLivestockDiseaseSectionEnum.transmission.value) {
      provider.selectedSection =
          LibraryLivestockDiseaseSectionEnum.transmission.value;
    } else if (_tabController.index ==
        LibraryLivestockDiseaseSectionEnum.symptoms.value) {
      provider.selectedSection =
          LibraryLivestockDiseaseSectionEnum.symptoms.value;
    } else if (_tabController.index ==
        LibraryLivestockDiseaseSectionEnum.prevention.value) {
      provider.selectedSection =
          LibraryLivestockDiseaseSectionEnum.prevention.value;
    } else if (_tabController.index ==
        LibraryLivestockDiseaseSectionEnum.treatment.value) {
      provider.selectedSection =
          LibraryLivestockDiseaseSectionEnum.treatment.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final String appBarTitle =
        provider.status == LibraryLivestockDiseaseStateEnum.loading
        ? ''
        : provider.selectedDiseaseLivestock?.name ?? '';

    return AppPageWidget(
      padding: EdgeInsets.zero,
      scroll: false,
      appBarTitle: appBarTitle,
      child:
          provider.status == LibraryLivestockDiseaseStateEnum.loadingInitialData
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.paddingBody,
                  ),
                  child: TabGroupWidget<int>(
                    showLabel: false,
                    labelSpacing: 0,
                    scrollable: true,

                    initialSelectedValue: _tabController.index,
                    onSelectionChange: (value) {
                      _tabController.animateTo(value);
                      setState(() {});
                    },
                    children: [
                      TabGroupButtonWidget<int>(
                        label: l10n.libraryDiseaseLivestockTransmissionTabLabel,
                        value: LibraryLivestockDiseaseSectionEnum
                            .transmission
                            .value,
                      ),
                      TabGroupButtonWidget<int>(
                        label: l10n.libraryDiseaseLivestockSymptomsTabLabel,
                        value:
                            LibraryLivestockDiseaseSectionEnum.symptoms.value,
                      ),
                      TabGroupButtonWidget<int>(
                        label: l10n.libraryDiseaseLivestockPreventionTabLabel,
                        value:
                            LibraryLivestockDiseaseSectionEnum.prevention.value,
                      ),
                      TabGroupButtonWidget<int>(
                        label: l10n.libraryDiseaseLivestockTreatmentTabLabel,
                        value:
                            LibraryLivestockDiseaseSectionEnum.treatment.value,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.sm),

                Expanded(
                  child: ListView(
                    children: [
                      LibraryImageWidget(
                        items: provider.buildDiseaseLivestockImages(),
                        actionText: '',
                        isFavorite: provider.getIsDiseaseLivestockFavorite(),
                        onFavoriteTap: (id) async {
                          await favoriteProvider
                              .toggleUserDiseaseLivestockFavorite(
                                provider.diseaseLivestockId,
                              );
                        },
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.paddingBody,
                        ),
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

    if (_tabController.index ==
        LibraryLivestockDiseaseSectionEnum.symptoms.value) {
      data = provider.diseaseSymptoms;
    } else if (_tabController.index ==
        LibraryLivestockDiseaseSectionEnum.transmission.value) {
      data = provider.diseaseTransmissions;
    } else if (_tabController.index ==
        LibraryLivestockDiseaseSectionEnum.prevention.value) {
      data = provider.diseasePreventions;
    } else if (_tabController.index ==
        LibraryLivestockDiseaseSectionEnum.treatment.value) {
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
            (element) => element.position == index + 1,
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
                style: AppTextStyles.listMedium(color: AppColors.orange),
              ),
            ),
            title: Text(item.description, style: AppTextStyles.bodyMedium()),
          );
        },
      ),
    );
  }
}
