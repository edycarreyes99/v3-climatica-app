import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/livestock_section_enum.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/library/livestock_breed_screen.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class LivestockScreen extends StatefulWidget {
  const LivestockScreen({super.key});

  @override
  State<LivestockScreen> createState() => _LivestockScreenState();
}

class _LivestockScreenState extends State<LivestockScreen> {
  late final LibraryProvider provider;

  @override
  void initState() {
    super.initState();
    provider = locator<LibraryProvider>();
    provider.addListener(_providerListener);
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      child: Column(
        children: [
          Text(l10n.libraryLivestockDescription, style: textTheme.titleLarge),

          SizedBox(height: AppSpacing.sm),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: LivestockSectionEnum.values.map((livestockSection) {
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      provider.selectedLivestockSection = livestockSection;
                    });
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          border: provider.selectedLivestockSection == livestockSection
                              ? Border.all(color: AppColors.primary, width: 3)
                              : null,
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(3.0),
                          child: CircleAvatar(
                            radius: 35,
                            backgroundColor: AppColors.cardColor,
                            child: CachedImageWidget(
                              path: livestockSection.iconPath,
                              fit: BoxFit.cover,
                              svgScale: 0.85,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      SizedBox(
                        width: AppSpacing.xxl * 2,
                        child: Text(
                          provider.buildLivestockSectionLabel(livestockSection, l10n),
                          textAlign: TextAlign.center,
                          style: textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          SizedBox(height: AppSpacing.sm),

          _buildLivestockSection(),
        ],
      ),
    );
  }

  Widget _buildLivestockSection() {
    switch (provider.selectedLivestockSection) {
      case LivestockSectionEnum.breed:
        return const LivestockBreedScreen();
      case LivestockSectionEnum.pastures:
        return const Placeholder();
      case LivestockSectionEnum.parasites:
        return const Placeholder();
      case LivestockSectionEnum.diseases:
        return const Placeholder();
    }
  }
}
