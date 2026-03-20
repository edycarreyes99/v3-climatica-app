import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/domain/enum/boolean_question_answer_enum.dart';
import 'package:v3_climatica_app/domain/models/answer_model.dart';
import 'package:v3_climatica_app/domain/models/question_model.dart';
import 'package:v3_climatica_app/presentation/resilience/question/question_type/boolean_question_widget.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class QuestionWidget extends StatelessWidget {
  final QuestionModel question;
  final Function(AnswerModel) onAnswer;

  const QuestionWidget({
    super.key,
    required this.question,
    required this.onAnswer,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (question.imageUrl.isNotEmpty)
          CachedImageWidget(
            path: question.imageUrl,
            height: 200,
            fit: BoxFit.contain,
          ),
        SizedBox(height: AppSpacing.sm),
        Text(
          question.name,
          style: AppTextStyles.bodyMediumBold(),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: AppSpacing.md),
        _buildQuestionTypeWidget(),
      ],
    );
  }

  Widget _buildQuestionTypeWidget() {
    switch (question.questionTypeId) {
      case 1: // Assuming 1 is Boolean based on context
        return BooleanQuestionWidget(
          question: question,
          onAnswer: (enumAnswer) {
            onAnswer(
              AnswerModel(
                questionId: question.questionId,
                answerBoolean: enumAnswer == BooleanQuestionAnswerEnum.positive,
              ),
            );
          },
        );
      default:
        return const Center(child: Text("Unsupported question type"));
    }
  }
}
