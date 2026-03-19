import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:v3_climatica_app/presentation/resilience/assessment/assessment_provider.dart';
import 'package:v3_climatica_app/presentation/resilience/assessment/assessment_modal_container.dart';

class AssessmentModalRoute<T> extends PopupRoute<T> {
  AssessmentModalRoute({
    required this.assessmentId,
    required this.assessmentName,
  });

  final int assessmentId;
  final String assessmentName;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 250);

  @override
  bool get barrierDismissible => false;

  @override
  Color get barrierColor => Colors.black54;

  @override
  String get barrierLabel => 'AssessmentModal';

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return SafeArea(
      child: Center(
        child: ChangeNotifierProvider<AssessmentProvider>(
          create: (_) => AssessmentProvider(),
          child: AssessmentModalContainer(
            assessmentId: assessmentId,
            assessmentName: assessmentName,
          ),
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
