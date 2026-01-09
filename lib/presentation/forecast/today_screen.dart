// ========================= today_screen.dart =========================
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/forecast/forecast_provider.dart';
import 'package:v3_climatica_app/presentation/shared/models/climatica_card_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/climatica_card_info_widget.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final fp = locator<ForecastProvider>();

  late final WebViewController _webController;

  String? _lastHtmlLoaded;
  int? _lastFarmIdSeen;

  double _webHeight = 420;

  @override
  void initState() {
    super.initState();

    _webController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final cards = _buildCards(l10n);

    return AnimatedBuilder(
      animation: fp,
      builder: (_, __) {
        final currentFarmId = fp.farmId;
        if (_lastFarmIdSeen != currentFarmId) {
          _lastFarmIdSeen = currentFarmId;
          _lastHtmlLoaded = null;
          WidgetsBinding.instance.addPostFrameCallback((_) => _clearWebView());
        }

        final html = fp.todayHtml;

        final canShowWeb =
            fp.todayError == null &&
            html != null &&
            html.isNotEmpty &&
            !fp.todayLoading;

        if (canShowWeb) {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (_lastHtmlLoaded == html) return;
            _lastHtmlLoaded = html;

            await _webController.loadHtmlString(html);

            await _updateWebViewHeight();
            await Future.delayed(const Duration(milliseconds: 250));
            await _updateWebViewHeight();
          });
        }

        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: AppDimens.paddingBody,
                  horizontal: AppDimens.paddingBody,
                ),
                child: SizedBox(
                  height: _webHeight,
                  child: Stack(
                    children: [
                      if (canShowWeb) WebViewWidget(controller: _webController),

                      if (fp.todayLoading)
                        const Center(child: CircularProgressIndicator()),

                      if (fp.todayError != null && !fp.todayLoading)
                        Center(
                          child: Padding(
                            padding: EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l10n.forecastScreenWebViewError,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                SizedBox(height: AppSpacing.sm),
                                Text(
                                  l10n.forecastScreenWebViewRetryHint,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      const Positioned.fill(
                        child: AbsorbPointer(
                          absorbing: true,
                          child: SizedBox.expand(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingBody,
                ),
                child: Text(
                  l10n.forecastScreenLegendTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ),

            SliverPadding(
              padding: EdgeInsets.all(AppSpacing.listViewVerticalPadding),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => ClimateInfoCardWidget(item: cards[index]),
                  childCount: cards.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.70,
                ),
              ),
            ),

            SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
          ],
        );
      },
    );
  }

  void _clearWebView() {
    _webController.loadHtmlString(
      '<html>'
      '<head><meta name="viewport" content="width=device-width, initial-scale=1.0"></head>'
      '<body style="margin:0;padding:0;background:transparent;"></body>'
      '</html>',
    );
  }

  Future<void> _updateWebViewHeight() async {
    try {
      final result = await _webController.runJavaScriptReturningResult(r'''
        (function() {
          const body = document.body;
          const html = document.documentElement;
          return Math.max(
            body.scrollHeight, body.offsetHeight,
            html.clientHeight, html.scrollHeight, html.offsetHeight
          );
        })();
      ''');

      final parsed = result.toString().replaceAll('"', '');
      final height = double.tryParse(parsed);

      if (height != null && height > 200 && mounted) {
        if ((height - _webHeight).abs() > 8) {
          setState(() => _webHeight = height);
        }
      }
    } catch (_) {}
  }

  List<ClimateCardModel> _buildCards(AppLocalizations l10n) {
    return [
      ClimateCardModel(
        title: l10n.forecastScreenCloudiness,
        value: '%',
        iconPath: AppSvg.cloud,
        subTitle: l10n.forecastScreenPercentage,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenMaxTemperature,
        value: '℃',
        iconPath: null,
        subTitle: l10n.forecastScreenCelsius,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenMinTemperature,
        value: '℃',
        iconPath: null,
        subTitle: l10n.forecastScreenCelsius,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenWindSpeed,
        value: 'km/h',
        iconPath: AppSvg.wind,
        subTitle: l10n.forecastScreenKilometersPerHour,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenHumidity,
        value: '%',
        iconPath: AppSvg.humidity,
        subTitle: l10n.forecastScreenPercentage,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenRainAccumulation,
        value: 'mm',
        iconPath: AppSvg.rain,
        subTitle: l10n.forecastScreenMillimeters,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenRainProbability,
        value: '%',
        iconPath: AppSvg.waterDrop,
        subTitle: l10n.forecastScreenPercentage,
      ),
    ];
  }
}
