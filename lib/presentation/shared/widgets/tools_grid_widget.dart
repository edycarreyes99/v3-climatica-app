import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/app_service_key_enum.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/domain/models/service_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class ToolsGridWidget extends StatelessWidget {
  final List<CountryServiceModel> services;
  final void Function(CountryServiceModel service)? onTap;

  const ToolsGridWidget({super.key, required this.services, this.onTap});

  static const double _gap = 12;
  static const double _cardHeight = 76;
  static const double _iconSize = 35;
  static const EdgeInsets _cardPadding = EdgeInsets.all(14);

  static const List<_ToolConfig> _catalog = [
    _ToolConfig(
      key: AppServiceKey.forecast,
      iconPath: AppSvg.forecast,
      disabled: false,
    ),
    _ToolConfig(
      key: AppServiceKey.earlyAlerts,
      iconPath: AppSvg.earlyWarnings,
      disabled: false,
    ),
    _ToolConfig(
      key: AppServiceKey.sowingCalendar,
      iconPath: AppSvg.sowingCalendar,
      disabled: false,
    ),
    _ToolConfig(
      key: AppServiceKey.sowingDate,
      iconPath: AppSvg.sowingCalendar,
      disabled: false,
    ),
    _ToolConfig(
      key: AppServiceKey.library,
      iconPath: AppSvg.library,
      disabled: false,
    ),
    _ToolConfig(
      key: AppServiceKey.soilDescriptor,
      iconPath: AppSvg.descriptionSoil,
      disabled: false,
    ),
    _ToolConfig(
      key: AppServiceKey.climateMap,
      iconPath: AppSvg.climaticaMap,
      disabled: false,
    ),
    _ToolConfig(
      key: AppServiceKey.riskScore,
      iconPath: AppSvg.riskScore,
      disabled: false,
    ),
    _ToolConfig(
      key: AppServiceKey.marketPrice,
      iconPath: AppSvg.marketPrice,
      disabled: false,
    ),
    _ToolConfig(
      key: AppServiceKey.resilience,
      iconPath: AppSvg.resilience,
      disabled: false,
    ),
  ];

  Text _fallbackTitle(
    AppLocalizations l10n,
    AppServiceKey key,
    BuildContext context,
  ) {
    switch (key) {
      case AppServiceKey.forecast:
        return Text(
          l10n.toolsForecastWidget,
          style: AppTextStyles.bodyMedium(),
        );
      case AppServiceKey.earlyAlerts:
        return Text(
          l10n.toolsEarlyAlertsWidget,
          style: AppTextStyles.bodyMedium(),
        );
      case AppServiceKey.sowingCalendar:
        return Text(
          l10n.toolsSowingCalendarWidget,
          style: AppTextStyles.bodyMedium(),
        );
      case AppServiceKey.library:
        return Text(l10n.toolsLibraryWidget, style: AppTextStyles.bodyMedium());
      case AppServiceKey.soilDescriptor:
        return Text(
          l10n.toolsSoilDescriptorWidget,
          style: AppTextStyles.bodyMedium(),
        );
      case AppServiceKey.climateMap:
        return Text(
          l10n.toolsClimateMapWidget,
          style: AppTextStyles.bodyMedium(),
        );
      case AppServiceKey.riskScore:
        return Text(
          l10n.toolsRiskScoreWidget,
          style: AppTextStyles.bodyMedium(),
        );
      case AppServiceKey.marketPrice:
        return Text(
          l10n.toolsMarketPriceWidget,
          style: AppTextStyles.bodyMedium(),
        );
      case AppServiceKey.resilience:
        return Text(
          l10n.toolsResilienceWidget,
          style: AppTextStyles.bodyMedium(),
        );
      case AppServiceKey.sowingDate:
        return Text(
          l10n.toolsSowingDateWidget,
          style: AppTextStyles.bodyMedium(),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final Map<String, CountryServiceModel> byNameKey = {
      for (final s in services) s.nameKey: s,
    };

    final visible = <_ResolvedTool>[];
    for (final cfg in _catalog) {
      final service = byNameKey[cfg.key.value];
      if (service == null) continue;

      visible.add(
        _ResolvedTool(
          service: service,
          title: _fallbackTitle(l10n, cfg.key, context),
          iconPath: cfg.iconPath,
          disabled: cfg.disabled,
        ),
      );
    }

    if (visible.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.toolsSectionTitleWidget,
            style: AppTextStyles.bodyMedium()
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = (constraints.maxWidth - _gap) / 2;

              return Wrap(
                spacing: _gap,
                runSpacing: _gap,
                alignment: WrapAlignment.center,
                children: [
                  for (final item in visible)
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: _cardHeight),
                      child: SizedBox(
                        width: itemWidth,
                        child: _ToolButton(
                          title: item.title,
                          iconPath: item.iconPath,
                          iconSize: _iconSize,
                          padding: _cardPadding,
                          disabled: item.disabled,
                          onTap: item.disabled
                              ? null
                              : () => onTap?.call(item.service),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ToolButton extends StatefulWidget {
  final Text title;
  final String iconPath;
  final double iconSize;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final bool disabled;

  const _ToolButton({
    required this.title,
    required this.iconPath,
    required this.iconSize,
    required this.padding,
    required this.disabled,
    this.onTap,
  });

  @override
  State<_ToolButton> createState() => _ToolButtonState();
}

class _ToolButtonState extends State<_ToolButton> {
  bool _pressed = false;

  void _setPressed(bool v) {
    if (_pressed == v) return;
    setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final splash = theme.colorScheme.primary.withValues(alpha: 0.12);
    final highlight = theme.colorScheme.primary.withValues(alpha: 0.07);

    return IgnorePointer(
      ignoring: widget.disabled,
      child: Opacity(
        opacity: widget.disabled ? 0.45 : 1.0,
        child: AnimatedScale(
          scale: _pressed && !widget.disabled ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          child: Material(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(AppSpacing.radius),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSpacing.radius),
              splashColor: widget.disabled ? Colors.transparent : splash,
              highlightColor: widget.disabled ? Colors.transparent : highlight,
              onTap: widget.onTap,
              onTapDown: (_) {
                if (!widget.disabled) _setPressed(true);
              },
              onTapCancel: () => _setPressed(false),
              onTapUp: (_) => _setPressed(false),
              child: Padding(
                padding: widget.padding,
                child: Row(
                  children: [
                    CachedImageWidget(
                      path: widget.iconPath,
                      width: widget.iconSize,
                      height: widget.iconSize,
                      svgScale: 1,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: widget.title),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolConfig {
  final AppServiceKey key;
  final String iconPath;
  final bool disabled;

  const _ToolConfig({
    required this.key,
    required this.iconPath,
    required this.disabled,
  });
}

class _ResolvedTool {
  final CountryServiceModel service;
  final Text title;
  final String iconPath;
  final bool disabled;

  const _ResolvedTool({
    required this.service,
    required this.title,
    required this.iconPath,
    required this.disabled,
  });
}
