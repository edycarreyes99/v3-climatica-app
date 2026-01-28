import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/core/widgets/grouped_selector_widget.dart';
import 'package:v3_climatica_app/core/widgets/search_bar_floating_widget.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/farm_production/farm_production_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class FarmProductionResult {
  final List<CropModel> crops;
  final List<LivestockModel> livestock;
  final List<PastureModel> pastures;

  const FarmProductionResult({
    required this.crops,
    required this.livestock,
    required this.pastures,
  });
}

class FarmProductionScreen extends StatefulWidget {
  final List<CropModel> crops;
  final List<LivestockModel> livestock;
  final List<PastureModel> pastures;

  const FarmProductionScreen({
    super.key,
    required this.crops,
    required this.livestock,
    required this.pastures,
  });

  @override
  State<FarmProductionScreen> createState() => _FarmProductionScreenState();
}

class _FarmProductionScreenState extends State<FarmProductionScreen>
    with SingleTickerProviderStateMixin {
  late final FarmProductionProvider provider;

  late final TabController _tabController;

  late final FocusNode _searchFocus;
  bool showSearch = false;
  String query = '';

  // Selecciones locales (NO guardamos aquí, solo devolvemos)
  List<CropModel> selectedCrops = [];
  List<LivestockModel> selectedBreeds = [];
  List<PastureModel> selectedPastures = [];

  @override
  void initState() {
    super.initState();
    provider = locator<FarmProductionProvider>();

    provider.updateSelectedCrops(widget.crops);
    provider.updateSelectedLivestock(widget.livestock);
    provider.updateSelectedPastures(widget.pastures);

    _tabController = TabController(length: 3, vsync: this);
    _searchFocus = FocusNode();

    provider.addListener(_providerListener);
    provider.loadData();
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    _tabController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _providerListener() async {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = notif.l10n;
    final status = provider.status;

    switch (status) {
      case FarmProductionStatus.loading:
        notif.showLoading();
        break;

      case FarmProductionStatus.loaded:
        notif.hideLoading();
        setState(() {
          selectedCrops = List.from(provider.selectedCrops);
          selectedBreeds = List.from(provider.selectedBreeds);
          selectedPastures = List.from(provider.selectedPastures);
        });
        break;

      case FarmProductionStatus.error:
        notif.hideLoading();
        notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
        break;

      case FarmProductionStatus.noInternet:
        notif.hideLoading();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notif.showValidationError(
            title: l10n.noInternet,
            message: l10n.noInternetMessage,
            button: l10n.accept,
          );
        });
        break;

      default:
        break;
    }
  }

  String _hintForCurrentTab(AppLocalizations l10n) {
    final i = _tabController.index;
    if (i == 0) return l10n.farmProductionScreenSearchCrops;
    if (i == 1) return l10n.farmProductionScreenSearchBreeds;
    return l10n.farmProductionScreenSearchPastures;
  }

  void _openSearch() {
    setState(() => showSearch = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  void _closeSearch() {
    setState(() {
      showSearch = false;
      query = '';
    });
  }

  void _onAcceptPressed() async {
    final hasAnySelection =
        selectedCrops.isNotEmpty ||
        selectedBreeds.isNotEmpty ||
        selectedPastures.isNotEmpty;

    if (!hasAnySelection) {
      await _showNoSelectionModal();
      return;
    }

    Navigator.of(context).pop<FarmProductionResult>(
      FarmProductionResult(
        crops: selectedCrops,
        livestock: selectedBreeds,
        pastures: selectedPastures,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: provider,
      builder: (_, __) {
        return AppPageWidget(
          scroll: false,
          showAppBar: false,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),

          // ✅ AppBar estilo MarketPrice (buscador flotante)
          customAppBar: AppBar(
            backgroundColor: theme.scaffoldBackgroundColor,
            elevation: 0,
            automaticallyImplyLeading: !showSearch,
            leading: showSearch ? const SizedBox.shrink() : null,
            leadingWidth: showSearch ? 0 : null,
            title: showSearch
                ? SizedBox(
                    width: double.infinity,
                    child: SearchBarFloatingWidget(
                      focusNode: _searchFocus,
                      hintText: _hintForCurrentTab(l10n),
                      onChanged: (value) => setState(() => query = value),
                      onClose: _closeSearch,
                    ),
                  )
                : Text(
                    l10n.farmProductionScreenTitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
            actions: showSearch
                ? []
                : [
                    IconButton(
                      icon: const Icon(Icons.search, size: 26),
                      onPressed: _openSearch,
                    ),
                  ],
          ),

          // ✅ Botón Aceptar abajo (footer)
          footer: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _onAcceptPressed,
              child: Text(l10n.accept),
            ),
          ),

          child: Column(
            children: [
              // ✅ Tabs estilo Forecast (TabBar)
              TabBar(
                controller: _tabController,
                labelColor: colorScheme.primary,
                unselectedLabelColor: colorScheme.onSurfaceVariant,
                labelStyle: theme.textTheme.labelLarge,
                unselectedLabelStyle: theme.textTheme.labelLarge,
                onTap: (_) {
                  // al cambiar de tab, mantenemos el query (si querés resetearlo, hacelo aquí)
                  setState(() {});
                },
                tabs: [
                  Tab(
                    text: selectedCrops.isNotEmpty
                        ? '${l10n.farmProductionScreenCrops} (${selectedCrops.length})'
                        : l10n.farmProductionScreenCrops,
                  ),
                  Tab(
                    text: selectedBreeds.isNotEmpty
                        ? '${l10n.farmProductionScreenCattleBreed} (${selectedBreeds.length})'
                        : l10n.farmProductionScreenCattleBreed,
                  ),
                  Tab(
                    text: selectedPastures.isNotEmpty
                        ? '${l10n.farmProductionScreenPasture} (${selectedPastures.length})'
                        : l10n.farmProductionScreenPasture,
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.sm),

              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildTab<CropModel>(
                      key: const ValueKey("crops"),
                      query: query,
                      list: provider.crops,
                      selected: selectedCrops,
                      emptyMessage: l10n.farmProductionScreenNoCropFound,
                      onChanged: (v) => setState(() => selectedCrops = v),
                    ),
                    _buildTab<LivestockModel>(
                      key: const ValueKey("breeds"),
                      query: query,
                      list: provider.livestock,
                      selected: selectedBreeds,
                      emptyMessage: l10n.farmProductionScreenNoLivestockFound,
                      onChanged: (v) => setState(() => selectedBreeds = v),
                    ),
                    _buildTab<PastureModel>(
                      key: const ValueKey("pastures"),
                      query: query,
                      list: provider.pastures,
                      selected: selectedPastures,
                      emptyMessage: l10n.farmProductionScreenNoPastureFound,
                      onChanged: (v) => setState(() => selectedPastures = v),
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

  Widget _buildTab<T>({
    required Key key,
    required String query,
    required List<T> list,
    required List<T> selected,
    required Function(List<T>) onChanged,
    required String emptyMessage,
  }) {
    final theme = Theme.of(context);

    return Container(
      key: key,
      child: GroupedSelectorWidget<T>(
        items: list,
        searchText: query,
        multiSelect: true,
        initialSelected: selected,
        emptyMessage: emptyMessage,
        selectionColor: theme.colorScheme.primary,

        getId: (i) {
          if (i is CropModel) return i.cropId.toString();
          if (i is LivestockModel) return i.livestockId.toString();
          if (i is PastureModel) return i.pastureId.toString();
          return "0";
        },

        getName: (i) {
          if (i is CropModel) return i.name;
          if (i is LivestockModel) return i.name;
          if (i is PastureModel) return i.name;
          return "";
        },

        getImage: (i) {
          final url = (i is CropModel)
              ? i.iconUrl
              : (i is LivestockModel)
              ? i.iconUrl
              : (i as PastureModel).iconUrl;

          final isSvg = (url ?? '').toLowerCase().endsWith(".svg");

          return CachedImageWidget(
            path: url ?? '',
            width: isSvg ? 32 : 50,
            height: isSvg ? 32 : 50,
            fit: isSvg ? BoxFit.contain : BoxFit.cover,
            svgScale: 0.55,
          );
        },

        onSelectionChanged: onChanged,

        groupSeparator: (_) => Padding(
          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
          child: Divider(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
            thickness: 1,
          ),
        ),
      ),
    );
  }

  Future<void> _showNoSelectionModal() async {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return Dialog(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  AppSvg.interestRequired,
                  width: 260,
                  height: 160,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.farmProductionScreenNoSelectionTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.farmProductionScreenNoSelectionDescription,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.accept),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
