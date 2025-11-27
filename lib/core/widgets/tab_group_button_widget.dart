import 'package:flutter/material.dart';

class TabGroupButtonWidget<T> extends StatelessWidget {
  final ValueChanged<T>? onSelect;
  final T value;
  final bool? active;
  final String label;

  const TabGroupButtonWidget({
    super.key,
    required this.label,
    this.onSelect,
    required this.value,
    this.active,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => onSelect?.call(value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ?? false
              ? theme.colorScheme.primary.withOpacity(0.2)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.primaryColor, width: 1),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: theme.primaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
