import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:v3_climatica_app/core/enums/library_pest_section_enum.dart';
import 'package:v3_climatica_app/core/providers/favorite_provider.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/library_crop/library_crop_screen.dart';
import 'package:v3_climatica_app/presentation/library/widgets/library_image_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/list_horizontal_widget.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

import 'library_pest_provider.dart';

class LibraryPestScreen extends StatefulWidget {
  final int pestId;
  final int? cropId;

  const LibraryPestScreen({super.key, required this.pestId, this.cropId});

  @override
  State<LibraryPestScreen> createState() => _LibraryPestScreenState();
}

class _LibraryPestScreenState extends State<LibraryPestScreen>
    with SingleTickerProviderStateMixin {
  late final LibraryPestProvider provider;
  late final FavoriteProvider favoriteProvider;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();

    provider = locator<LibraryPestProvider>();
    provider.addListener(_providerListener);

    provider.pestId = widget.pestId;
    favoriteProvider = locator<FavoriteProvider>();

    _tabController = TabController(length: 3, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      await provider.fetchInitialData();
      if (!mounted) return;

      _updateSelectedSection();
      setState(() {});
    });
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    _tabController.dispose();
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;

    if (provider.status == LibraryPestStateEnum.error) {
      notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
    }

    setState(() {});
  }

  void _updateSelectedSection() {
    provider.selectedPestSection = _tabController.index;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final appBarTitle =
        provider.status == LibraryPestStateEnum.loadingInitialData
        ? ''
        : provider.pestName;

    return AnimatedBuilder(
      animation: Listenable.merge([provider, favoriteProvider]),
      builder: (_, _) {
        return AppPageWidget(
          padding: EdgeInsets.zero,
          scroll: false,
          appBarTitle: appBarTitle,
          child: provider.status == LibraryPestStateEnum.loadingInitialData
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
                          _updateSelectedSection();
                          setState(() {});
                        },
                        children: [
                          TabGroupButtonWidget<int>(
                            label: l10n.libraryPestDescriptionSectionTabLabel,
                            value: LibraryPestSectionEnum.description.value,
                          ),
                          TabGroupButtonWidget<int>(
                            label: l10n.libraryPestDamageTypeLabel,
                            value: LibraryPestSectionEnum.damageType.value,
                          ),
                          TabGroupButtonWidget<int>(
                            label: l10n
                                .libraryPestControlMeasurementSectionTabLabel,
                            value: LibraryPestSectionEnum
                                .controlMeasurements
                                .value,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          LibraryImageWidget(
                            items: provider.buildPestImages(),
                            actionText: '',
                            isFavorite: favoriteProvider.isPestFavorite(
                              provider.pestId,
                            ),
                            onFavoriteTap: (_) async {
                              await favoriteProvider.toggleUserPestFavorite(
                                provider.pestId,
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
                                  '${provider.pestName} (${provider.selectedPest?.scientificallyName ?? ''})',
                                  style: AppTextStyles.bodyLargeBold(),
                                ),

                                if (_tabController.index ==
                                    LibraryPestSectionEnum
                                        .description
                                        .value) ...[
                                  const SizedBox(height: AppSpacing.sm),
                                  HtmlWidget(
                                    provider.selectedPest?.description ?? '',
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimens.paddingBody,
                            ),
                            child: _buildSection(l10n),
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

  Widget _buildSection(AppLocalizations l10n) {
    final idx = _tabController.index;

    if (idx == LibraryPestSectionEnum.description.value) {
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
            items: provider.buildPestHostCrops(),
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

    if (idx == LibraryPestSectionEnum.damageType.value) {
      return HtmlWidget(
        provider.selectedPest?.damageCause ?? '',
        textStyle: AppTextStyles.bodyMedium().copyWith(height: 1.2),
      );
    }

    return HtmlWidget(
      provider.selectedPest?.controlMeasures ?? '',
      textStyle: AppTextStyles.bodyMedium().copyWith(height: 1.1),
    );
  }
}
