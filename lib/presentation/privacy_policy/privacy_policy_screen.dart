import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_webview_widget.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final url = dotenv.env["PRIVACY_POLICY_URL"] ?? "";
    final apiKey = dotenv.env["PRIVACY_POLICY_API_KEY"] ?? "";

    return AppPageWidget(
      showAppBar: true,
      appBarTitle: l10n.privacyPolicyTitle,
      scroll: false,
      child: AppWebViewWidget(
        url: url,
        headers: {"XApiKey": apiKey},
        noDataTitle: l10n.noInternet, // si no existe, usa l10n.workInProgressTitle o texto fijo
        noDataMessage: l10n.noInternetMessage,
        noDataRetryText: l10n.retry, // si no existe, pon "Reintentar"
      ),
    );
  }
}
