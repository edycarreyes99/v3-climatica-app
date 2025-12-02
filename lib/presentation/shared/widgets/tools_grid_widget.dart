import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/app_service_key_enum.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/domain/models/service_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class ToolsGridWidget extends StatelessWidget {
  final List<ServiceModel> services;
  final void Function(ServiceModel service)? onTap;

  const ToolsGridWidget({super.key, required this.services, this.onTap});

  static const double _gap = 12;

  // Ajustes visuales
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

  String _fallbackTitle(AppLocalizations l10n, AppServiceKey key) {
    switch (key) {
      case AppServiceKey.forecast:
        return l10n.toolsForecastWidget;
      case AppServiceKey.earlyAlerts:
        return l10n.toolsEarlyAlertsWidget;
      case AppServiceKey.sowingCalendar:
        return l10n.toolsSowingCalendarWidget;
      case AppServiceKey.library:
        return l10n.toolsLibraryWidget;
      case AppServiceKey.soilDescriptor:
        return l10n.toolsSoilDescriptorWidget;
      case AppServiceKey.climateMap:
        return l10n.toolsClimateMapWidget;
      case AppServiceKey.riskScore:
        return l10n.toolsRiskScoreWidget;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    final Map<String, ServiceModel> byNameKey = {
      for (final s in services) s.nameKey: s,
    };

    final visible = <_ResolvedTool>[];
    for (final cfg in _catalog) {
      final service = byNameKey[cfg.key.value];
      if (service == null || !service.status) continue;

      visible.add(
        _ResolvedTool(
          service: service,
          title: service.name.isNotEmpty
              ? service.name
              : _fallbackTitle(l10n, cfg.key),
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
            style: theme.textTheme.titleMedium,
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
  final String title;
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

    const bg = Color(0xFFEFF3F6);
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
                Expanded(
                  child: Text(
                    widget.title,
                    style: theme.textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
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
  final ServiceModel service;
  final String title;
  final String iconPath;

  const _ResolvedTool({
    required this.service,
    required this.title,
    required this.iconPath,
  });
}
