import 'package:flutter/material.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/meteoblue/meteoblue_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/custom_bar_widget.dart';
import 'package:webview_flutter/webview_flutter.dart';

class MeteoblueScreen extends StatefulWidget {
  const MeteoblueScreen({super.key});

  @override
  State<MeteoblueScreen> createState() => _MeteoblueScreenState();
}

class _MeteoblueScreenState extends State<MeteoblueScreen> {
  late WebViewController _controller;
  final meteoblueProvider = locator<MeteoblueProvider>();

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted);

    meteoblueProvider.addListener(_providerListener);

    // Cargar inventario + HTML
    meteoblueProvider.loadInventoryAndPrepareHtml(lat: 13.45, lng: -87.32);
  }

  void _providerListener() {
    if (!mounted) return;

    if (meteoblueProvider.status == MeteoblueStatus.loaded) {
      _controller.loadHtmlString(meteoblueProvider.html!);
      setState(() {});
    }

    if (meteoblueProvider.status == MeteoblueStatus.error) {
      setState(() {});
    }

    if (meteoblueProvider.status == MeteoblueStatus.noInternet) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    meteoblueProvider.removeListener(_providerListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AnimatedBuilder(
      animation: meteoblueProvider,
      builder: (context, _) {
        return Scaffold(
          appBar: CustomAppBar(title: l10n.meteoblueScreenTitle),
          body: _buildBody(),
        );
      },
    );
  }

  Widget _buildBody() {
    switch (meteoblueProvider.status) {
      case MeteoblueStatus.loading:
        return const Center(child: CircularProgressIndicator());

      case MeteoblueStatus.noInternet:
        return const Center(child: Text("No hay conexión a internet"));

      case MeteoblueStatus.error:
        return const Center(child: Text("Error al cargar datos"));

      case MeteoblueStatus.loaded:
        return WebViewWidget(controller: _controller);

      default:
        return const SizedBox();
    }
  }
}
