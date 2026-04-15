import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/grouped_selector_widget.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/core/widgets/search_bar_floating_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/farm_onboarding/farm_onboarding_screen.dart';
import 'package:v3_climatica_app/presentation/interest/interest_provider.dart';
import 'package:v3_climatica_app/presentation/main/main_screen.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

enum InterestFlow { onboarding, editProfile, sowingDate }

enum InterestTab { crops, livestock, pastures }

class InterestScreen extends StatefulWidget {
  final InterestFlow flow;
  final InterestTab initialTab;
  final int? farmId;
  final bool showOnlyCrops;

  const InterestScreen({
    super.key,
    this.flow = InterestFlow.onboarding,
    this.initialTab = InterestTab.crops,
    this.farmId,
    this.showOnlyCrops = false,
  });

  @override
  State<InterestScreen> createState() => _InterestScreenState();
}

class _InterestScreenState extends State<InterestScreen>
    with SingleTickerProviderStateMixin {
  int currentIndex = 0;
  String query = "";

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  List<CropModel> selectedCrops = [];
  List<LivestockModel> selectedBreeds = [];
  List<PastureModel> selectedPastures = [];

  late final InterestProvider provider;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();

    provider = locator<InterestProvider>();
    provider.addListener(_providerListener);

    if (widget.flow == InterestFlow.sowingDate && widget.farmId != null) {
      provider.loadDataForFarm(widget.farmId!);
    } else {
      provider.loadData();
    }

    _tabController = TabController(
      length: widget.showOnlyCrops ? 1 : 3,
      vsync: this,
      initialIndex: widget.showOnlyCrops ? 0 : widget.initialTab.index,
    );

    currentIndex = widget.showOnlyCrops ? 0 : widget.initialTab.index;

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          currentIndex = _tabController.index;
          query = '';
          _searchController.clear();
        });
      }
    });
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = notif.l10n;

    switch (provider.status) {
      case InterestStatus.loading:
        notif.showLoading();
        break;

      case InterestStatus.loaded:
        notif.hideLoading();

        setState(() {
          selectedCrops = provider.selectedCrops;
          selectedBreeds = provider.selectedBreeds;
          selectedPastures = provider.selectedPastures;
        });
        break;

      case InterestStatus.error:
      case InterestStatus.validateError:
        notif.hideLoading();
        notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
        break;

      case InterestStatus.noInternet:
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

  String _hintText(AppLocalizations l10n) {
    if (currentIndex == 0) return l10n.interestScreenSearchCrops;
    if (currentIndex == 1) return l10n.interestScreenSearchBreeds;
    return l10n.interestScreenSearchPastures;
  }

  bool _hasAnySelection() =>
      selectedCrops.isNotEmpty ||
      selectedBreeds.isNotEmpty ||
      selectedPastures.isNotEmpty;

  Future<void> _onContinuePressed() async {
    final l10n = AppLocalizations.of(context)!;

    if (!_hasAnySelection()) {
      await _showNoSelectionModal();
      return;
    }

    if (widget.flow == InterestFlow.editProfile ||
        widget.flow == InterestFlow.sowingDate) {
      final okCrops = await provider.updateSelectedCrops(selectedCrops);
      final okLive = await provider.updateSelectedLivestock(selectedBreeds);
      final okPast = await provider.updateSelectedPastures(selectedPastures);

      if (!(okCrops && okLive && okPast)) {
        locator<NotificationService>().showSystemError(
          l10n.unexpectedErrorOccurredTryAgainLater,
        );
        return;
      }

      final success = await provider.syncInterestOnly();
      if (!success || !mounted) return;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pop(true);
      });
      return;
    }

    final hasFarmData = provider.farms.isNotEmpty;

    final success = await provider.updateUserInterest(hasFarmData);
    if (!success || !mounted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => hasFarmData
              ? const MainScreen()
              : const FarmOnboardingScreen(lockScreen: true),
        ),
        (_) => false,
      );
    });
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
          showBackButton: widget.flow == InterestFlow.editProfile ||
              widget.flow == InterestFlow.sowingDate,
          appBarTitle: l10n.interestScreenTitle,
          enableSearch: false,
          footerHeight: null,
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: AppDimens.footerPadding,
                child: SearchBarFloatingWidget(
                  hintText: _hintText(l10n),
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
                padding: AppDimens.footerPadding,
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _onContinuePressed,
                    child: Text(
                      widget.flow == InterestFlow.editProfile ||
                                  widget.flow == InterestFlow.sowingDate
                          ? l10n.acceptText
                          : l10n.btnContinue,
                    ),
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
                  initialSelectedValue: currentIndex,
                  onSelectionChange: (value) {
                    _tabController.animateTo(value);
                    setState(() => currentIndex = value);
                  },
                  children: [
                    TabGroupButtonWidget<int>(
                      label: selectedCrops.isNotEmpty
                          ? '${l10n.interestScreenCrops} (${selectedCrops.length})'
                          : l10n.interestScreenCrops,
                      value: 0,
                    ),
                    if (!widget.showOnlyCrops) ...[
                      TabGroupButtonWidget<int>(
                        label: selectedBreeds.isNotEmpty
                            ? '${l10n.interestScreenCattleBreed} (${selectedBreeds.length})'
                            : l10n.interestScreenCattleBreed,
                        value: 1,
                      ),
                      TabGroupButtonWidget<int>(
                        label: selectedPastures.isNotEmpty
                            ? '${l10n.interestScreenPasture} (${selectedPastures.length})'
                            : l10n.interestScreenPasture,
                        value: 2,
                      ),
                    ],
                  ],
                ),
              ),
              // --------------------------------------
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
                      emptyMessage: l10n.interestScreennoCropFound,
                      onChanged: (v) async {
                        setState(() => selectedCrops = v);

                        if (widget.flow == InterestFlow.onboarding) {
                          final ok = await provider.updateSelectedCrops(v);
                          if (!ok && mounted) {
                            locator<NotificationService>().showSystemError(
                              l10n.unexpectedErrorOccurredTryAgainLater,
                            );
                          }
                        }
                      },
                    ),
                    if (!widget.showOnlyCrops) ...[
                      _buildTab<LivestockModel>(
                        key: const ValueKey("breeds"),
                        query: query,
                        list: provider.livestock,
                        selected: selectedBreeds,
                        emptyMessage: l10n.interestScreenNoLivestockFound,
                        onChanged: (v) async {
                          setState(() => selectedBreeds = v);

                          if (widget.flow == InterestFlow.onboarding) {
                            final ok = await provider.updateSelectedLivestock(v);
                            if (!ok && mounted) {
                              locator<NotificationService>().showSystemError(
                                l10n.unexpectedErrorOccurredTryAgainLater,
                              );
                            }
                          }
                        },
                      ),
                      _buildTab<PastureModel>(
                        key: const ValueKey("pastures"),
                        query: query,
                        list: provider.pastures,
                        selected: selectedPastures,
                        emptyMessage: l10n.interestScreenNoPastureFound,
                        onChanged: (v) async {
                          setState(() => selectedPastures = v);

                          if (widget.flow == InterestFlow.onboarding) {
                            final ok = await provider.updateSelectedPastures(v);
                            if (!ok && mounted) {
                              locator<NotificationService>().showSystemError(
                                l10n.unexpectedErrorOccurredTryAgainLater,
                              );
                            }
                          }
                        },
                      ),
                    ],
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
      builder: (_) => Dialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius),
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
                l10n.interestNoSelectionTitle,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.interestNoSelectionButton),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                l10n.interestNoSelectionDescription,
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
