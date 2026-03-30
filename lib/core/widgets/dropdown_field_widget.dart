import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class DropdownFieldWidget<T> extends StatelessWidget {
  final String labelText;
  final T? initialValue;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? hintText;
  final String? Function(T?)? validator;
  final bool enabled;
  final AutovalidateMode autovalidateMode;
  final bool isExpanded;

  const DropdownFieldWidget({
    super.key,
    required this.labelText,
    required this.items,
    this.initialValue,
    this.onChanged,
    this.hintText,
    this.validator,
    this.enabled = true,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.isExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(labelText, style: AppTextStyles.bodyMediumBold()),
        const SizedBox(height: AppSpacing.textFieldLabelSpacing),
        DropdownButtonFormField<T>(
          initialValue: initialValue,
          items: items,
          isExpanded: true,
          isDense: true,
          onChanged: enabled ? onChanged : null,
          validator: validator,
          autovalidateMode: autovalidateMode,
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: theme.primaryColor.withValues(alpha: 0.5),
          ),
          style: AppTextStyles.bodyMedium(),
          decoration: InputDecoration(
            hintStyle: AppTextStyles.bodyMedium().copyWith(
              overflow: TextOverflow.ellipsis,
            ),
            hintText: hintText,
            hintMaxLines: 1,
            filled: true,
            fillColor: AppColors.inputForeground,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimens.radius),
              borderSide: BorderSide(
                color: theme.primaryColor.withValues(alpha: 0.5),
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimens.radius),
              borderSide: BorderSide(color: theme.primaryColor, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimens.radius),
              borderSide: const BorderSide(color: AppColors.error, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimens.radius),
              borderSide: const BorderSide(color: AppColors.error, width: 2),
            ),
            errorStyle: const TextStyle(color: AppColors.error, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
