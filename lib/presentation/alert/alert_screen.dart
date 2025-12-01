import 'package:flutter/material.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/custom_bar_widget.dart';

class AlertScreen extends StatelessWidget {
  const AlertScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: CustomAppBar(
        title: l10n.alertScreenTitle,
      ),
      body: const Center(
        child: Text(
          "",
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
