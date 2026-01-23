import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/domain/models/market_price_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';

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
          footer: _buildFooter(context),
          footerPadding: EdgeInsets.zero,
          footerHeight: 70,
          footerSafeAreaBottom: false,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const SizedBox(height: 12),
              if (provider.status == MarketPriceDetailStatus.noData)
                Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: Text(
                    l10n.marketPriceScreenNoData,
                    style: theme.textTheme.bodyLarge,
                  ),
                )
              else
                ...List.generate(provider.items.length, (i) {
                  final item = provider.items[i];
                  final isExpanded = expanded[i] ?? true;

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

  Widget _buildFooter(BuildContext context) {
    return Center(
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.60,
        child: SvgPicture.asset(AppSvg.magaGT, fit: BoxFit.fitWidth),
      ),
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

    final markets = _collectMarkets(item);
    final latest = item.marketDate.isNotEmpty ? item.marketDate.first : null;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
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
          const SizedBox(height: 12),
          Text(
            l10n.marketPriceScreenPricePer(item.measure),
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 12),
          if (latest != null)
            _LatestPriceRow(l10n: l10n, markets: markets, latest: latest),
          const SizedBox(height: 10),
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
                  const SizedBox(width: 8),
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
          if (isExpanded) ...[
            const SizedBox(height: 8),
            MarketHistoryTable(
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

class _LatestPriceRow extends StatelessWidget {
  const _LatestPriceRow({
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

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: markets.take(2).map((m) {
          final price = _findPrice(latest, m);
          return Expanded(
            child: Column(
              children: [
                Text(
                  m, // 🔸 esto viene del API, no se traduce
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  price == null
                      ? l10n.marketPriceScreenNoPrice
                      : l10n.marketPriceScreenCurrency(price),
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  num? _findPrice(MarketPriceDateModel d, String market) {
    for (final v in d.variantData) {
      if (v.market == market) return v.price;
    }
    return null;
  }
}

class MarketHistoryTable extends StatelessWidget {
  const MarketHistoryTable({
    super.key,
    required this.l10n,
    required this.marketDates,
    required this.markets,
  });

  final AppLocalizations l10n;
  final List<MarketPriceDateModel> marketDates;
  final List<String> markets;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cols = markets.take(2).toList();

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.onSurface.withAlpha(6)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: Column(
        children: [
          _HeaderRow(l10n: l10n, cols: cols),
          const SizedBox(height: 8),
          ...List.generate(marketDates.length, (i) {
            final d = marketDates[i];
            return _DataRow(
              date: _fmtDate(d.createdAt),
              c1: _priceText(_findPrice(d, cols.isNotEmpty ? cols[0] : '')),
              c2: _priceText(_findPrice(d, cols.length > 1 ? cols[1] : '')),
              showDivider: i != marketDates.length - 1,
            );
          }),
        ],
      ),
    );
  }

  num? _findPrice(MarketPriceDateModel d, String market) {
    for (final v in d.variantData) {
      if (v.market == market) return v.price;
    }
    return null;
  }

  String _priceText(num? v) {
    if (v == null) return l10n.marketPriceScreenNoPrice;
    return l10n.marketPriceScreenCurrency(v);
  }

  String _fmtDate(String s) {
    if (s.length < 10) return s;
    final y = s.substring(0, 4);
    final m = s.substring(5, 7);
    final d = s.substring(8, 10);
    final yy = y.substring(2, 4);
    return '$d/$m/$yy';
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.l10n, required this.cols});

  final AppLocalizations l10n;
  final List<String> cols;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final headerStyle = theme.textTheme.bodyMedium!.copyWith(
      fontWeight: FontWeight.w700,
    );

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(l10n.marketPriceScreenDate, style: headerStyle),
        ),
        Expanded(
          flex: 2,
          child: Text(
            cols.isNotEmpty ? cols[0] : '',
            style: headerStyle,
            textAlign: TextAlign.center,
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            cols.length > 1 ? cols[1] : '',
            style: headerStyle,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _DataRow extends StatelessWidget {
  const _DataRow({
    required this.date,
    required this.c1,
    required this.c2,
    required this.showDivider,
  });

  final String date;
  final String c1;
  final String c2;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final textStyle = theme.textTheme.bodyMedium;
    final dividerColor = theme.colorScheme.onSurface.withAlpha(10);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            children: [
              Expanded(flex: 2, child: Text(date, style: textStyle)),
              Expanded(
                flex: 2,
                child: Text(c1, style: textStyle, textAlign: TextAlign.center),
              ),
              Expanded(
                flex: 2,
                child: Text(c2, style: textStyle, textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
        if (showDivider) Divider(height: 1, thickness: 1, color: dividerColor),
      ],
    );
  }
}
