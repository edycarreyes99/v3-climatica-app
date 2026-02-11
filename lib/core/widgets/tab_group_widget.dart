import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class TabGroupWidget<T> extends StatefulWidget {
  final String label;
  final TextStyle? labelStyle;
  final double labelSpacing;
  final double buttonsSpacing;
  final List<TabGroupButtonWidget<T>> children;
  final ValueChanged<T> onSelectionChange;
  final T? initialSelectedValue;
  final bool showLabel;

  /// true = siempre scroll
  /// false = nunca scroll (Expanded)
  /// null = AUTO (si no cabe -> scroll)
  final bool? scrollable;

  /// ✅ si true, en modo scroll todos los botones tendrán el mismo ancho
  final bool equalWidthWhenScrollable;

  const TabGroupWidget({
    super.key,
    this.label = '',
    required this.children,
    required this.onSelectionChange,
    this.initialSelectedValue,
    this.labelSpacing = AppSpacing.tabGroupLabelSpacing,
    this.buttonsSpacing = AppSpacing.buttonGroupBetweenSpacing,
    this.labelStyle,
    this.showLabel = true,
    this.scrollable,
    this.equalWidthWhenScrollable = true,
  });

  @override
  State<TabGroupWidget<T>> createState() => _TabGroupWidgetState<T>();
}

class _TabGroupWidgetState<T> extends State<TabGroupWidget<T>> {
  T? selectedValue;

  @override
  void initState() {
    super.initState();
    selectedValue = widget.initialSelectedValue;
  }

  @override
  void didUpdateWidget(TabGroupWidget<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSelectedValue != oldWidget.initialSelectedValue) {
      setState(() => selectedValue = widget.initialSelectedValue);
    }
  }

  void _onButtonSelect(T value) {
    setState(() => selectedValue = value);
    widget.onSelectionChange(value);
  }

  double _measureTextWidth(String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();
    return painter.size.width;
  }

  bool _shouldScroll(BoxConstraints constraints) {
    if (widget.scrollable == true) return true;
    if (widget.scrollable == false) return false;

    final availableWidth = constraints.maxWidth;
    const safety = 24.0;

    final textStyle = AppTextStyles.bodyMedium();
    double totalNeeded = 0;

    for (final child in widget.children) {
      final textW = _measureTextWidth(child.label, textStyle);
      final padW = child.horizontalPadding * 2;
      final iconW = child.icon == null ? 0 : (20 + AppSpacing.xs);
      const extra = 2.0;
      totalNeeded += textW + padW + iconW + extra;
    }

    totalNeeded += widget.buttonsSpacing * (widget.children.length - 1);
    return totalNeeded + safety > availableWidth;
  }

  double _maxButtonWidth() {
    final textStyle = AppTextStyles.bodyMedium();
    double maxW = 0;

    for (final child in widget.children) {
      final textW = _measureTextWidth(child.label, textStyle);
      final padW = child.horizontalPadding * 2;
      final iconW = child.icon == null ? 0 : (20 + AppSpacing.xs);
      const extra = 2.0;

      final w = textW + padW + iconW + extra;
      if (w > maxW) maxW = w;
    }

    return maxW;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useScroll = _shouldScroll(constraints);

        if (useScroll) {
          final maxW = widget.equalWidthWhenScrollable
              ? _maxButtonWidth()
              : null;

          final buttons = widget.children.map((child) {
            final button = TabGroupButtonWidget<T>(
              label: child.label,
              value: child.value,
              active: child.value == selectedValue,
              icon: child.icon,
              onSelect: _onButtonSelect,
              verticalPadding: child.verticalPadding,
              horizontalPadding: child.horizontalPadding,
              allowEllipsis: false, // mostrar completo en scroll
            );

            // ✅ mismo ancho para todos
            if (maxW != null) {
              return SizedBox(width: maxW, child: button);
            }
            return button;
          }).toList();

          return SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.showLabel) ...[
                  Text(
                    widget.label,
                    style: widget.labelStyle ?? AppTextStyles.bodyMedium(),
                  ),
                  SizedBox(height: widget.labelSpacing),
                ],
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (int i = 0; i < buttons.length; i++) ...[
                        if (i > 0) SizedBox(width: widget.buttonsSpacing),
                        buttons[i],
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        final expandedButtons = widget.children.map((child) {
          return Expanded(
            child: TabGroupButtonWidget<T>(
              label: child.label,
              value: child.value,
              active: child.value == selectedValue,
              icon: child.icon,
              onSelect: _onButtonSelect,
              verticalPadding: child.verticalPadding,
              horizontalPadding: child.horizontalPadding,
              allowEllipsis: true,
            ),
          );
        }).toList();

        return SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.showLabel) ...[
                Text(
                  widget.label,
                  style: widget.labelStyle ?? AppTextStyles.bodyMedium(),
                ),
                SizedBox(height: widget.labelSpacing),
              ],
              Row(
                children: [
                  for (int i = 0; i < expandedButtons.length; i++) ...[
                    if (i > 0) SizedBox(width: widget.buttonsSpacing),
                    expandedButtons[i],
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
