import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'meteoblue_html.dart';

class MeteoblueScreen extends StatefulWidget {
  final double lat;
  final double lng;

  const MeteoblueScreen({super.key, required this.lat, required this.lng});

  @override
  State<MeteoblueScreen> createState() => _MeteoblueScreenState();
}

class _MeteoblueScreenState extends State<MeteoblueScreen> {
  late WebViewController controller;
  String? finalHtml;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted);

    _prepareHtml();
  }

  void _prepareHtml() {
    final html = meteoblueHtmlTemplate
        .replaceAll("@lat@", widget.lat.toString())
        .replaceAll("@lng@", widget.lng.toString());

    finalHtml = html;
    controller.loadHtmlString(html);

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mapa Meteoblue")),
      body: finalHtml == null
          ? const Center(child: CircularProgressIndicator())
          : WebViewWidget(controller: controller),
    );
  }
}
