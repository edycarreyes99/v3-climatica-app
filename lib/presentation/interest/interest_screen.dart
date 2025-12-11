import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/widgets/grouped_selector_widget.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/core/widgets/search_bar_floating_widget.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/interest/interest_provider.dart';
import 'package:v3_climatica_app/presentation/main/main_screen.dart';
import 'package:v3_climatica_app/presentation/farm/choose_farm_location_screen.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';

class InterestScreen extends StatefulWidget {
  const InterestScreen({super.key});

  @override
  State<InterestScreen> createState() => _InterestScreenState();
}

class _InterestScreenState extends State<InterestScreen> {
  int currentIndex = 0;
  bool showSearch = false;
  String query = "";

  List<CropModel> selectedCrops = [];
  List<LivestockModel> selectedBreeds = [];
  List<PastureModel> selectedPastures = [];

  late InterestProvider provider;

  @override
  void initState() {
    super.initState();
    provider = locator<InterestProvider>();
    provider.addListener(_providerListener);
    provider.loadData();
  }

  void _providerListener() async {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = notif.l10n;
    final status = provider.status;

    switch (status) {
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

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    super.dispose();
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

    if (success && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => hasFarmData
                ? const MainScreen()
                : const ChooseFarmLocationScreen(showSuccessModal: true),
          ),
          (_) => false,
        );
      });
    }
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
          footer: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _onContinuePressed,
              child: Text(l10n.btnContinue),
            ),
          ),
          child: Column(
            children: [
              SizedBox(
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.interestScreenTitle,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.search, size: 26),
                          onPressed: () {
                            setState(() {
                              showSearch = true;
                            });
                          },
                        ),
                      ],
                    ),
                    if (showSearch)
                      Positioned.fill(
                        child: SearchBarFloatingWidget(
                          hintText: currentIndex == 0
                              ? l10n.interestScreenSearchCrops
                              : currentIndex == 1
                              ? l10n.interestScreenSearchBreeds
                              : l10n.interestScreenSearchPastures,
                          onChanged: (value) {
                            setState(() {
                              query = value;
                            });
                          },
                          onClose: () {
                            setState(() {
                              showSearch = false;
                              query = "";
                            });
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _tabs(l10n),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: KeyedSubtree(
                    key: ValueKey(currentIndex),
                    child: _buildSection(currentIndex, l10n),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _tabButton(String title, int index, int count) {
    final bool active = currentIndex == index;
    final theme = Theme.of(context);

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            currentIndex = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active
                ? theme.colorScheme.primary
                : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            count > 0 ? "$title ($count)" : title,
            style: TextStyle(
              color: active
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurface.withValues(alpha: 0.7),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabs(AppLocalizations l10n) {
    return Row(
      children: [
        _tabButton(l10n.interestScreenCrops, 0, selectedCrops.length),
        const SizedBox(width: AppSpacing.sm),
        _tabButton(l10n.interestScreenCattleBreed, 1, selectedBreeds.length),
        const SizedBox(width: AppSpacing.sm),
        _tabButton(l10n.interestScreenPasture, 2, selectedPastures.length),
      ],
    );
  }

  Widget _buildSection(int index, AppLocalizations l10n) {
    switch (index) {
      case 0:
        return _buildTab<CropModel>(
          key: const ValueKey("crops"),
          hint: l10n.interestScreenSearchCrops,
          query: query,
          onQueryChanged: (v) => setState(() => query = v),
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
        );

      case 1:
        return _buildTab<LivestockModel>(
          key: const ValueKey("breeds"),
          hint: l10n.interestScreenSearchBreeds,
          query: query,
          onQueryChanged: (v) => setState(() => query = v),
          list: provider.livestock,
          selected: selectedBreeds,
          onChanged: (v) async {
            setState(() => selectedBreeds = v);

            final success = await provider.updateSelectedLivestock(v);
            if (!success && mounted) {
              locator<NotificationService>().showSystemError(
                l10n.unexpectedErrorOccurredTryAgainLater,
              );
            }
          },
          emptyMessage: l10n.interestScreenNoLivestockFound,
        );

      default:
        return _buildTab<PastureModel>(
          key: const ValueKey("pastures"),
          hint: l10n.interestScreenSearchPastures,
          query: query,
          onQueryChanged: (v) => setState(() => query = v),
          list: provider.pastures,
          selected: selectedPastures,
          onChanged: (v) async {
            setState(() => selectedPastures = v);

            final success = await provider.updateSelectedPastures(v);
            if (!success && mounted) {
              locator<NotificationService>().showSystemError(
                l10n.unexpectedErrorOccurredTryAgainLater,
              );
            }
          },
          emptyMessage: l10n.interestScreenNoPastureFound,
        );
    }
  }

  Widget _buildTab<T>({
    required Key key,
    required String hint,
    required String query,
    required List<T> list,
    required List<T> selected,
    required Function(List<T>) onChanged,
    required Function(String) onQueryChanged,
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
                    ? i.imageUrl
                    : (i is LivestockModel)
                    ? i.imageUrl
                    : (i as PastureModel).imageUrl;

                final isSvg = url.toLowerCase().endsWith(".svg");

                return CachedImageWidget(
                  path: url,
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
