import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/core/widgets/grouped_selector_widget.dart';
import 'package:v3_climatica_app/core/widgets/search_bar_floating_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/farm_production/farm_production_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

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

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String query = '';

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

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          query = '';
          _searchController.clear();
        });
      }
    });

    provider.addListener(_providerListener);
    provider.loadData();
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    _tabController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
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
    final l10n = AppLocalizations.of(context)!;

    return AnimatedBuilder(
      animation: provider,
      builder: (_, __) {
        return AppPageWidget(
          scroll: false,
          padding: EdgeInsets.zero,
          appBarTitle: l10n.farmProductionScreenTitle,
          enableSearch: false,
          footerHeight: null,
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: AppDimens.footerPadding,
                child: SearchBarFloatingWidget(
                  hintText: _hintForCurrentTab(l10n),
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  onChanged: (value) => setState(() => query = value),
                  showCloseButton: false,
                  onClose: () {
                    setState(() => query = '');
                    _searchController.clear();
                    FocusScope.of(context).unfocus();
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingBody,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _onAcceptPressed,
                    child: Text(l10n.acceptText),
                  ),
                ),
              ),
            ],
          ),
          child: Column(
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
                      label: selectedCrops.isNotEmpty
                          ? '${l10n.farmProductionScreenCrops} (${selectedCrops.length})'
                          : l10n.farmProductionScreenCrops,
                      value: 0,
                    ),
                    TabGroupButtonWidget<int>(
                      label: selectedBreeds.isNotEmpty
                          ? '${l10n.farmProductionScreenCattleBreed} (${selectedBreeds.length})'
                          : l10n.farmProductionScreenCattleBreed,
                      value: 1,
                    ),
                    TabGroupButtonWidget<int>(
                      label: selectedPastures.isNotEmpty
                          ? '${l10n.farmProductionScreenPasture} (${selectedPastures.length})'
                          : l10n.farmProductionScreenPasture,
                      value: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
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
                  style: AppTextStyles.bodyMediumBold(),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.farmProductionScreenNoSelectionDescription,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium(),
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
