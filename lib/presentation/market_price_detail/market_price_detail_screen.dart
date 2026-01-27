import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/domain/models/market_price_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/market_price_detail/widgets/market_history_table_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/no_data_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

import 'market_price_detail_provider.dart';

class MarketPriceDetailScreen extends StatefulWidget {
  const MarketPriceDetailScreen({
    super.key,
    required this.homologation,
    required this.cropName,
    this.cropIconUrl,
  });

  final String homologation;
  final String cropName;
  final String? cropIconUrl;

  @override
  State<MarketPriceDetailScreen> createState() =>
      _MarketPriceDetailScreenState();
}

class _MarketPriceDetailScreenState extends State<MarketPriceDetailScreen> {
  late final MarketPriceDetailProvider provider;
  final Map<int, bool> expanded = {};

  @override
  void initState() {
    super.initState();
    provider = locator<MarketPriceDetailProvider>();
    provider.addListener(_providerListener);
    provider.load(widget.homologation);
  }

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = notif.l10n;

    switch (provider.status) {
      case MarketPriceDetailStatus.loading:
        notif.showLoading();
        break;

      case MarketPriceDetailStatus.loaded:
      case MarketPriceDetailStatus.noData:
        notif.hideLoading();
        break;

      case MarketPriceDetailStatus.noInternet:
        notif.hideLoading();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notif.showValidationError(
            title: l10n.noInternet,
            message: l10n.noInternetMessage,
            button: l10n.accept,
          );
        });
        break;

      case MarketPriceDetailStatus.error:
        notif.hideLoading();
        notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return AnimatedBuilder(
      animation: provider,
      builder: (_, __) {
        return AppPageWidget(
          scroll: false,
          showAppBar: false,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          customAppBar: AppBar(
            backgroundColor: theme.scaffoldBackgroundColor,
            elevation: 0,
            title: Text(l10n.marketPriceScreenTitle),
          ),
          footer: _buildFooter(),
          footerPadding: const EdgeInsets.symmetric(
            horizontal: 40,
            vertical: 6,
          ),
          footerHeight: 80,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const SizedBox(height: 12),
              if (provider.status == MarketPriceDetailStatus.noData)
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.60,
                  child: NoDataWidget(
                    title: l10n.marketPriceDetailScreenNoDataTitle,
                    message: l10n.marketPriceDetailScreenNoDataMessage,
                    messageRetry: l10n.retry,
                    onRetry: () => provider.load(widget.homologation),
                  ),
                )
              else if (provider.status == MarketPriceDetailStatus.error)
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.60,
                  child: NoDataWidget(
                    title: l10n.marketPriceDetailScreenErrorTitle,
                    message: l10n.marketPriceDetailScreenErrorMessage,
                    messageRetry: l10n.retry,
                    onRetry: () => provider.load(widget.homologation),
                  ),
                )
              else if (provider.status == MarketPriceDetailStatus.noInternet)
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.60,
                  child: NoDataWidget(
                    title: l10n.noInternet,
                    message: l10n.noInternetMessage,
                    messageRetry: l10n.retry,
                    onRetry: () => provider.load(widget.homologation),
                  ),
                )
              else
                ...List.generate(provider.items.length, (i) {
                  final item = provider.items[i];
                  final isExpanded = expanded[i] ?? false;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _VariantCard(
                      l10n: l10n,
                      item: item,
                      cropName: widget.cropName,
                      cropIconUrl: widget.cropIconUrl,
                      isExpanded: isExpanded,
                      onToggle: () => setState(() => expanded[i] = !isExpanded),
                    ),
                  );
                }),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFooter() {
    return SizedBox(
      width: double.infinity,
      child: SvgPicture.asset(AppSvg.magaGT, fit: BoxFit.fitWidth),
    );
  }
}

class _VariantCard extends StatelessWidget {
  const _VariantCard({
    required this.l10n,
    required this.item,
    required this.cropName,
    required this.cropIconUrl,
    required this.isExpanded,
    required this.onToggle,
  });

