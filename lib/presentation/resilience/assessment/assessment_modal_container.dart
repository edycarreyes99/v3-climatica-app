import 'package:flutter/material.dart';
import 'package:v3_climatica_app/presentation/resilience/assessment/assessment_screen.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class AssessmentModalContainer extends StatelessWidget {
  final int assessmentId;
  final String assessmentName;

  const AssessmentModalContainer({
    super.key,
    required this.assessmentId,
    required this.assessmentName,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Center(
        child: Container(
          width: AppSpacing.modalWidth,
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.modalMaxWidth,
            maxHeight: AppSpacing.modalMaxHeight,
          ),
          margin: const EdgeInsets.symmetric(
            horizontal: AppSpacing.modalHorizontalPadding,
            vertical: AppSpacing.modalVerticalPadding,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          clipBehavior: Clip.antiAlias,
          child: AssessmentScreen(
            assessmentId: assessmentId,
            assessmentName: assessmentName,
          ),
        ),
      ),
    );
  }
}
