import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:v3_climatica_app/core/utils/modals.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';

Future<void> openWebView(String urlString, BuildContext context) async {
  final url = Uri.parse(urlString);
  final l10n = AppLocalizations.of(context)!;

  if (!await launchUrl(url, mode: LaunchMode.inAppBrowserView)) {
    showAlertModal(
      context: context,
      title: l10n.webViewErrorModalTitle,
      message: l10n.webViewErrorModalMessage,
      showActionsButtons: true,
      acceptText: l10n.acceptText,
    );
  }
}
