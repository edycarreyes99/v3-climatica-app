import 'package:flutter/material.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/empty_farms_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/work_in_progress_widget.dart';
import 'package:v3_climatica_app/presentation/sowing_calendar/sowing_calendar_provider.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/sowing_calendar/add_sowing_calendar_screen.dart';

class SowingCalendarScreen extends StatefulWidget {
  const SowingCalendarScreen({super.key});

  @override
  State<SowingCalendarScreen> createState() => _SowingCalendarScreenState();
}

class _SowingCalendarScreenState extends State<SowingCalendarScreen> {
  late final SowingCalendarProvider provider;

  @override
  void initState() {
    super.initState();
    provider = locator<SowingCalendarProvider>();
    provider.addListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await provider.fetchInitialData();
    });
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;

    if (provider.status == SowingCalendarStateEnum.error) {
      notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final mainProvider = locator<MainProvider>();

    return AppPageWidget(
      showAppBar: true,
      appBarTitle: l10n.sowingCalendarScreenTitle,
      padding: EdgeInsets.zero,
      scroll: false,
      footer: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () async {
            final result = await Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AddSowingCalendarScreen()),
            );
            if (result == true) {
              await provider.fetchInitialData();
            }
          },
          label: Text(l10n.sowingCalendarNewPlanificationButtonLabel),
          icon: const Icon(Icons.add),
        ),
      ),
      child: AnimatedBuilder(
        animation: Listenable.merge([provider, mainProvider]),
        builder: (context, _) {
          if (mainProvider.selectedFarm == null) {
            return EmptyFarmsWidget(
              title: l10n.sowingCalendarEmptyFarmsTitle,
              description: l10n.sowingCalendarEmptyFarmsDescription,
              onFarmAdded: () async {
                final farmId = mainProvider.selectedFarm;
                if (farmId != null) {
                  await provider.fetchInitialData();
                }
              },
            );
          }

          if (provider.status == SowingCalendarStateEnum.loadingInitialData) {
            return const Center(child: CircularProgressIndicator());
          }

          return Center(
            child: WorkInProgressWidget(
              title: l10n.workInProgressTitle,
              description: l10n.workInProgressMessage,
            ),
          );
        },
      ),
    );
  }
}
