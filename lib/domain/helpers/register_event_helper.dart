import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:share_plus/share_plus.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/enums/bottom_navigation_enum.dart';
import 'package:v3_climatica_app/core/providers/achievement_provider.dart';
import 'package:v3_climatica_app/data/api/dtos/achievement/register_event_response.dart';
import 'package:v3_climatica_app/data/db/entities/user_achievement_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_achievement_event_entity.dart';
import 'package:v3_climatica_app/domain/enum/achievement_source_enum.dart';
import 'package:v3_climatica_app/domain/enum/event_enum.dart';
import 'package:v3_climatica_app/domain/helpers/notificacion_permission_helper.dart';
import 'package:v3_climatica_app/domain/models/register_event_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/farm_form/farm_form_screen.dart';
import 'package:v3_climatica_app/presentation/interest/interest_screen.dart';
import 'package:v3_climatica_app/presentation/main/navigation_provider.dart';
import 'package:v3_climatica_app/presentation/user/update_user_info_screen.dart';

class RegisterEventHelper {
  static RegisterEventResult mapToEntities(
    RegisterEventDataResponse? response,
    int userId,
  ) {
    if (response == null) {
      return RegisterEventResult(
        userAchievements: [],
        userAchievementEvents: [],
      );
    }

    final userAchievements = response.userAchievements.isNotEmpty
        ? response.userAchievements.map((item) {
            return UserAchievementEntity(
              userId: userId,
              achievementId: item.achievementId,
              earnedAt: item.earnedAt.toIso8601String(),
            );
          }).toList()
        : <UserAchievementEntity>[];

    final userAchievementEvents = response.userAchievementEvents.isNotEmpty
        ? response.userAchievementEvents.map((item) {
            return UserAchievementEventEntity(
              userId: userId,
              achievementId: item.achievementId,
              eventId: item.eventId,
              quantity: item.quantity,
              status: item.status,
            );
          }).toList()
        : <UserAchievementEventEntity>[];

    return RegisterEventResult(
      userAchievements: userAchievements,
      userAchievementEvents: userAchievementEvents,
    );
  }

  static final NavigationProvider _navProvider = locator<NavigationProvider>();
  static final AppBootstrapper _appBootstrapper = locator<AppBootstrapper>();
  static final AchievementProvider _achievementProvider =
      locator<AchievementProvider>();

  static Future<void> execute({
    required BuildContext context,
    required EventEnum? event,
    required AchievementSourceEnum source,
  }) async {
    if (event == null) return;

    switch (event) {
      case EventEnum.viewForecast:
        await _closeAchievementFlow(context, source);
        _achievementProvider.registerEvent(EventEnum.viewForecast);
        _navProvider.setSelection(BottomNavigationEnum.forecast);
        return;

      case EventEnum.viewLibrary:
        await _closeAchievementFlow(context, source);
        _achievementProvider.registerEvent(EventEnum.viewLibrary);
        _navProvider.setSelection(BottomNavigationEnum.library);
        return;

      case EventEnum.completeProfile:
        await _openAfterClosingFlow(
          context: context,
          source: source,
          builder: (_) => const UpdateUserInfoScreen(),
          refreshMainDataOnReturn: true,
        );
        return;

      case EventEnum.enableNotification:
        await _closeAchievementFlow(context, source);

        final granted = await NotificationPermissionHelper.requestPermission();

        if (granted) {
          _achievementProvider.registerEvent(EventEnum.enableNotification);
          return;
        }

        final permanentlyDenied =
            await NotificationPermissionHelper.isPermanentlyDenied();

        if (permanentlyDenied) {
          await NotificationPermissionHelper.openSettings();
          return;
        }

        return;

      case EventEnum.addPlot:
        await _openAfterClosingFlow(
          context: context,
          source: source,
          builder: (_) => FarmFormScreen(),
          refreshMainDataOnReturn: true,
        );
        return;

      case EventEnum.addCropLivestock:
        await _openAfterClosingFlow(
          context: context,
          source: source,
          builder: (_) => InterestScreen(
            flow: InterestFlow.editProfile,
            initialTab: InterestTab.crops,
          ),
          refreshMainDataOnReturn: true,
        );
        return;

      case EventEnum.sharedApp:
        await _closeAchievementFlow(context, source);

        await dotenv.load(fileName: ".env");
        final url = dotenv.env['GOOGLE_PLAY_URL'] ?? '';
        if (url.isEmpty) return;

        _achievementProvider.registerEvent(EventEnum.sharedApp);
        await SharePlus.instance.share(ShareParams(uri: Uri.parse(url)));

        return;
    }
  }

  static Future<void> _closeAchievementFlow(
    BuildContext context,
    AchievementSourceEnum source,
  ) async {
    final navigator = Navigator.of(context);

    // close modal
    navigator.pop();

    if (source == AchievementSourceEnum.achievementsList) {
      await Future.delayed(Duration.zero);
      if (navigator.canPop()) {
        navigator.pop();
      }
    }
  }

  static Future<void> _openAfterClosingFlow({
    required BuildContext context,
    required AchievementSourceEnum source,
    required WidgetBuilder builder,
    bool refreshMainDataOnReturn = false,
  }) async {
    final rootNavigator = Navigator.of(context, rootNavigator: true);

    await _closeAchievementFlow(context, source);

    await Future.delayed(Duration.zero);

    final result = await rootNavigator.push(
      MaterialPageRoute(builder: builder),
    );

    if (refreshMainDataOnReturn && result != null) {
      await _appBootstrapper.refreshMainData();
    }
  }

  static String? actionText(BuildContext context, EventEnum? event) {
    if (event == null) return null;

    final l10n = AppLocalizations.of(context)!;

    switch (event) {
      case EventEnum.addCropLivestock:
        return l10n.eventAddCropLivestockAction;
      case EventEnum.enableNotification:
        return l10n.eventEnableNotificationAction;
      case EventEnum.completeProfile:
        return l10n.eventCompleteProfileAction;
      case EventEnum.addPlot:
        return l10n.eventAddPlotAction;
      case EventEnum.viewForecast:
        return l10n.eventViewForecastAction;
      case EventEnum.viewLibrary:
        return l10n.eventViewLibraryAction;
      case EventEnum.sharedApp:
        return l10n.eventSharedAppAction;
    }
  }

  static bool hasAction(EventEnum? event) => event != null;
}
