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
                                      Text(
                                        level.message,
                                        style: AppTextStyles.bodyMedium(),
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: AppSpacing.xs),
                          TextButton(
                            onPressed: () {},
                            child: Text(
                              l10n.resilienceLearnMoreButtonText,
                              style: AppTextStyles.bodyMediumUnderline(
                                color: AppColors.orange,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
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
                  child: _buildAssessmentCard(
                    assessments.last,
                    useSpacer: false,
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAssessmentCard(AssessmentModel item, {required bool useSpacer}) {
    final l10n = AppLocalizations.of(context)!;

    return OutlinedCardWidget(
      child: Column(
        mainAxisSize: useSpacer ? MainAxisSize.max : MainAxisSize.min,
        children: [
          SizedBox(
            height: AppSpacing.xxl,
            child: Center(
              child: Text(
                item.name,
                style: AppTextStyles.bodyMedium(),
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
            "${provider.latestSubmissions[item.assessmentId]?.totalScore ?? 0}/100",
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
                await showGeneralDialog(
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
                provider.fetchInitialData();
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
}
