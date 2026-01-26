import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/market_price_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';

class MarketHistoryTableWidget extends StatelessWidget {
  const MarketHistoryTableWidget({
    super.key,
    required this.l10n,
    required this.marketDates,
    required this.markets,
    this.maxBodyHeight = 260,
  });

  final AppLocalizations l10n;
  final List<MarketPriceDateModel> marketDates;
  final List<String> markets;
  final double maxBodyHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final filteredMarkets = _filterMarketsWithData(markets, marketDates);
    if (filteredMarkets.isEmpty) return const SizedBox.shrink();

    final today = _todayIso();
    final hasToday = marketDates.any((d) => d.createdAt == today);

    final isSingle = filteredMarkets.length == 1;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.onSurface.withAlpha(6)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: Column(
        children: [
          // ✅ HEADER
          isSingle
              ? _HeaderRowSingle(l10n: l10n, market: filteredMarkets.first)
              : _HeaderRowDynamic(
                  l10n: l10n,
                  markets: filteredMarkets,
                  dateColWidth: 92,
                  marketColWidth: 110,
                ),

          const SizedBox(height: 8),

          // ✅ BODY (scroll vertical)
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxBodyHeight),
            child: SingleChildScrollView(
              child: isSingle
                  ? Column(
                      children: List.generate(marketDates.length, (i) {
                        final d = marketDates[i];
                        final isHighlight = hasToday && (d.createdAt == today);

                        return _DataRowSingle(
                          date: _fmtDate(d.createdAt),
                          market: filteredMarkets.first,
                          dateModel: d,
                          isHighlight: isHighlight,
                          showDivider: i != marketDates.length - 1,
                        );
                      }),
                    )
                  : _BodyDynamicScrollable(
                      l10n: l10n,
                      markets: filteredMarkets,
                      marketDates: marketDates,
                      todayIso: today,
                      hasToday: hasToday,
                      maxBodyHeight: maxBodyHeight,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- helpers ----------------

  List<String> _filterMarketsWithData(
    List<String> markets,
    List<MarketPriceDateModel> dates,
  ) {
    return markets.where((market) {
      return dates.any((d) => d.variantData.any((v) => v.market == market));
    }).toList();
  }

  String _todayIso() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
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

/// ✅ Header para 1 market: ocupa TODO el ancho, 2 columnas flex
class _HeaderRowSingle extends StatelessWidget {
  const _HeaderRowSingle({required this.l10n, required this.market});

  final AppLocalizations l10n;
  final String market;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final headerStyle = theme.textTheme.bodyMedium?.copyWith(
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
          child: Text(market, style: headerStyle, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

/// ✅ Row para 1 market: ocupa TODO el ancho, 2 columnas flex (sin huecos)
class _DataRowSingle extends StatelessWidget {
  const _DataRowSingle({
    required this.date,
    required this.market,
    required this.dateModel,
    required this.isHighlight,
    required this.showDivider,
  });

  final String date;
  final String market;
  final MarketPriceDateModel dateModel;
  final bool isHighlight;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final baseStyle = theme.textTheme.bodyMedium;
    final highlightStyle = baseStyle?.copyWith(fontWeight: FontWeight.w700);
    final dividerColor = theme.colorScheme.onSurface.withAlpha(10);

    final price = _findPrice(dateModel, market);
    final priceText = price == null
        ? AppLocalizations.of(context)!.marketPriceScreenNoPrice
        : AppLocalizations.of(context)!.marketPriceScreenCurrency(price);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  date,
                  style: isHighlight ? highlightStyle : baseStyle,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  priceText,
                  style: isHighlight ? highlightStyle : baseStyle,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
        if (showDivider) Divider(height: 1, thickness: 1, color: dividerColor),
      ],
    );
  }

  num? _findPrice(MarketPriceDateModel d, String market) {
    for (final v in d.variantData) {
      if (v.market == market) return v.price;
    }
    return null;
  }
}

/// ✅ Mantiene tu modo dinámico (2+ markets) tal cual, con scroll horizontal si hace falta
class _BodyDynamicScrollable extends StatelessWidget {
  const _BodyDynamicScrollable({
    required this.l10n,
    required this.markets,
    required this.marketDates,
    required this.todayIso,
    required this.hasToday,
    required this.maxBodyHeight,
  });

  final AppLocalizations l10n;
  final List<String> markets;
  final List<MarketPriceDateModel> marketDates;
  final String todayIso;
  final bool hasToday;
  final double maxBodyHeight;

  @override
  Widget build(BuildContext context) {
    const dateColWidth = 92.0;
    const marketColWidth = 110.0;

    final tableMinWidth = dateColWidth + (markets.length * marketColWidth);

    return LayoutBuilder(
      builder: (context, constraints) {
        final minWidth = tableMinWidth < constraints.maxWidth
            ? constraints.maxWidth
            : tableMinWidth;

        Widget wrapHorizontal(Widget child) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: minWidth),
              child: child,
            ),
          );
        }

        final body = Column(
          children: List.generate(marketDates.length, (i) {
            final d = marketDates[i];
            final isHighlight = hasToday && (d.createdAt == todayIso);

            return _DataRowDynamic(
              l10n: l10n,
              date: _fmtDate(d.createdAt),
              markets: markets,
              dateModel: d,
              isHighlight: isHighlight,
              showDivider: i != marketDates.length - 1,
              dateColWidth: dateColWidth,
              marketColWidth: marketColWidth,
            );
          }),
        );

        return wrapHorizontal(body);
      },
    );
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

class _HeaderRowDynamic extends StatelessWidget {
  const _HeaderRowDynamic({
    required this.l10n,
    required this.markets,
    required this.dateColWidth,
    required this.marketColWidth,
  });

  final AppLocalizations l10n;
  final List<String> markets;
  final double dateColWidth;
  final double marketColWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final headerStyle = theme.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w700,
    );

    return Row(
      children: [
        SizedBox(
          width: dateColWidth,
          child: Text(l10n.marketPriceScreenDate, style: headerStyle),
        ),
        for (final m in markets)
          SizedBox(
            width: marketColWidth,
            child: Text(m, style: headerStyle, textAlign: TextAlign.center),
          ),
      ],
    );
  }
}

