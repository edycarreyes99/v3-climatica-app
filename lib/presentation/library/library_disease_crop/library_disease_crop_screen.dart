import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:v3_climatica_app/core/enums/library_disease_crop_section_enum.dart';
import 'package:v3_climatica_app/core/providers/favorite_provider.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/library_crop/library_crop_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_disease_crop/library_disease_crop_provider.dart';
import 'package:v3_climatica_app/presentation/library/widgets/library_image_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/list_horizontal_widget.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class LibraryDiseaseCropScreen extends StatefulWidget {
  final int diseaseCropId;
  final int? cropId;

  const LibraryDiseaseCropScreen({
    super.key,
    required this.diseaseCropId,
    this.cropId,
  });

  @override
  State<LibraryDiseaseCropScreen> createState() =>
      _LibraryDiseaseCropScreenState();
}

class _LibraryDiseaseCropScreenState extends State<LibraryDiseaseCropScreen>
    with SingleTickerProviderStateMixin {
  late final LibraryDiseaseCropProvider provider;
  late final FavoriteProvider favoriteProvider;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();

    provider = locator<LibraryDiseaseCropProvider>();
    favoriteProvider = locator<FavoriteProvider>();

    provider.addListener(_providerListener);

    provider.diseaseCropId = widget.diseaseCropId;

    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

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

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;

    if (provider.status == LibraryDiseaseCropStateEnum.error) {
      notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
    }

    setState(() {});
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    if (!mounted) return;

    final l10n = AppLocalizations.of(context)!;
    _updateSearchConfiguration(l10n);

    setState(() {});
  }

  void _updateSearchConfiguration(AppLocalizations l10n) {
    if (_tabController.index ==
        LibraryDiseaseCropSectionEnum.description.value) {
      provider.selectedDiseaseCropSection =
          LibraryDiseaseCropSectionEnum.description.value;
      return;
    }

    if (_tabController.index == LibraryDiseaseCropSectionEnum.symptoms.value) {
      provider.selectedDiseaseCropSection =
          LibraryDiseaseCropSectionEnum.symptoms.value;
      return;
    }

    provider.selectedDiseaseCropSection =
        LibraryDiseaseCropSectionEnum.controlMeasurements.value;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final appBarTitle =
        provider.status == LibraryDiseaseCropStateEnum.loadingInitialData
        ? ''
        : (provider.diseaseCropName);

    return AnimatedBuilder(
      animation: Listenable.merge([provider, favoriteProvider]),
      builder: (context, _) {
        return AppPageWidget(
          appBarTitle: appBarTitle,
          padding: EdgeInsets.zero,
          scroll: false,

          child:
              provider.status == LibraryDiseaseCropStateEnum.loadingInitialData
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      labelColor: colorScheme.primary,
                      unselectedLabelColor: colorScheme.onSurfaceVariant,
                      labelStyle: AppTextStyles.bodyMedium(),
                      unselectedLabelStyle: AppTextStyles.bodyMedium(),
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      tabs: [
                        Tab(
                          text:
                              l10n.libraryDiseaseCropDescriptionSectionTabLabel,
                        ),
                        Tab(
                          text: l10n.libraryDiseaseCropSymptomsSectionTabLabel,
                        ),
                        Tab(
                          text: l10n
                              .libraryDiseaseCropControlMeasurementSectionTabLabel,
                        ),
                      ],
                    ),

                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          LibraryImageWidget(
                            items: provider.buildDiseaseCropImages(),
                            actionText: '',
                            isFavorite: favoriteProvider.isDiseaseFavorite(
                              provider.diseaseCropId,
                            ),
                            onFavoriteTap: (_) async {
                              await favoriteProvider
                                  .toggleUserDiseaseCropFavorite(
                                    provider.diseaseCropId,
                                  );
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),

                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppDimens.paddingBody,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${provider.diseaseCropName} (${provider.selectedDiseaseCrop?.scientificallyName ?? ''})',
                                  style: AppTextStyles.bodyLargeBold(),
                                ),

                                if (_tabController.index ==
                                    LibraryDiseaseCropSectionEnum
                                        .description
                                        .value) ...[
                                  const SizedBox(height: AppSpacing.sm),
                                  HtmlWidget(
                                    provider.selectedDiseaseCrop?.description ??
                                        '',
                                    textStyle: AppTextStyles.bodyMedium()
                                        .copyWith(height: 1),
                                  ),
                                ],
                              ],
                            ),
                          ),

                          const SizedBox(height: AppSpacing.sm),
                          const Divider(),
                          const SizedBox(height: AppSpacing.sm),

                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppDimens.paddingBody,
                            ),
                            child: _buildLibraryDiseaseCropSection(l10n),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildLibraryDiseaseCropSection(AppLocalizations l10n) {
    if (_tabController.index ==
        LibraryDiseaseCropSectionEnum.description.value) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.libraryDiseaseCropHostCropsLabel,
            style: AppTextStyles.bodyLargeBold(),
          ),
          const SizedBox(height: AppSpacing.sm),
          ListHorizontalWidget(
            padding: 0,
            items: provider.buildDiseaseCropHostCrops(),
            onTap: (item) {
              if (widget.cropId == item.id) {
                Navigator.of(context).pop();
              } else {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => LibraryCropScreen(cropId: item.id!),
                  ),
                );
              }
            },
          ),
        ],
      );
    }

    if (_tabController.index == LibraryDiseaseCropSectionEnum.symptoms.value) {
      return HtmlWidget(
        provider.selectedDiseaseCrop?.symptom ?? '',
        textStyle: AppTextStyles.bodyMedium().copyWith(height: 1.2),
      );
    }

    return HtmlWidget(
      provider.selectedDiseaseCrop?.controlMeasure ?? '',
      textStyle: AppTextStyles.bodyMedium().copyWith(height: 1.1),
    );
  }
}
