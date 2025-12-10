import 'package:flutter/material.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/shared/app_page.dart';

class AlertScreen extends StatelessWidget {
  const AlertScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppPage(
      showAppBar: true,
      appBarTitle: l10n.alertScreenTitle,
      child: const Center(
        child: Text(
          "",
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
