import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/forecast/forecast_provider.dart';
import 'package:v3_climatica_app/presentation/shared/models/climatica_card_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/climatica_card_info_widget.dart';
import 'package:webview_flutter/webview_flutter.dart';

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

  // evita recargar webview por rebuilds
  String? _lastHtmlLoaded;

  // detectar cambio de finca y limpiar webview local
  int? _lastFarmIdSeen;

  // altura (si no te interesa dinámica, deja fijo)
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

    final cards = _buildCards();

    return AnimatedBuilder(
      animation: fp,
      builder: (_, __) {
        // ✅ si cambió la finca, limpiar webview YA (para no ver contenido viejo)
        final currentFarmId = fp.farmId;
        if (_lastFarmIdSeen != currentFarmId) {
          _lastFarmIdSeen = currentFarmId;
          _lastHtmlLoaded = null;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            _webController.loadHtmlString(
              '<html><head><meta name="viewport" content="width=device-width, initial-scale=1.0"></head>'
              '<body style="margin:0;padding:0;background:transparent;"></body></html>',
            );
          });
        }

        // loader propio del tab HOY
        if (fp.todayLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        // error propio del tab HOY
        if (fp.todayError != null) {
          return Center(child: Text('Error cargando HOY: ${fp.todayError}'));
        }

        final html = fp.todayHtml;
        if (html == null || html.isEmpty) {
          // si el provider todavía no tiene html
          return const Center(child: CircularProgressIndicator());
        }

        // ✅ cargar webview solo cuando cambia el HTML
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          if (_lastHtmlLoaded == html) return;
          _lastHtmlLoaded = html;

          await _webController.loadHtmlString(html);

          // opcional: medir altura (si te sirve)
          await _updateWebViewHeight();
          await Future.delayed(const Duration(milliseconds: 300));
          await _updateWebViewHeight();
        });

        return CustomScrollView(
          physics:
              const AlwaysScrollableScrollPhysics(), // ✅ necesario para refresh
          slivers: [
            SliverToBoxAdapter(
              child: SizedBox(
                height: _webHeight,
                child: Stack(
                  children: [
                    WebViewWidget(controller: _webController),

                    // bloquear interacción del webview
                    Positioned.fill(
                      child: AbsorbPointer(
                        absorbing: true,
                        child: Container(color: Colors.transparent),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 12)),

            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Simbología de variables climáticas',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => ClimateInfoCardWidget(item: cards[index]),
                  childCount: cards.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.05,
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        );
      },
    );
  }

  List<ClimateCardModel> _buildCards() {
    return [
      ClimateCardModel(
        title: 'Nubosidad',
        value: '%',
        iconPath: AppSvg.cloud,
        subTitle: 'Porcentaje',
      ),
      ClimateCardModel(
        title: 'Temperatura máxima',
        value: '℃',
        iconPath: null,
        subTitle: 'Centígrados',
      ),
      ClimateCardModel(
        title: 'Temperatura mínima',
        value: '℃',
        iconPath: null,
        subTitle: 'Centígrados',
      ),
      ClimateCardModel(
        title: 'Velocidad media de los vientos',
        value: 'km/h',
        iconPath: AppSvg.wind,
        subTitle: 'Kilómetros por hora',
      ),
      ClimateCardModel(
        title: 'Humedad relativa',
        value: '%',
        iconPath: AppSvg.humidity,
        subTitle: 'Porcentaje',
      ),
      ClimateCardModel(
        title: 'Acumulado lluvia día',
        value: 'mm',
        iconPath: AppSvg.rain,
        subTitle: 'Milímetros',
      ),
      ClimateCardModel(
        title: 'Probabilidad de lluvia',
        value: '%',
        iconPath: AppSvg.waterDrop,
        subTitle: 'Porcentaje',
      ),
    ];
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
    } catch (_) {
      // noop
    }
  }
}
