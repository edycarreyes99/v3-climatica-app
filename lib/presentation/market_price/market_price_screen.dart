import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/core/widgets/grouped_selector_widget.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/market_price_detail/market_price_detail_screen.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/no_data_widget.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'market_price_provider.dart';

class MarketPriceScreen extends StatefulWidget {
  const MarketPriceScreen({super.key});

  @override
  State<MarketPriceScreen> createState() => _MarketPriceScreenState();
}

class _MarketPriceScreenState extends State<MarketPriceScreen> {
  late final MarketPriceProvider provider;
  late final FocusNode _searchFocus;
  late final TextEditingController _searchController;

  String query = '';

  @override
  void initState() {
    super.initState();

    _searchFocus = FocusNode();
    _searchController = TextEditingController();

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

      case MarketPriceStatus.idle:
        break;
    }
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    _searchFocus.dispose();
    _searchController.dispose();
    super.dispose();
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
          showAppBar: true,
          appBarTitle: l10n.marketPriceScreenTitle,
          enableSearch: true,
          searchHintText: l10n.marketPriceScreenSearchCrops,
          searchFocusNode: _searchFocus,
          searchController: _searchController,
          onSearchChanged: (value) {
            setState(() => query = value);
          },
          onSearchClosed: () {
            setState(() {
              query = '';
              _searchController.clear();
            });
          },
          footer: _buildFooter(),
          footerPadding: AppDimens.footerPadding,
          footerHeight: AppDimens.footerImagenHeight,
          child: _buildBody(context, l10n, theme),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    if (provider.status == MarketPriceStatus.idle ||
        provider.status == MarketPriceStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.status == MarketPriceStatus.noInternet) {
      return NoDataWidget(
        title: l10n.noInternet,
        message: l10n.noInternetMessage,
        messageRetry: l10n.retry,
        onRetry: provider.loadCrops,
      );
    }

    if (provider.status == MarketPriceStatus.error) {
      return NoDataWidget(
        title: l10n.marketPriceScreenErrorTitle,
        message: l10n.marketPriceScreenErrorMessage,
        messageRetry: l10n.retry,
        onRetry: provider.loadCrops,
      );
    }

    if (provider.crops.isEmpty) {
      return NoDataWidget(
        title: l10n.marketPriceScreenEmptyTitle,
        message: l10n.marketPriceScreenEmptyMessage,
        messageRetry: l10n.retry,
        onRetry: provider.loadCrops,
      );
    }

    return GroupedSelectorWidget<CropModel>(
      items: provider.crops,
      searchText: query,
      multiSelect: false,
      initialSelected: const [],
      emptyMessage: l10n.marketPriceScreenNoCropFound,
      selectionColor: theme.colorScheme.primary,
      getId: (i) => i.cropId.toString(),
      getName: (i) => i.name,
      getImage: (i) {
        final url = i.iconUrl;
        final isSvg = url.toLowerCase().endsWith('.svg');

        return CachedImageWidget(
          path: url,
          width: isSvg ? 32 : 50,
          height: isSvg ? 32 : 50,
          fit: isSvg ? BoxFit.contain : BoxFit.cover,
          svgScale: 0.55,
        );
      },
      onSelectionChanged: (list) {
        if (list.isEmpty) return;
        final crop = list.first;

        Navigator.of(context).push(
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
        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
        child: Divider(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
          thickness: 1,
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return SizedBox(
      width: double.infinity,
      child: SvgPicture.asset(AppSvg.magaGT, fit: BoxFit.fitWidth),
    );
  }
}
