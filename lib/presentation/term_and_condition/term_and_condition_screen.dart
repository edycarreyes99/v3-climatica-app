import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_webview_widget.dart';

class TermAndConditionScreen extends StatelessWidget {
  const TermAndConditionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return AppPageWidget(
      showAppBar: true,
      appBarTitle: l10n.termAndConditionTitle,
      scroll: false,
      child: AppWebViewWidget(
        url: dotenv.env["TERM_AND_CONDITION_URL"],
        headers: {"XApiKey": dotenv.env["TERM_AND_CONDITION_API_KEY"] ?? ""},
        noDataTitle: l10n.connectionError,
        noDataMessage: l10n.noInternetMessage,
        noDataRetryText: l10n.retry,
        errorMessageText: l10n.unexpectedErrorOccurredTryAgainLater,
      ),
    );
  }
}
