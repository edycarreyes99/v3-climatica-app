import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class OutlinedCardWidget extends StatefulWidget {
  final Widget child;
  final Color borderColor;
  final double width;
  final double borderRadius;
  final double padding;

  const OutlinedCardWidget({
    super.key,
    required this.child,
    this.borderColor = AppColors.primary,
    this.width = 1.0,
    this.borderRadius = AppSpacing.buttonGroupBorderRadius * 2,
    this.padding = AppSpacing.sm,
  });

  @override
  State<OutlinedCardWidget> createState() => _OutlinedCardWidgetState();
}

class _OutlinedCardWidgetState extends State<OutlinedCardWidget> {
  final double width = 1;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: widget.borderColor, width: widget.width),
        borderRadius: BorderRadius.circular(widget.borderRadius),
      ),
      child: Padding(padding: EdgeInsets.all(widget.padding), child: widget.child),
    );
  }
}
