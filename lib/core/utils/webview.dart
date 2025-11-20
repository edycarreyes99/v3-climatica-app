import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:v3_climatica_app/core/utils/snackbar.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'text.dart';

class ClimaticaWebviewView extends StatefulWidget {
  final String url;
  final Map<String, String>? headers;

  const ClimaticaWebviewView({super.key, required this.url, this.headers});

  @override
  State<ClimaticaWebviewView> createState() => _ClimaticaWebviewViewState();
}

class _ClimaticaWebviewViewState extends State<ClimaticaWebviewView> {
  late final WebViewController _controller;
  final ValueNotifier<bool> canGoBackNotifier = ValueNotifier(false);
  final ValueNotifier<bool> canGoForwardNotifier = ValueNotifier(false);
  bool isLoading = true;
  bool hasError = false;
  String? errorMessage;

  Map<String, String> get effectiveHeaders =>
      widget.headers ?? {"XApiKey": dotenv.env["PRIVACY_POLICY_API_KEY"] ?? ""};

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            setState(() {
              isLoading = true;
              hasError = false;
            });
          },
          onPageFinished: (_) async {
            setState(() => isLoading = false);
            canGoBackNotifier.value = await _controller.canGoBack();
            canGoForwardNotifier.value = await _controller.canGoForward();
          },
          onWebResourceError: (error) {
            setState(() {
              hasError = true;
              errorMessage = error.description;
            });

            SchedulerBinding.instance.addPostFrameCallback((_) {
              final l10n = AppLocalizations.of(context)!;
              showSnackBar(
                isErrorSnackBar: true,
                context: context,
                message: l10n.unexpectedErrorOccurredTryAgainLater,
              );

              Navigator.of(context).pop();
            });
          },
        ),
      );

    _checkInternetAndLoad();
  }

  Future<void> _checkInternetAndLoad() async {
    final connectivity = await Connectivity().checkConnectivity();

    if (connectivity == ConnectivityResult.none) {
      setState(() {
        hasError = true;
        errorMessage = "No hay conexión a internet.";
      });
      return;
    }

    await _controller.loadRequest(
      Uri.parse(widget.url),
      headers: effectiveHeaders,
    );
  }

  Future<void> _reload() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });
    await _checkInternetAndLoad();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(capitalize(l10n.codeVerificationTermsPart2)),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _reload),
        ],
      ),
      body: Stack(
        children: [
          if (!hasError) WebViewWidget(controller: _controller),
          if (isLoading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
