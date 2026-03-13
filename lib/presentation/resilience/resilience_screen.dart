import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/domain/models/assessment_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/resilience/assessment/assessment_screen.dart';
import 'package:v3_climatica_app/presentation/resilience/resilience_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/library_grid_view_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/outline_card_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class ResilienceScreen extends StatefulWidget {
  const ResilienceScreen({super.key});

  @override
  State<ResilienceScreen> createState() => _ResilienceScreenState();
}

class _ResilienceScreenState extends State<ResilienceScreen> {
  late final ResilienceProvider provider;
  bool _isLevelMessageExpanded = false;

  @override
  void initState() {
    super.initState();
    provider = locator<ResilienceProvider>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.fetchInitialData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppPageWidget(
      showAppBar: true,
      appBarTitle: l10n.resilienceScreenTitle,
      scroll: false,
      child: AnimatedBuilder(
        animation: provider,
        builder: (context, _) {
          if (provider.status == ResilienceStateEnum.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.status == ResilienceStateEnum.error) {
            return Center(
              child: Text(
                l10n.unexpectedErrorOccurredTryAgainLater,
                style: AppTextStyles.bodyMedium(),
                textAlign: TextAlign.center,
              ),
            );
          }

          final user = provider.currentUser;
          final level = provider.currentResilienceLevel;
          final assessments = provider.assessments;

          final bool isOdd = assessments.length % 2 != 0;
          final int gridCount = isOdd
              ? assessments.length - 1
              : assessments.length;

          return CustomScrollView(
            key: const PageStorageKey('resilience_list'),
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedCardWidget(
                      child: Column(
                        children: [
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.resilienceHowMuchResilient,
                            style: AppTextStyles.titleLargeBold(),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          if (user != null && level != null)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                CachedImageWidget(
                                  width: 80,
                                  height: 80,
                                  path: level.imageUrl,
                                  fit: BoxFit.cover,
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "${user.resilienceScore}/100",
                                        style: AppTextStyles.titleLargeBold(
                                          color: AppColors.orange,
                                        ),
                                      ),
                                      Text(
                                        level.name,
                                        style: AppTextStyles.bodyMediumBold(),
                                      ),
                                      _buildExpandableMessage(
                                        level.message,
                                        l10n,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: AppSpacing.xs),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.resilienceScreenDescription,
                      style: AppTextStyles.bodyMedium(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),
              if (assessments.isNotEmpty) ...[
                if (gridCount > 0)
                  LibraryGridViewWidget(
                    itemCount: gridCount,
                    mainAxisSpacing: AppDimens.paddingBody,
                    crossAxisSpacing: AppDimens.paddingBody,
                    itemBuilder: (context, index) {
                      final item = assessments[index];
                      return _buildAssessmentCard(item, useSpacer: true);
                    },
                  ),
                if (isOdd)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.paddingBody,
                      ),
                      child: _buildAssessmentCard(
                        assessments.last,
                        useSpacer: false,
                      ),
                    ),
                  ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAssessmentCard(AssessmentModel item, {required bool useSpacer}) {
    final l10n = AppLocalizations.of(context)!;
    final score =
        provider.latestSubmissions[item.assessmentId]?.totalScore ?? 0;

    return OutlinedCardWidget(
      child: Column(
        mainAxisSize: useSpacer ? MainAxisSize.max : MainAxisSize.min,
        children: [
          SizedBox(
            height: AppSpacing.xxl,
            child: Center(
              child: Text(
                item.name,
                style: AppTextStyles.bodyMediumBold(),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          CachedImageWidget(
            height: 100,
            path: item.imageUrl,
            fit: BoxFit.cover,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            "$score/100",
            style: AppTextStyles.bodyLargeBold(color: AppColors.orange),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            item.description,
            style: AppTextStyles.bodySmall(),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
          if (useSpacer) const Spacer(),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                await showGeneralDialog<Object?>(
                  context: context,
                  barrierDismissible: false,
                  barrierLabel: '',
                  pageBuilder: (_, __, ___) {
                    return Dialog(
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(
                          Radius.circular(AppDimens.radius),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: AssessmentScreen(
                        assessmentId: item.assessmentId,
                        assessmentName: item.name,
                      ),
                    );
                  },
                );

                provider.fetchInitialData(showLoading: false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              ),
              child: Text(
                l10n.resilienceCompleteAssessmentButtonText,
                style: AppTextStyles.bodyMedium(color: AppColors.surface),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandableMessage(String message, AppLocalizations l10n) {
    const int maxLines = 2;
    final textStyle = AppTextStyles.bodyMedium();
    final linkStyle = textStyle.copyWith(
      color: AppColors.orange,
      decoration: TextDecoration.underline,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final seeMore = " ... ${l10n.resilienceLevelMessageSeeMore}";
        final seeLess = " ${l10n.resilienceLevelMessageSeeLess}";

        final textPainter = TextPainter(
          text: TextSpan(text: message, style: textStyle),
          maxLines: maxLines,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: constraints.maxWidth);

        if (!textPainter.didExceedMaxLines) {
          return Text(message, style: textStyle);
        }

        if (_isLevelMessageExpanded) {
          return RichText(
            text: TextSpan(
              children: [
                TextSpan(text: message, style: textStyle),
                TextSpan(
                  text: seeLess,
                  style: linkStyle,
                  recognizer: TapGestureRecognizer()
                    ..onTap = () => setState(() {
                      _isLevelMessageExpanded = false;
                    }),
                ),
              ],
            ),
          );
        }

        int start = 0;
        int end = message.length;
        int middle = 0;

        while (start < end) {
          middle = (start + end) ~/ 2;
          final truncatedText = "${message.substring(0, middle)}$seeMore";
          final painter = TextPainter(
            text: TextSpan(text: truncatedText, style: textStyle),
            maxLines: maxLines,
            textDirection: TextDirection.ltr,
          )..layout(maxWidth: constraints.maxWidth);

          if (painter.didExceedMaxLines) {
            end = middle;
          } else {
            start = middle + 1;
          }
        }

        return RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "${message.substring(0, start - 1)} ... ",
                style: textStyle,
              ),
              TextSpan(
                text: l10n.resilienceLevelMessageSeeMore,
                style: linkStyle,
                recognizer: TapGestureRecognizer()
                  ..onTap = () => setState(() {
                    _isLevelMessageExpanded = true;
                  }),
              ),
            ],
          ),
        );
      },
    );
  }
}
