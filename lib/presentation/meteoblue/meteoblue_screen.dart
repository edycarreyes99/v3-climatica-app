import 'package:flutter/material.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/meteoblue/meteoblue_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';

class MeteoblueScreen extends StatefulWidget {
  const MeteoblueScreen({super.key});

  @override
  State<MeteoblueScreen> createState() => _MeteoblueScreenState();
}

class _MeteoblueScreenState extends State<MeteoblueScreen> {
  late WebViewController _controller;
  final provider = locator<MeteoblueProvider>();
  final notif = locator<NotificationService>();

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted);

    provider.addListener(_providerListener);
    provider.initializeMap();
  }

  void _providerListener() async {
    final l10n = notif.l10n;
    if (!mounted) return;

    switch (provider.status) {
      case MeteoblueStatus.loading:
        break;

      case MeteoblueStatus.loaded:
        _controller.loadHtmlString(provider.html!);
        setState(() {});
        break;

      case MeteoblueStatus.noInternet:
        await notif.showValidationError(
          title: l10n.noInternet,
          message: l10n.noInternetMessage,
          button: l10n.accept,
        );
        if (!mounted) return;
        Navigator.pop(context);
        break;

      case MeteoblueStatus.noLocationPermission:
        await notif.showValidationError(
          title: l10n.locationPermissionTitle,
          message: l10n.locationPermissionMessage,
        );
        if (!mounted) return;
        Navigator.pop(context);
        break;

      case MeteoblueStatus.gpsDisabled:
        await notif.showValidationError(
          title: l10n.warning,
          message: l10n.locationServiceDisabledMessage,
        );
        if (!mounted) return;
        Navigator.pop(context);
        break;

      case MeteoblueStatus.error:
        await notif.showValidationError(
          title: l10n.webViewErrorModalTitle,
          message: l10n.webViewErrorModalMessage,
        );
        if (!mounted) return;
        Navigator.pop(context);
        break;

      default:
        break;
    }
  }

  @override
  void dispose() {
    provider.reset();
    provider.removeListener(_providerListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AnimatedBuilder(
      animation: provider,
      builder: (context, _) {
        return AppPageWidget(
          showAppBar: true,
          appBarTitle: l10n.meteoblueScreenTitle,
          padding: EdgeInsets.zero,
          scroll: false,
          child: _buildBody(provider.status),
        );
      },
    );
  }

  Widget _buildBody(MeteoblueStatus status) {
    if (status == MeteoblueStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (status == MeteoblueStatus.loaded) {
      return WebViewWidget(controller: _controller);
    }
    return const SizedBox();
  }
}
