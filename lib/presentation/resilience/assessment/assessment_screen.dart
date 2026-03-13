import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/domain/models/answer_model.dart';
import 'package:v3_climatica_app/domain/models/submission_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/resilience/assessment/assessment_provider.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';
import 'package:v3_climatica_app/presentation/resilience/question/question_widget.dart';
import 'package:v3_climatica_app/presentation/resilience/resilience_provider.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';

class AssessmentScreen extends StatefulWidget {
  final int assessmentId;
  final String assessmentName;

  const AssessmentScreen({
    super.key,
    required this.assessmentId,
    required this.assessmentName,
  });

  static Future<void> showResultModal({
    required BuildContext context,
    required SubmissionModel submission,
    required String assessmentName,
  }) async {
    final l10n = AppLocalizations.of(context)!;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppDimens.radius)),
          ),
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  assessmentName,
                  style: AppTextStyles.bodyMediumBold(),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.resilienceAssessmentCompletedTitle,
                  style: AppTextStyles.bodyLargeBold(),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppSpacing.sm),
                CachedImageWidget(
                  path: AppImages.assessmentSubmitted,
                  height: 150,
                  width: 150,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.resilienceAssessmentScoreLabel,
                  style: AppTextStyles.bodyMedium(),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  '${(submission.totalScore).toStringAsFixed(0)}/100',
                  style: AppTextStyles.titleLargeBold(color: AppColors.orange),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppSpacing.sm),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(l10n.resilienceFillAnotherAssessmentButtonText),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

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

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _finalizeProcess() async {
    final notification = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;

    Navigator.of(context).pop();

    await notification.showLoading(message: l10n.saving);

    try {
      final result = await provider.finalizeAssessment();

      await notification.hideLoading();

      locator<ResilienceProvider>().fetchInitialData(showLoading: false);

      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (result != null) {
          await AssessmentScreen.showResultModal(
            context: notification.navigatorKey.currentContext!,
            submission: result,
            assessmentName: widget.assessmentName,
          );
        } else {
          notification.showSystemError();
        }
      });
    } catch (e) {
      await notification.hideLoading();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notification.showSystemError();
      });
    }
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

    final bool? shouldContinue = await showGeneralDialog<bool>(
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
                  CachedImageWidget(
                    path: feedbackImageUrl,
                    height: 150,
                    fit: BoxFit.contain,
                  ),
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
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(
                      provider.isLastQuestion
                          ? l10n.resilienceFinalizeAssessmentButtonText
                          : l10n.resilienceNextQuestionButtonText,
                    ),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      provider.removeCurrentAnswer();
                      Navigator.of(context).pop(false);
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

    if (shouldContinue == true) {
      if (provider.isLastQuestion) {
        if (!mounted) return;
        _finalizeProcess();
      } else {
        provider.nextQuestion();
      }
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
              child: Center(child: Text(l10n.itemsNotFound)),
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
                    if (!provider.isLastQuestion)
                      TextButton(
                        onPressed: () => provider.nextQuestion(),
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
                  onPressed: () async {
                    final navigator = Navigator.of(context);
                    final bool? confirm = await locator<NotificationService>()
                        .showConfirmDialog(
                          title: l10n.confirm,
                          message: l10n.resilienceConfirmExitAssessment,
                        );
                    if (confirm == true && mounted) {
                      navigator.pop();
                    }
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
