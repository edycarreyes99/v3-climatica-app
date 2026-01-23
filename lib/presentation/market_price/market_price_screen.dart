import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/core/widgets/grouped_selector_widget.dart';
import 'package:v3_climatica_app/core/widgets/search_bar_floating_widget.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/market_price_detail/market_price_detail_screen.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'market_price_provider.dart';

class MarketPriceScreen extends StatefulWidget {
  const MarketPriceScreen({super.key});

  @override
  State<MarketPriceScreen> createState() => _MarketPriceScreenState();
}

class _MarketPriceScreenState extends State<MarketPriceScreen> {
  late final MarketPriceProvider provider;

  bool showSearch = false;
  String query = '';

  @override
  void initState() {
    super.initState();
    provider = locator<MarketPriceProvider>();
    provider.addListener(_providerListener);
    provider.loadCrops();
  }

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = notif.l10n;

    switch (provider.status) {
      case MarketPriceStatus.loading:
        notif.showLoading();
        break;

      case MarketPriceStatus.loaded:
        notif.hideLoading();
        break;

      case MarketPriceStatus.noInternet:
        notif.hideLoading();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notif.showValidationError(
            title: l10n.noInternet,
            message: l10n.noInternetMessage,
            button: l10n.accept,
          );
        });
        break;

      case MarketPriceStatus.error:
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
          scroll: false, // ✅ importante
          showAppBar: false,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),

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
                      hintText: 'Buscar cultivo',
                      onChanged: (value) => setState(() => query = value),
                      onClose: () => setState(() {
                        showSearch = false;
                        query = '';
                      }),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(l10n.marketPriceScreenTitle),
                  ),

            actions: showSearch
                ? []
                : [
                    IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: () => setState(() => showSearch = true),
                    ),
                  ],
          ),

          footer: _buildFooter(),
          footerPadding: EdgeInsets.zero,
          footerHeight: 80, // 🔥 prueba 44–56
          child: Stack(
            children: [
              Positioned.fill(
                child: GroupedSelectorWidget<CropModel>(
                  items: provider.crops,
                  searchText: query,
                  multiSelect: false,
                  emptyMessage: 'No se encontraron cultivos',
                  selectionColor: theme.colorScheme.primary,
                  getId: (c) => c.cropId.toString(),
                  getName: (c) => c.name,
                  getImage: (c) {
                    final url = c.iconUrl;
                    final isSvg = url.toLowerCase().endsWith('.svg');
                    return CachedImageWidget(
                      path: url,
                      width: isSvg ? 32 : 50,
                      height: isSvg ? 32 : 50,
                      fit: isSvg ? BoxFit.contain : BoxFit.cover,
                      svgScale: 0.55,
                    );
                  },
                  onSelectionChanged: (selected) {


                    final crop = selected.first;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MarketPriceDetailScreen(
                          homologation: crop.homologation!, 
                          cropName: crop.name,
                          cropIconUrl: crop.iconUrl,
                        ),
                      ),
                    );
                  },
                  groupSeparator: (_) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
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
      },
    );
  }

  Widget _buildFooter() {
    return Center(
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.60,
        child: SvgPicture.asset(AppSvg.magaGT, fit: BoxFit.fitWidth),
      ),
    );
  }
}
