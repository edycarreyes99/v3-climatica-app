import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/widgets/grouped_selector_widget.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/farm/farm_screen.dart';
import 'package:v3_climatica_app/presentation/interest/interest_provider.dart';
import 'package:v3_climatica_app/presentation/main/main_screen.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class InterestScreen extends StatefulWidget {
  const InterestScreen({super.key});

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
    provider.loadData();

    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      // Only act when index change is finished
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

  void _providerListener() async {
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

  Future<void> _onContinuePressed() async {
    final crops = provider.selectedCrops;
    final livestock = provider.selectedBreeds;
    final pastures = provider.selectedPastures;
    final hasFarmData = provider.farms.isNotEmpty;

    final hasAnySelection =
        crops.isNotEmpty || livestock.isNotEmpty || pastures.isNotEmpty;

    if (!hasAnySelection) {
      await _showNoSelectionModal();
      return;
    }

    final success = await provider.updateUserInterest(hasFarmData);
    if (!success || !mounted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => hasFarmData
              ? const MainScreen()
              : const FarmScreen(lockScreen: true),
        ),
        (_) => false,
      );
    });
  }

  String _hintText(AppLocalizations l10n) {
    if (currentIndex == 0) return l10n.interestScreenSearchCrops;
    if (currentIndex == 1) return l10n.interestScreenSearchBreeds;
    return l10n.interestScreenSearchPastures;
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
      child: Column(
        children: [
          Expanded(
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
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: provider,
      builder: (_, __) {
        return AppPageWidget(
          scroll: false,
          padding: AppDimens.paddingPage,
          showBackButton: false,
          appBarTitle: l10n.interestScreenTitle,
          enableSearch: true,
          searchHintText: _hintText(l10n),
          searchController: _searchController,
          searchFocusNode: _searchFocusNode,
          onSearchChanged: (value) {
            setState(() => query = value);
          },
          onSearchClosed: () {
            setState(() => query = '');
            _searchController.clear();
            FocusScope.of(context).unfocus();
          },
          footerHeight: AppDimens.footerHeight,
          footerPadding: AppDimens.footerPadding,
          footer: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _onContinuePressed,
              child: Text(l10n.btnContinue),
            ),
          ),

          child: Column(
            children: [
              TabBar(
                controller: _tabController,
                labelColor: theme.colorScheme.onPrimary,
                unselectedLabelColor: theme.colorScheme.onSurface.withValues(
                  alpha: 0.7,
                ),
                indicator: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                labelStyle: AppTextStyles.bodyMedium(),
                unselectedLabelStyle: AppTextStyles.bodyMedium(),
                tabs: [
                  Tab(
                    text: selectedCrops.isNotEmpty
                        ? '${l10n.interestScreenCrops} (${selectedCrops.length})'
                        : l10n.interestScreenCrops,
                  ),
                  Tab(
                    text: selectedBreeds.isNotEmpty
                        ? '${l10n.interestScreenCattleBreed} (${selectedBreeds.length})'
                        : l10n.interestScreenCattleBreed,
                  ),
                  Tab(
                    text: selectedPastures.isNotEmpty
                        ? '${l10n.interestScreenPasture} (${selectedPastures.length})'
                        : l10n.interestScreenPasture,
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.sm),

              // Tab views
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildTab<CropModel>(
                      key: const ValueKey("crops"),
                      query: query,
                      list: provider.crops,
                      selected: selectedCrops,
                      onChanged: (v) async {
                        setState(() => selectedCrops = v);
                        final success = await provider.updateSelectedCrops(v);
                        if (!success && mounted) {
                          locator<NotificationService>().showSystemError(
                            l10n.unexpectedErrorOccurredTryAgainLater,
                          );
                        }
                      },
                      emptyMessage: l10n.interestScreennoCropFound,
                    ),
                    _buildTab<LivestockModel>(
                      key: const ValueKey("breeds"),
                      query: query,
                      list: provider.livestock,
                      selected: selectedBreeds,
                      onChanged: (v) async {
                        setState(() => selectedBreeds = v);
                        final success = await provider.updateSelectedLivestock(
                          v,
                        );
                        if (!success && mounted) {
                          locator<NotificationService>().showSystemError(
                            l10n.unexpectedErrorOccurredTryAgainLater,
                          );
                        }
                      },
                      emptyMessage: l10n.interestScreenNoLivestockFound,
                    ),
                    _buildTab<PastureModel>(
                      key: const ValueKey("pastures"),
                      query: query,
                      list: provider.pastures,
                      selected: selectedPastures,
                      onChanged: (v) async {
                        setState(() => selectedPastures = v);
                        final success = await provider.updateSelectedPastures(
                          v,
                        );
                        if (!success && mounted) {
                          locator<NotificationService>().showSystemError(
                            l10n.unexpectedErrorOccurredTryAgainLater,
                          );
                        }
                      },
                      emptyMessage: l10n.interestScreenNoPastureFound,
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
        );
      },
    );
  }
}