class _DataRowDynamic extends StatelessWidget {
  const _DataRowDynamic({
    required this.l10n,
    required this.date,
    required this.markets,
    required this.dateModel,
    required this.isHighlight,
    required this.showDivider,
    required this.dateColWidth,
    required this.marketColWidth,
  });

  final AppLocalizations l10n;
  final String date;
  final List<String> markets;
  final MarketPriceDateModel dateModel;
  final bool isHighlight;
  final bool showDivider;
  final double dateColWidth;
  final double marketColWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final baseStyle = theme.textTheme.bodyMedium;
    final highlightStyle = baseStyle?.copyWith(fontWeight: FontWeight.w700);
    final dividerColor = theme.colorScheme.onSurface.withAlpha(10);

    String priceText(num? v) {
      if (v == null) return l10n.marketPriceScreenNoPrice;
      return l10n.marketPriceScreenCurrency(v);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            children: [
              SizedBox(
                width: dateColWidth,
                child: Text(
                  date,
                  style: isHighlight ? highlightStyle : baseStyle,
                ),
              ),
              for (final m in markets)
                SizedBox(
                  width: marketColWidth,
                  child: Text(
                    priceText(_findPrice(dateModel, m)),
                    style: isHighlight ? highlightStyle : baseStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
        if (showDivider) Divider(height: 1, thickness: 1, color: dividerColor),
      ],
    );
  }

  num? _findPrice(MarketPriceDateModel d, String market) {
    for (final v in d.variantData) {
      if (v.market == market) return v.price;
    }
    return null;
  }
}
