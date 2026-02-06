import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/no_data_widget.dart';
import 'package:webview_flutter/webview_flutter.dart';

class AppWebViewWidget extends StatefulWidget {
  final String? url;
  final Map<String, String> headers;

  final String noDataTitle;
  final String noDataMessage;
  final String noDataRetryText;
  final String errorMessageText;

  const AppWebViewWidget({
    super.key,
    required this.url,
    required this.headers,
    required this.noDataTitle,
    required this.noDataMessage,
    required this.noDataRetryText,
    required this.errorMessageText
  });

  @override
  State<AppWebViewWidget> createState() => _AppWebViewWidgetState();
}

class _AppWebViewWidgetState extends State<AppWebViewWidget> {
  final NotificationService _notificationService =
      locator<NotificationService>();

  WebViewController? _controller;

  bool isLoading = true;
  bool hasError = false;
  bool noInternet = false;
  bool invalidUrl = false;

  String? errorMessage;

  // evita spam de snackbars
  bool _snackShown = false;

  @override
  void initState() {
    super.initState();
    _initAndLoad();
  }

  void _showSnackPostFrame(void Function() action) {
    if (_snackShown) return;
    _snackShown = true;

    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      action();
    });
  }

  bool _isValidUrl(String? value) {
    if (value == null) return false;

    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return false;

    return uri.hasScheme && (uri.scheme == "http" || uri.scheme == "https");
  }

  Future<void> _initAndLoad() async {
    // reset snackbar para este intento
    _snackShown = false;

    // 1) Validar URL
    if (!_isValidUrl(widget.url)) {
      if (!mounted) return;

      setState(() {
        invalidUrl = true;
        isLoading = false;
        hasError = false;
        noInternet = false;
        errorMessage = null;
      });

      _showSnackPostFrame(() {
        _notificationService.showSystemError(widget.errorMessageText);
      });

      return;
    }

    // 2) Crear Controller
    _controller ??= WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (!mounted) return;
            setState(() {
              isLoading = true;
              hasError = false;
              noInternet = false;
              invalidUrl = false;
              errorMessage = null;
            });
          },
          onPageFinished: (_) {
            if (!mounted) return;
            setState(() => isLoading = false);
          },
          onWebResourceError: (error) {
            if (!mounted) return;

            setState(() {
              hasError = true;
              errorMessage = error.description;
              isLoading = false;
            });

            _showSnackPostFrame(() {
              _notificationService.showSystemError(error.description);
            });
          },
        ),
      );

    await _checkInternetAndLoad();
  }

  Future<void> _checkInternetAndLoad() async {
    final connected = await NetworkUtil.hasConnection();
    if (!mounted) return;

    if (!connected) {
      setState(() {
        noInternet = true;
        hasError = false;
        invalidUrl = false;
        isLoading = false;
        errorMessage = null;
      });

      _showSnackPostFrame(() {
        _notificationService.showSnackbar(widget.noDataMessage);
      });

      return;
    }

    final uri = Uri.parse(widget.url!.trim());
    await _controller!.loadRequest(uri, headers: widget.headers);
  }

  Future<void> _reload() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      hasError = false;
      noInternet = false;
      invalidUrl = false;
      errorMessage = null;
    });

    await _initAndLoad();
  }

  @override
  Widget build(BuildContext context) {
    final shouldShowNoData = noInternet || hasError || invalidUrl;

    return Stack(
      children: [
        if (!shouldShowNoData && _controller != null)
          WebViewWidget(controller: _controller!),

        if (shouldShowNoData)
          NoDataWidget(
            title: widget.noDataTitle,
            message: widget.noDataMessage,
            messageRetry: widget.noDataRetryText,
            onRetry: _reload,
          ),

        if (isLoading) const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}
