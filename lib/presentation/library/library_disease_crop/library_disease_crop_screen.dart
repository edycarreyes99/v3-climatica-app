import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:v3_climatica_app/core/enums/library_disease_crop_section_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/library_disease_crop/library_disease_crop_provider.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/library/widgets/library_image_widget.dart';
import 'package:v3_climatica_app/presentation/main/widgets/app_bar_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class LibraryDiseaseCropScreen extends StatefulWidget {
  final int diseaseCropId;

  const LibraryDiseaseCropScreen({super.key, required this.diseaseCropId});

  @override
  State<LibraryDiseaseCropScreen> createState() => _LibraryDiseaseCropScreenState();
}

class _LibraryDiseaseCropScreenState extends State<LibraryDiseaseCropScreen>
    with SingleTickerProviderStateMixin {
  late final LibraryDiseaseCropProvider provider;
  late final LibraryProvider libraryProvider;
  late final TabController _tabController;

  @override
  void initState() {
    provider = locator<LibraryDiseaseCropProvider>();
    libraryProvider = locator<LibraryProvider>();

    provider.addListener(_providerListener);
    libraryProvider.addListener(_providerListener);

    provider.diseaseCropId = widget.diseaseCropId;

    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        libraryProvider.mainProvider.setShowSearchButton(false);
        libraryProvider.mainProvider.setShowSearchBar(false);
        /*libraryProvider.mainProvider.searchBarController.addListener(_onSearchChanged);*/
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
    super.dispose();
  }

  void _providerListener() async {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;
    final status = provider.status;

    setState(() {});

    if (status == LibraryDiseaseCropStateEnum.error) {
      notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
    }
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      final l10n = AppLocalizations.of(context)!;
      _updateSearchConfiguration(l10n);
    }
  }

  void _updateSearchConfiguration(AppLocalizations l10n) {
    if (_tabController.index == LibraryDiseaseCropSectionEnum.description.value) {
      libraryProvider.mainProvider.setShowSearchButton(true);
      libraryProvider.mainProvider.setSearchBarHintText(
        l10n.libraryDiseaseCropSearchHostCropsHintText,
      );
    } else {
      libraryProvider.mainProvider.setShowSearchButton(false);
      libraryProvider.mainProvider.setShowSearchBar(false);
      libraryProvider.setSearchQuery('');
      libraryProvider.mainProvider.searchBarController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: Listenable.merge([provider, libraryProvider]),
      builder: (_, _) {
        return AppPageWidget(
          customAppBar: AppBarWidget(title: provider.diseaseCropName, showBackButton: true),
          padding: EdgeInsets.zero,
          child: provider.status == LibraryDiseaseCropStateEnum.loadingInitialData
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
                        Tab(text: l10n.libraryDiseaseCropDescriptionSectionTabLabel),
                        Tab(text: l10n.libraryDiseaseCropSymptomsSectionTabLabel),
                        Tab(text: l10n.libraryDiseaseCropControlMeasurementSectionTabLabel),
                      ],
                    ),
                    Expanded(
                      child: ListView(
                        children: [
                          LibraryImageWidget(
                            items: provider.buildDiseaseCropImages(),
                            actionText: '',
                          ),

                          SizedBox(height: AppSpacing.sm),

                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${provider.diseaseCropName} (${provider.selectedDiseaseCrop?.scientificallyName ?? ''})',
                                  style: textTheme.titleLarge,
                                ),
                                SizedBox(height: AppSpacing.sm),
                                HtmlWidget(
                                  provider.selectedDiseaseCrop?.description ?? '',
                                  textStyle: textTheme.titleMedium,
                                ),
                              ],
                            ),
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
}
