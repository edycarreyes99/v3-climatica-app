import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:v3_climatica_app/core/utils/webview.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';

class PrivacyPolicyWidget extends StatelessWidget {
  const PrivacyPolicyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.normal,
          color: AppColors.muted,
        ),
        children: [
          TextSpan(text: l10n.codeVerificationTermsPart1),
          TextSpan(
            text: l10n.codeVerificationTermsPart2,
            style: const TextStyle(
              color: Colors.orange,
              decorationColor: Colors.orange,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ClimaticaWebviewView(
                      url: dotenv.env["PRIVACY_POLICY_URL"] ?? "",
                      headers: {
                        "XApiKey": dotenv.env["PRIVACY_POLICY_API_KEY"] ?? "",
                      },
                    ),
                  ),
                );
              },
          ),
        ],
      ),
    );
  }
}
