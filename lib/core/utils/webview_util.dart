import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewUtil extends StatefulWidget {
  final String url;
  final Map<String, String> headers;

  const WebViewUtil({
    super.key,
    required this.url,
    required this.headers,
  });

  @override
  State<WebViewUtil> createState() => _WebViewUtilState();
}

class _WebViewUtilState extends State<WebViewUtil> {
  late final WebViewController _controller;
  final ValueNotifier<bool> canGoBackNotifier = ValueNotifier(false);
  final ValueNotifier<bool> canGoForwardNotifier = ValueNotifier(false);
  bool isLoading = true;
  bool hasError = false;
  String? errorMessage;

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
          },
        ),
      );

    _checkInternetAndLoad(context);
  }

  Future<void> _checkInternetAndLoad(BuildContext context) async {
    if (await NetworkUtil.hasConnection()) {
      await _controller.loadRequest(
        Uri.parse(widget.url),
        headers: widget.headers,
      );
    } else {
      _handleError(context);
    }
  }

  Future<void> _reload() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });
    await _checkInternetAndLoad(context);
  }

  void _handleError(BuildContext context) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final l10n = AppLocalizations.of(context)!;

      showSnackBar(
        isErrorSnackBar: true,
        context: context,
        message: l10n.noInternetMessage,
      );
      Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(l10n.privacyPolicyTitle),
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

void showSnackBar({
  required BuildContext context,
  required String message,
  bool isErrorSnackBar = false,
  Color snackBarColor = Colors.black45,
  bool showActionLabel = false,
  String? actionLabel,
  VoidCallback? onActionPressed,
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isErrorSnackBar ? Colors.red : snackBarColor,
      action: showActionLabel
          ? SnackBarAction(
              label: actionLabel ?? "",
              onPressed: onActionPressed ?? () {},
            )
          : null,
    ),
  );
}
