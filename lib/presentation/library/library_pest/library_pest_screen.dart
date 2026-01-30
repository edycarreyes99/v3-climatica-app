import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:v3_climatica_app/core/enums/bottom_navigation_enum.dart';
import 'package:v3_climatica_app/core/enums/library_pest_section_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/library_crop/library_crop_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/library/widgets/library_image_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/list_horizontal_widget.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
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
  late final LibraryProvider libraryProvider;
  late final TabController _tabController;

  @override
  void initState() {
    provider = locator<LibraryPestProvider>();
    libraryProvider = locator<LibraryProvider>();
    libraryProvider.addListener(_providerListener);
    provider.addListener(_providerListener);

    provider.pestId = widget.pestId;

    _tabController = TabController(length: 3, vsync: this);

    _tabController.addListener(_onTabChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        libraryProvider.mainProvider.setShowSearchButton(false);
        libraryProvider.mainProvider.bottomNavigationSelection =
            BottomNavigationEnum.library;
        await provider.fetchInitialData();
        if (mounted) setState(() {});
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      final l10n = AppLocalizations.of(context)!;
      _updateSearchConfiguration(l10n);
    }
  }

  void _updateSearchConfiguration(AppLocalizations l10n) {
    if (_tabController.index == LibraryPestSectionEnum.description.value) {
      provider.selectedPestSection = LibraryPestSectionEnum.description.value;
    } else if (_tabController.index ==
        LibraryPestSectionEnum.damageType.value) {
      provider.selectedPestSection = LibraryPestSectionEnum.damageType.value;
    } else if (_tabController.index ==
        LibraryPestSectionEnum.controlMeasurements.value) {
      provider.selectedPestSection =
          LibraryPestSectionEnum.controlMeasurements.value;
    }
  }

  void _providerListener() async {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;
    final status = provider.status;

    setState(() {});

    if (status == LibraryPestStateEnum.error) {
      notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    return AnimatedBuilder(
      animation: provider,
      builder: (context, _) {
        return AppPageWidget(
          padding: EdgeInsets.zero,
          appBarTitle: provider.pestName,
          child: provider.status == LibraryPestStateEnum.loadingInitialData
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      labelColor: colorScheme.primary,
                      unselectedLabelColor: colorScheme.onSurfaceVariant,
                      labelStyle: theme.textTheme.labelLarge,
                      unselectedLabelStyle: theme.textTheme.labelLarge,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      tabs: [
                        Tab(text: l10n.libraryPestDescriptionSectionTabLabel),
                        Tab(text: l10n.libraryPestDamageTypeLabel),
                        Tab(
                          text:
                              l10n.libraryPestControlMeasurementSectionTabLabel,
                        ),
                      ],
                    ),

                    Expanded(
                      child: ListView(
                        children: [
                          LibraryImageWidget(
                            items: provider.buildPestImages(),
                            actionText: '',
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
                                  '${provider.pestName} (${provider.selectedPest?.scientificallyName ?? ''})',
                                  style: textTheme.titleLarge,
                                ),
                                if (provider.selectedPestSection ==
                                    LibraryPestSectionEnum
                                        .description
                                        .value) ...[
                                  SizedBox(height: AppSpacing.sm),
                                  HtmlWidget(
                                    provider.selectedPest?.description ?? '',
                                    textStyle: textTheme.bodyMedium?.copyWith(
                                      height: 1,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),

                          SizedBox(height: AppSpacing.sm),

                          Divider(),

                          SizedBox(height: AppSpacing.sm),

                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppDimens.paddingBody,
                            ),
                            child: _buildLibraryPestSection(l10n, textTheme),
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

  Widget _buildLibraryPestSection(AppLocalizations l10n, TextTheme textTheme) {
    if (_tabController.index == LibraryPestSectionEnum.description.value) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.libraryDiseaseCropHostCropsLabel,
            style: textTheme.titleLarge,
          ),
          SizedBox(height: AppSpacing.sm),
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
    } else if (_tabController.index ==
        LibraryPestSectionEnum.damageType.value) {
      return HtmlWidget(
        provider.selectedPest?.damageCause ?? '',
        textStyle: textTheme.bodyMedium?.copyWith(height: 1.2),
      );
    } else {
      return HtmlWidget(
        provider.selectedPest?.controlMeasures ?? '',
        textStyle: textTheme.bodyMedium?.copyWith(height: 1.1),
      );
    }
  }
}
