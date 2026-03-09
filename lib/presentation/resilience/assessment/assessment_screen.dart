import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/answer_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/resilience/assessment/assessment_provider.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';
import 'package:v3_climatica_app/presentation/resilience/question/question_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';

class AssessmentScreen extends StatefulWidget {
  final int assessmentId;
  final String assessmentName;

  const AssessmentScreen({
    super.key,
    required this.assessmentId,
    required this.assessmentName,
  });

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  late final AssessmentProvider provider;

  @override
  void initState() {
    super.initState();
    provider = locator<AssessmentProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.loadQuestions(widget.assessmentId);
    });
  }

  void _onAnswer(AnswerModel answer, AppLocalizations l10n) async {
    provider.submitAnswer(answer);

    final question = provider.currentQuestion;
    if (question == null) return;

    final bool isPositive = answer.answerBoolean;
    final String feedbackTitle = isPositive
        ? question.positiveTitle
        : question.negativeTitle;
    final String feedbackMessage = isPositive
        ? question.positiveMessage
        : question.negativeMessage;
    final String feedbackImageUrl = isPositive
        ? question.positiveImageUrl
        : question.negativeImageUrl;

    await showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: '',
      barrierColor: Colors.transparent,
      pageBuilder: (context, _, __) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppDimens.radius)),
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.assessmentName,
                  style: AppTextStyles.bodyMediumBold(),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  "${provider.currentIndex + 1}/${provider.questions.length}",
                  style: AppTextStyles.bodyMedium(),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  feedbackTitle,
                  style: AppTextStyles.bodyMediumBold(),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppSpacing.sm),
                if (feedbackImageUrl.isNotEmpty)
                  CachedNetworkImage(imageUrl: feedbackImageUrl, height: 150),
                SizedBox(height: AppSpacing.sm),
                Text(
                  feedbackMessage,
                  style: AppTextStyles.bodyMedium(),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.resilienceNextQuestionButtonText),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      provider.previousQuestion();
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      l10n.back,
                      style: AppTextStyles.bodyMediumUnderline(
                        color: AppColors.orange,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (provider.isLastQuestion) {
      if (mounted) Navigator.of(context).pop();
    } else {
      provider.nextQuestion();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      child: AnimatedBuilder(
        animation: provider,
        builder: (context, _) {
          if (provider.status == AssessmentStatusEnum.loading) {
            return SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (provider.status == AssessmentStatusEnum.error) {
            return SizedBox(
              height: 200,
              child: Center(
                child: Text(l10n.unexpectedErrorOccurredTryAgainLater),
              ),
            );
          }

          final question = provider.currentQuestion;
          if (question == null) {
            return SizedBox(
              height: 200,
              child: Center(child: Text("No questions found")),
            );
          }

          return Stack(
            children: [
              SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: AppSpacing.md),
                    Text(
                      widget.assessmentName,
                      style: AppTextStyles.bodyMediumBold(),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      "${provider.currentIndex + 1}/${provider.questions.length}",
                      style: AppTextStyles.bodyMedium(),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: AppSpacing.sm),
                    QuestionWidget(
                      question: question,
                      onAnswer: (answer) => _onAnswer(answer, l10n),
                    ),
                    SizedBox(height: AppSpacing.xs),
                    TextButton(
                      onPressed: () {
                        if (provider.isLastQuestion) {
                          Navigator.of(context).pop();
                        } else {
                          provider.nextQuestion();
                        }
                      },
                      child: Text(
                        l10n.skipQuestionButtonText,
                        style: AppTextStyles.bodyMediumUnderline(
                          color: AppColors.orange,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm),
                  ],
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                child: IconButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: Icon(Icons.close),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
