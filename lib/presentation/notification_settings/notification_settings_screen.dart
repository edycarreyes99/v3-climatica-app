import 'package:flutter/material.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/work_in_progress_widget.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppPageWidget(
      showAppBar: true,
      appBarTitle: l10n.notificationSettingsTitle,
      scroll: false,
      child: Center(
        child: WorkInProgressWidget(
          title: l10n.workInProgressTitle,
          description: l10n.workInProgressMessage,
        ),
      ),
    );
  }
}
