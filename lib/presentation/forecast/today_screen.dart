// ========================= today_screen.dart =========================
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/helpers/date_helper.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/climatica_card_info_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/forecast/forecast_provider.dart';
import 'package:v3_climatica_app/presentation/shared/models/climatica_card_model.dart';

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

  final double _webHeight = 420;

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

    final now = DateTime.now();
    final String startDate = DateHelper().formatDate(now);

    final l10n = AppLocalizations.of(context)!;

    final cards = _buildCards(l10n);

    return AnimatedBuilder(
      animation: fp,
      builder: (_, __) {
        final currentFarmId = fp.farm?.farmId;
        final String nameFarm = fp.farm?.name ?? "";
        final String location = fp.departmentModel != null
            ? fp.departmentModel!.name
            : "";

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
          });
        }

        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Info card
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
              sliver: SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardColor,
                    borderRadius: BorderRadius.circular(AppDimens.radius),
                  ),
                  child: DefaultTextStyle(
                    style: AppTextStyles.bodyMedium(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _infoRow(
                          label: '${l10n.forecastScreenNameFarm}:',
                          value: nameFarm,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        _infoRow(
                          label: '${l10n.forecastScreenLocation}:',
                          value: location,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        _infoRow(
                          label: '${l10n.forecastScreenToday}:',
                          value: startDate,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(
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
                                  style: AppTextStyles.bodyLargeBold(),
                                ),
                                SizedBox(height: AppSpacing.sm),
                                Text(
                                  l10n.forecastScreenWebViewRetryHint,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.bodyMedium(),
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
                  style: AppTextStyles.bodyLargeBold(),
                ),
              ),
            ),

            SliverPadding(
              padding: EdgeInsets.all(AppSpacing.listViewVerticalPadding),
              sliver: SliverToBoxAdapter(child: _responsiveCardsGrid(cards)),
            ),

            SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
          ],
        );
      },
    );
  }

  Widget _infoRow({required String label, required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label ', style: AppTextStyles.bodyMediumBold()),
        Text(value, style: AppTextStyles.bodyMedium()),
      ],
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

  Widget _responsiveCardsGrid(List<ClimateCardModel> items) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        const spacing = 10.0;
        const columns = 3;

        final tileWidth = (width - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              SizedBox(
                width: tileWidth,
                child: ClimateInfoCardWidget(item: item),
              ),
          ],
        );
      },
    );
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
