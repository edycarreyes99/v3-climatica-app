import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/screens/achievement_flow_provider.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/screens/achievement_modal_container.dart';

class AchievementModalRoute<T> extends PopupRoute<T> {
  AchievementModalRoute({
    required this.achievementId,
  });

  final int achievementId;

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
        child: ChangeNotifierProvider<AchievementFlowProvider>(
          create: (_) => AchievementFlowProvider(
            achievementId: achievementId,
          )..init(),
          child: const AchievementModalContainer(),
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
