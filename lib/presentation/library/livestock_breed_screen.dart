import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/order_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/ordering_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/library_card_widget.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class LivestockBreedScreen extends StatefulWidget {
  const LivestockBreedScreen({super.key});

  @override
  State<LivestockBreedScreen> createState() => _LivestockBreedScreenState();
}

class _LivestockBreedScreenState extends State<LivestockBreedScreen> {
  late final LibraryProvider provider;
  late final MainProvider mainProvider;
  OrderEnum livestockOrder = OrderEnum.asc;
  bool _isInit = true;

  @override
  void initState() {
    super.initState();
    provider = locator<LibraryProvider>();
    mainProvider = locator<MainProvider>();

    provider.addListener(_providerListener);

    _setupSearchCallback();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.fetchInitialData();
    });
  }

  void _setupSearchCallback() {
    mainProvider.searchBarController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    provider.setSearchQuery(mainProvider.searchBarController.text);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final l10n = AppLocalizations.of(context)!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          provider.setSearchBarHintText(l10n.libraryLivestockSearchLivestockBreedsHintText);
        }
      });
      _isInit = false;
    }
  }

  @override
  void dispose() {
    mainProvider.searchBarController.removeListener(_onSearchChanged);
    provider.removeListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mainProvider.showSearchBar) {
        mainProvider.setShowSearchBar(false);
      }
    });

    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    final status = provider.status;
    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;

    switch (status) {
      case LibraryStateEnum.loadingInitialData:
        notif.showLoading();
        break;

      case LibraryStateEnum.loaded:
      case LibraryStateEnum.processing:
        notif.hideLoading();
        break;

      case LibraryStateEnum.error:
        notif.hideLoading();
        notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
        break;

      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: provider,
      builder: (context, _) {
        if (provider.status == LibraryStateEnum.loadingInitialData ||
            provider.status == LibraryStateEnum.loading) {
          return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
        }

        final isProcessing = provider.status == LibraryStateEnum.processing;

        if (provider.livestock.isEmpty && !isProcessing) {
          return Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Center(
              child: Text(
                l10n.itemsNotFound,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final cards = provider.buildLivestockCards(context);

        return Column(
          children: [
            TabGroupWidget<int>(
              label: l10n.filterBy,
              scrollable: true,
              initialSelectedValue: provider.selectedPurposeId,
              onSelectionChange: (value) {
                provider.setPurposeFilter(value);
              },
              children: provider.purposes.map((purpose) {
                return TabGroupButtonWidget<int>(
                  label: purpose.name,
                  value: purpose.purposeId,
                  horizontalPadding: AppSpacing.md,
                );
              }).toList(),
            ),

            SizedBox(height: AppSpacing.sm),

            OrderingWidget(
              initialOrder: livestockOrder,
              onOrderChange: (value) {
                setState(() {
                  livestockOrder = value;
                  provider.setOrder(value);
                });
              },
            ),

            Stack(
              children: [
                if (!isProcessing)
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 0.75,
                    children: cards.map((model) {
                      return LibraryCardWidget(
                        title: model.title,
                        description: Text(model.description),
                        imageUrl: model.imageUrl,
                        isFavorite: model.isFavorite,
                        onFavoriteToggle: () => model.upsertFavorite(model.id),
                      );
                    }).toList(),
                  ),

                if (isProcessing)
                  Container(
                    color: Colors.white.withOpacity(0.5),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
