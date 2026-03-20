import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/domain/models/answer_model.dart';
import 'package:provider/provider.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/resilience/assessment/assessment_provider.dart';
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

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  late final AssessmentProvider provider;

  @override
  void initState() {
    super.initState();
    // Use the provider provided by AssessmentModalRoute
    provider = context.read<AssessmentProvider>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        provider.loadQuestions(widget.assessmentId);
      }
    });
  }

  Future<void> _finalizeProcess() async {
    try {
      await provider.finalizeAssessment();
      locator<ResilienceProvider>().fetchInitialData(showLoading: false);
    } catch (_) {
      if (mounted) {
        locator<NotificationService>().showSystemError();
      }
    }
  }

  void _onAnswer(AnswerModel answer, AppLocalizations l10n) async {
    provider.submitAnswer(answer);

    final question = provider.currentQuestion;
    if (question == null) return;

    final bool isPositive = answer.answerBoolean;

    provider.setFeedback(
      title: isPositive ? question.positiveTitle : question.negativeTitle,
      message: isPositive ? question.positiveMessage : question.negativeMessage,
      imageUrl:
          isPositive ? question.positiveImageUrl : question.negativeImageUrl,
    );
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
          if (provider.status == AssessmentStatusEnum.loading ||
              provider.status == AssessmentStatusEnum.submitting) {
            return const SizedBox(
              height: 400,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (provider.status == AssessmentStatusEnum.success) {
            final submission = provider.lastSubmission;
            if (submission == null) return const SizedBox.shrink();

            return Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.assessmentName,
                    style: AppTextStyles.bodyMediumBold(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.resilienceAssessmentCompletedTitle,
                    style: AppTextStyles.bodyLargeBold(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const CachedImageWidget(
                    path: AppImages.assessmentSubmitted,
                    height: 150,
                    width: 150,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.resilienceAssessmentScoreLabel,
                    style: AppTextStyles.bodyMedium(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '${(submission.totalScore).toStringAsFixed(0)}/100',
                    style: AppTextStyles.titleLargeBold(color: AppColors.orange),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text(l10n.resilienceFillAnotherAssessmentButtonText),
                  ),
                ],
              ),
            );
          }

          if (provider.status == AssessmentStatusEnum.feedback) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.assessmentName,
                    style: AppTextStyles.bodyMediumBold(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    "${provider.currentIndex + 1}/${provider.questions.length}",
                    style: AppTextStyles.bodyMedium(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    provider.feedbackTitle,
                    style: AppTextStyles.bodyMediumBold(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (provider.feedbackImageUrl.isNotEmpty)
                    CachedImageWidget(
                      path: provider.feedbackImageUrl,
                      height: 150,
                      fit: BoxFit.contain,
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    provider.feedbackMessage,
                    style: AppTextStyles.bodyMedium(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (provider.isLastQuestion) {
                          _finalizeProcess();
                        } else {
                          provider.nextQuestion();
                        }
                      },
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
                        provider.clearFeedback();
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
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      widget.assessmentName,
                      style: AppTextStyles.bodyMediumBold(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      "${provider.currentIndex + 1}/${provider.questions.length}",
                      style: AppTextStyles.bodyMedium(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    QuestionWidget(
                      question: question,
                      onAnswer: (answer) => _onAnswer(answer, l10n),
                    ),
                    const SizedBox(height: AppSpacing.xs),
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
                    const SizedBox(height: AppSpacing.sm),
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
                  icon: const Icon(Icons.close),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