  final AppLocalizations l10n;
  final MarketPriceModel item;
  final String cropName;
  final String? cropIconUrl;
  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final allMarkets = _collectMarkets(item);
    final markets = filterMarketsWithData(allMarkets, item.marketDate);

    final latestDate = item.marketDate.isNotEmpty
        ? item.marketDate.first
        : null;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Header
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.cardColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: theme.primaryColor, width: 2),
                ),
                child: cropIconUrl == null
                    ? const Icon(Icons.local_florist)
                    : CachedImageWidget(
                        path: cropIconUrl!,
                        width: 32,
                        height: 32,
                        fit: BoxFit.contain,
                        svgScale: 0.6,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cropName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(item.presentation, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xs),

          Text(
            l10n.marketPriceScreenPricePer(item.measure),
            style: theme.textTheme.titleSmall,
          ),

          const SizedBox(height: AppSpacing.xs),

          if (latestDate != null && markets.isNotEmpty)
            _LatestPricesGrid(l10n: l10n, markets: markets, latest: latestDate),

          const SizedBox(height: AppSpacing.xs),

          // Toggle
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isExpanded
                        ? l10n.marketPriceScreenHideHistory
                        : l10n.marketPriceScreenShowHistory,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.orange,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.orange,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppColors.orange,
                  ),
                ],
              ),
            ),
          ),

          if (isExpanded && markets.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            MarketHistoryTableWidget(
              l10n: l10n,
              markets: markets,
              marketDates: item.marketDate,
            ),
          ],
        ],
      ),
    );
  }

  List<String> _collectMarkets(MarketPriceModel item) {
    final set = <String>{};
    for (final d in item.marketDate) {
      for (final v in d.variantData) {
        set.add(v.market);
      }
    }
    final list = set.toList()..sort();
    return list;
  }
}

List<String> filterMarketsWithData(
  List<String> markets,
  List<MarketPriceDateModel> dates,
) {
  return markets.where((market) {
    return dates.any((d) => d.variantData.any((v) => v.market == market));
  }).toList();
}

class _LatestPricesGrid extends StatelessWidget {
  const _LatestPricesGrid({
    required this.l10n,
    required this.markets,
    required this.latest,
  });

  final AppLocalizations l10n;
  final List<String> markets;
  final MarketPriceDateModel latest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (markets.isEmpty) return const SizedBox.shrink();

    if (markets.length == 1) {
      final m = markets.first;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: _LatestPriceCell(
            l10n: l10n,
            market: m,
            price: findPrice(latest, m),
          ),
        ),
      );
    }

    final chunks = chunk(markets, 2);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          for (int r = 0; r < chunks.length; r++) ...[
            Row(
              children: [
                for (final m in chunks[r])
                  Expanded(
                    child: _LatestPriceCell(
                      l10n: l10n,
                      market: m,
                      price: findPrice(latest, m),
                    ),
                  ),

                if (chunks[r].length == 1) const Expanded(child: SizedBox()),
              ],
            ),
            if (r != chunks.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _LatestPriceCell extends StatelessWidget {
  const _LatestPriceCell({
    required this.l10n,
    required this.market,
    required this.price,
  });

  final AppLocalizations l10n;
  final String market;
  final num? price;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          market,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          price == null
              ? l10n.marketPriceScreenNoPrice
              : l10n.marketPriceScreenCurrency(price!),
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

num? findPrice(MarketPriceDateModel d, String market) {
  for (final v in d.variantData) {
    if (v.market == market) return v.price;
  }
  return null;
}

List<List<T>> chunk<T>(List<T> list, int size) {
  if (size <= 0) return [list];
  final out = <List<T>>[];
  for (int i = 0; i < list.length; i += size) {
    out.add(list.sublist(i, i + size > list.length ? list.length : i + size));
  }
  return out;
}
