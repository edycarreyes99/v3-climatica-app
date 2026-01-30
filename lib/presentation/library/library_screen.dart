import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/library_activity_type_enum.dart';
import 'package:v3_climatica_app/core/enums/livestock_section_enum.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/crop_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/library/livestock_screen.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late final LibraryProvider provider;
  late final MainProvider mainProvider;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();

    provider = locator<LibraryProvider>();
    mainProvider = locator<MainProvider>();

    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);

    provider.addListener(_onProviderChanged);
    mainProvider.searchBarController.addListener(_onSearchChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await provider.fetchInitialData();

      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      _applySelectedTabToProvider();
      _syncMainSearchConfig(l10n, clearQuery: true);
    });
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();

    provider.removeListener(_onProviderChanged);
    mainProvider.searchBarController.removeListener(_onSearchChanged);

    super.dispose();
  }

  void _onSearchChanged() {
    // Un solo listener global para toda la Library
    provider.setSearchQuery(mainProvider.searchBarController.text);
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    if (!mounted) return;

    final l10n = AppLocalizations.of(context)!;
    _applySelectedTabToProvider();
    _syncMainSearchConfig(l10n, clearQuery: true);
  }

  void _onProviderChanged() {
    if (!mounted) return;

    // Cuando cambian sub-tabs (pests/diseases o livestock section),
    // el provider notifica => aquí actualizamos el hint.
    final l10n = AppLocalizations.of(context)!;
    _syncMainSearchConfig(l10n, clearQuery: false);
  }

  void _applySelectedTabToProvider() {
    final selected = _tabController.index == 0
        ? LibraryActivityTypeEnum.crop
        : LibraryActivityTypeEnum.livestock;

    // Esto dispara notifyListeners() si cambia
    provider.selectedLibraryActivityTypeEnum = selected;
  }

  void _syncMainSearchConfig(
    AppLocalizations l10n, {
    required bool clearQuery,
  }) {
    // 🔑 La Library siempre permite búsqueda (según tu requisito)
    mainProvider.setShowSearchButton(true);

    final hint =
        provider.selectedLibraryActivityTypeEnum == LibraryActivityTypeEnum.crop
        ? _cropHint(l10n)
        : _livestockHint(l10n);

    if (mainProvider.searchBarHintText != hint) {
      mainProvider.setSearchBarHintText(hint);
    }

    if (clearQuery) {
      // evita que al cambiar de tab se quede el texto anterior
      mainProvider.searchBarController.clear();
      provider.setSearchQuery('');
    }
  }

  String _cropHint(AppLocalizations l10n) {
    // ✅ depende del sub-tab interno de CropScreen
    if (provider.selectedCropSection.name == 'pests') {
      return l10n.libraryCropSearchPestCropHintText;
    }
    // OJO: aquí usa el key correcto para enfermedades de cultivo
    return l10n.libraryCropSearchDiseaseCropHintText;
  }

  String _livestockHint(AppLocalizations l10n) {
    switch (provider.selectedLivestockSection) {
      case LivestockSectionEnum.breed:
        return l10n.libraryLivestockSearchLivestockBreedsHintText;
      case LivestockSectionEnum.pastures:
        return l10n.libraryLivestockSearchLivestockPasturesHintText;
      case LivestockSectionEnum.parasites:
        return l10n.libraryLivestockSearchLivestockParasitesHintText;
      case LivestockSectionEnum.diseases:
        return l10n.libraryLivestockSearchLivestockDiseasesHintText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: provider,
      builder: (_, __) {
        return Scaffold(
          body: Column(
            children: [
              TabBar(
                controller: _tabController,
                labelColor: colorScheme.primary,
                unselectedLabelColor: colorScheme.onSurfaceVariant,
                labelStyle: theme.textTheme.labelLarge,
                unselectedLabelStyle: theme.textTheme.labelLarge,
                tabs: [
                  Tab(text: l10n.libraryCropTabLabel),
                  Tab(text: l10n.libraryLivestockTabLabel),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.paddingBody,
                  ),
                  child: TabBarView(
                    controller: _tabController,
                    children: const [CropScreen(), LivestockScreen()],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
            ],
          ),
        );
      },
    );
  }
}
