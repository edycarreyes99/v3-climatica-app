import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/app_service_key_enum.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/domain/models/service_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class ToolsGridWidget extends StatelessWidget {
  final List<CountryServiceModel> services;
  final void Function(CountryServiceModel service)? onTap;

  const ToolsGridWidget({super.key, required this.services, this.onTap});

  static const double _gap = 12;
  static const double _cardHeight = 76;
  static const double _iconSize = 40;
  static const EdgeInsets _cardPadding = EdgeInsets.all(14);

  static const List<_ToolConfig> _catalog = [
    _ToolConfig(key: AppServiceKey.forecast, iconPath: AppSvg.forecast),
    _ToolConfig(key: AppServiceKey.earlyAlerts, iconPath: AppSvg.earlyWarnings),
    _ToolConfig(
      key: AppServiceKey.sowingCalendar,
      iconPath: AppSvg.sowingCalendar,
    ),
    _ToolConfig(key: AppServiceKey.library, iconPath: AppSvg.library),
    _ToolConfig(
      key: AppServiceKey.soilDescriptor,
      iconPath: AppSvg.descriptionSoil,
    ),
    _ToolConfig(key: AppServiceKey.climateMap, iconPath: AppSvg.climaticaMap),
    _ToolConfig(key: AppServiceKey.riskScore, iconPath: AppSvg.riskScore),
  ];

  Text _fallbackTitle(
    AppLocalizations l10n,
    AppServiceKey key,
    BuildContext context,
  ) {
    final theme = Theme.of(context);

    switch (key) {
      case AppServiceKey.forecast:
        return Text(
          l10n.toolsForecastWidget,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        );
      case AppServiceKey.earlyAlerts:
        return Text(
          l10n.toolsEarlyAlertsWidget,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        );
      case AppServiceKey.sowingCalendar:
        return Text(
          l10n.toolsSowingCalendarWidget,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        );
      case AppServiceKey.library:
        return Text(
          l10n.toolsLibraryWidget,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        );
      case AppServiceKey.soilDescriptor:
        return Text(
          l10n.toolsSoilDescriptorWidget,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        );
      case AppServiceKey.climateMap:
        return Text(
          l10n.toolsClimateMapWidget,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        );
      case AppServiceKey.riskScore:
        return Text(
          l10n.toolsRiskScoreWidget,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
        ),
      );
    }

    if (visible.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.toolsSectionTitleWidget,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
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
                    SizedBox(
                      width: itemWidth,
                      height: _cardHeight,
                      child: _ToolButton(
                        title: item.title,
                        iconPath: item.iconPath,
                        iconSize: _iconSize,
                        padding: _cardPadding,
                        onTap: () => onTap?.call(item.service),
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

  const _ToolButton({
    required this.title,
    required this.iconPath,
    required this.iconSize,
    required this.padding,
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

    Container(color: theme.cardColor);
    Color bg = theme.cardColor;
    final splash = theme.colorScheme.primary.withValues(alpha: 0.12);
    final highlight = theme.colorScheme.primary.withValues(alpha: 0.07);

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          splashColor: splash,
          highlightColor: highlight,
          onTap: widget.onTap,
          onTapDown: (_) => _setPressed(true),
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
    );
  }
}

class _ToolConfig {
  final AppServiceKey key;
  final String iconPath;

  const _ToolConfig({required this.key, required this.iconPath});
}

class _ResolvedTool {
  final CountryServiceModel service;
  final Text title;
  final String iconPath;

  const _ResolvedTool({
    required this.service,
    required this.title,
    required this.iconPath,
  });
}
