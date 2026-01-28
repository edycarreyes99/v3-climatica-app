import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/main/widgets/app_bar_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'library_crop_pest_provider.dart';

class LibraryCropPestScreen extends StatefulWidget {
  final int pestId;

  const LibraryCropPestScreen({super.key, required this.pestId});

  @override
  State<LibraryCropPestScreen> createState() => _LibraryCropPestScreenState();
}

class _LibraryCropPestScreenState extends State<LibraryCropPestScreen>
    with SingleTickerProviderStateMixin {
  late final LibraryCropPestProvider _provider;
  late final TabController _tabController;

  @override
  void initState() {
    _provider = locator<LibraryCropPestProvider>();
    _provider.pestId = widget.pestId;
    _provider.fetchInitialData();

    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);
    super.initState();
  }

  @override
  void dispose() {
    _provider.removeListener(_providerListener);
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      final l10n = AppLocalizations.of(context)!;
      _updateSearchConfiguration(l10n);
    }
  }

  void _updateSearchConfiguration(AppLocalizations l10n) {}

  void _providerListener() async {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;
    final status = _provider.status;

    setState(() {});

    if (status == LibraryPestCropStateEnum.error) {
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
      animation: _provider,
      builder: (_, _) {
        return AppPageWidget(
          padding: EdgeInsets.zero,
          customAppBar: AppBarWidget(title: _provider.pestName, showBackButton: true),
          child: _provider.status == LibraryPestCropStateEnum.loadingInitialData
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
                  ],
                ),
        );
      },
    );
  }
}
