import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/enum/boolean_question_answer_enum.dart';
import 'package:v3_climatica_app/domain/models/question_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class BooleanQuestionWidget extends StatelessWidget {
  final QuestionModel question;
  final Function(BooleanQuestionAnswerEnum) onAnswer;

  const BooleanQuestionWidget({
    super.key,
    required this.question,
    required this.onAnswer,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      spacing: AppSpacing.sm,
      children: [
        Expanded(
          child: SizedBox(
            height: AppSpacing.xxl,
            child: ElevatedButton(
              onPressed: () {
                onAnswer(BooleanQuestionAnswerEnum.positive);
              },
              child: Text(l10n.resilienceYesAnswerButtonText),
            ),
          ),
        ),
        Expanded(
          child: SizedBox(
            height: AppSpacing.xxl,
            child: ElevatedButton(
              onPressed: () {
                onAnswer(BooleanQuestionAnswerEnum.negative);
              },
              child: Text(l10n.resilienceNoAnswerButtonText),
            ),
          ),
        ),
      ],
    );
  }
}
