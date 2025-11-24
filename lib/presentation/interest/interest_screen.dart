import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/utils/modals.dart';
import 'package:v3_climatica_app/core/widgets/grouped_selector_widget.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/core/widgets/search_bar_floating_widget.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/interest/interest_screen_provider.dart';
import 'package:v3_climatica_app/presentation/main_screen.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class InterestScreen extends StatefulWidget {
  const InterestScreen({super.key});

  @override
  State<InterestScreen> createState() => _InterestScreenState();
}

class _InterestScreenState extends State<InterestScreen> {
  int currentIndex = 0;

  bool showSearch = false;

  String cropQuery = "";
  String breedQuery = "";
  String pastureQuery = "";

  List<CropModel> selectedCrops = [];
  List<LivestockModel> selectedBreeds = [];
  List<PastureModel> selectedPastures = [];

  late InterestScreenProvider provider;

  @override
  void initState() {
    super.initState();
    provider = locator<InterestScreenProvider>();
    provider.loadData();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: provider,
      builder: (_, __) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.status == InterestStatus.loaded) {
          selectedCrops = provider.selectedCrops;
          selectedBreeds = provider.selectedBreeds;
          selectedPastures = provider.selectedPastures;
        }

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    // ---------- TITLE + SEARCH BUTTON ----------
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.interestScreenTitle,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),

                          // Search icon (top-right)
                          IconButton(
                            icon: const Icon(Icons.search, size: 26),
                            onPressed: () {
                              setState(() => showSearch = !showSearch);
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.sm),
                    _tabs(l10n),
                    const SizedBox(height: AppSpacing.sm),

                    // ---------- CONTENT ----------
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: KeyedSubtree(
                          key: ValueKey(currentIndex),
                          child: _buildSection(currentIndex, l10n),
                        ),
                      ),
                    ),

                    // ---------- BUTTON CONTINUE ----------
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 55),
                        ),
                        onPressed: () async {
                          final crops = provider.selectedCrops;
                          final livestock = provider.selectedBreeds;
                          final pastures = provider.selectedPastures;

                          final hasAnySelection =
                              crops.isNotEmpty ||
                              livestock.isNotEmpty ||
                              pastures.isNotEmpty;

                          if (!hasAnySelection) {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) {
                                return AlertDialog(
                                  title: Text(l10n.warning),
                                  content: Text(
                                    l10n.interestScreenNoSelectionWarning,
                                  ),
                                  actions: [
                                    TextButton(
                                      child: Text(l10n.btnCancel),
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                    ),
                                    TextButton(
                                      child: Text(l10n.accept),
                                      onPressed: () => Navigator.pop(ctx, true),
                                    ),
                                  ],
                                );
                              },
                            );

                            if (confirm != true) {
                              return;
                            }
                          }

                          showLoadingModal(
                            context: context,
                            message: l10n.loadingMessage,
                          );

                          final success = await provider.updateUserInterest();

                          hideLoadingModal(context: context);

                          if (!success && mounted) {
                            showErrorModal(
                              context: context,
                              title: AppLocalizations.of(
                                context,
                              )!.unexpectedErrorOccurredTryAgainLater,
                            );
                            return;
                          }

                          if (mounted) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => MainScreen()),
                            );
                          }
                        },
                        child: Text(l10n.btnContinue),
                      ),
                    ),
                  ],
                ),

                // ---------------- FLOATING SEARCH BAR ----------------
                if (showSearch)
                  Positioned(
                    top: 60,
                    left: 16,
                    right: 16,
                    child: SearchBarFloatingWidget(
                      hintText: currentIndex == 0
                          ? l10n.interestScreenSearchCrops
                          : currentIndex == 1
                          ? l10n.interestScreenSearchBreeds
                          : l10n.interestScreenSearchPastures,
                      onChanged: (value) {
                        setState(() {
                          if (currentIndex == 0) cropQuery = value;
                          if (currentIndex == 1) breedQuery = value;
                          if (currentIndex == 2) pastureQuery = value;
                        });
                      },
                      onClose: () {
                        setState(() {
                          showSearch = false;
                          cropQuery = "";
                          breedQuery = "";
                          pastureQuery = "";
                        });
                      },
                    ),
                  ),
              ],
            ),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _tabButton(l10n.interestScreenCrops, 0, selectedCrops.length),
          const SizedBox(width: 8),
          _tabButton(l10n.interestScreenCattleBreed, 1, selectedBreeds.length),
          const SizedBox(width: 8),
          _tabButton(l10n.interestScreenPasture, 2, selectedPastures.length),
        ],
      ),
    );
  }

  Widget _buildSection(int index, AppLocalizations l10n) {
    switch (index) {
      case 0:
        return _buildTab<CropModel>(
          key: const ValueKey("crops"),
          hint: l10n.interestScreenSearchCrops,
          query: cropQuery,
          onQueryChanged: (v) => setState(() => cropQuery = v),
          list: provider.crops,
          selected: selectedCrops,
          onChanged: (v) async {
            setState(() => selectedCrops = v);

            final success = await provider.updateSelectedCrops(v);

            if (!success && mounted) {
              showErrorModal(
                context: context,
                title: l10n.unexpectedErrorOccurredTryAgainLater,
              );
            }
          },
          emptyMessage: l10n.interestScreennoCropFound,
        );

      case 1:
        return _buildTab<LivestockModel>(
          key: const ValueKey("breeds"),
          hint: l10n.interestScreenSearchBreeds,
          query: breedQuery,
          onQueryChanged: (v) => setState(() => breedQuery = v),
          list: provider.livestock,
          selected: selectedBreeds,
          onChanged: (v) async {
            setState(() => selectedBreeds = v);

            final success = await provider.updateSelectedLivestock(v);

            if (!success && mounted) {
              showErrorModal(
                context: context,
                title: l10n.unexpectedErrorOccurredTryAgainLater,
              );
            }
          },
          emptyMessage: l10n.interestScreenNoLivestockFound,
        );

      default:
        return _buildTab<PastureModel>(
          key: const ValueKey("pastures"),
          hint: l10n.interestScreenSearchPastures,
          query: pastureQuery,
          onQueryChanged: (v) => setState(() => pastureQuery = v),
          list: provider.pastures,
          selected: selectedPastures,
          onChanged: (v) async {
            setState(() => selectedPastures = v);

            final success = await provider.updateSelectedPastures(v);

            if (!success && mounted) {
              showErrorModal(
                context: context,
                title: l10n.unexpectedErrorOccurredTryAgainLater,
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
}
