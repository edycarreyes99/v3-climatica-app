import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class FilledCardWidget extends StatefulWidget {
  final Widget child;
  final double borderRadius;
  final Color fillColor;
  final double padding;

  const FilledCardWidget({
    super.key,
    required this.child,
    this.borderRadius = AppSpacing.buttonGroupBorderRadius * 2,
    this.fillColor = AppColors.cardColor,
    this.padding = AppSpacing.sm,
  });

  @override
  State<FilledCardWidget> createState() => _FilledCardWidgetState();
}

class _FilledCardWidgetState extends State<FilledCardWidget> {
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        color: widget.fillColor,
      ),
      child: Padding(padding: EdgeInsets.all(widget.padding), child: widget.child),
    );
  }
}
