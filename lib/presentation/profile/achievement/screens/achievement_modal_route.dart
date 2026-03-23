import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:v3_climatica_app/domain/enum/achievement_source_enum.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/screens/achievement_event_provider.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/screens/achievement_modal_container.dart';

class AchievementModalRoute<T> extends PopupRoute<T> {
  AchievementModalRoute({
    required this.achievementId,
    required this.source,
  });

  final int achievementId;
  final AchievementSourceEnum source;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 250);

  @override
  bool get barrierDismissible => true;

  @override
  Color get barrierColor => Colors.black54;

  @override
  String get barrierLabel => 'AchievementModal';

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return SafeArea(
      child: Center(
        child: ChangeNotifierProvider<AchievementEventProvider>(
          create: (_) => AchievementEventProvider(
            achievementId: achievementId,
          )..init(),
          child: AchievementModalContainer(source: source),
        ),
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOut,
    );

    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween<double>(
          begin: 0.96,
          end: 1,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
