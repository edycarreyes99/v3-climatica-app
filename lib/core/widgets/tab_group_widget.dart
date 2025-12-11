import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class TabGroupWidget<T> extends StatefulWidget {
  final String label;
  final TextStyle? labelStyle;
  final double labelSpacing;
  final double buttonsSpacing;
  final List<TabGroupButtonWidget<T>> children;
  final ValueChanged<T> onSelectionChange;
  final T? initialSelectedValue;

  const TabGroupWidget({
    super.key,
    required this.label,
    required this.children,
    required this.onSelectionChange,
    this.initialSelectedValue,
    this.labelSpacing = AppSpacing.tabGroupLabelSpacing,
    this.buttonsSpacing = AppSpacing.buttonGroupBetweenSpacing,
    this.labelStyle,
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
      setState(() {
        selectedValue = widget.initialSelectedValue;
      });
    }
  }

  void _onButtonSelect(T value) {
    setState(() {
      selectedValue = value;
    });
    widget.onSelectionChange(value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: widget.labelSpacing,
      children: [
        Text(
          widget.label,
          style: widget.labelStyle ??
              textTheme.titleMedium?.copyWith(color: theme.primaryColor),
        ),
        Row(
          spacing: widget.buttonsSpacing,
          children: widget.children.map((child) {
            return Expanded(
              child: TabGroupButtonWidget<T>(
                label: child.label,
                value: child.value,
                active: child.value == selectedValue,
                onSelect: _onButtonSelect,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}