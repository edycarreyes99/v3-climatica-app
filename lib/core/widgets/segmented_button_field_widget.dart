import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class SegmentedButtonFieldWidget<T> extends StatelessWidget {
  final String labelText;
  final T? initialValue;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? hintText;
  final String? Function(T?)? validator;
  final bool enabled;
  final AutovalidateMode autovalidateMode;

  const SegmentedButtonFieldWidget({
    super.key,
    required this.labelText,
    required this.items,
    this.initialValue,
    this.onChanged,
    this.hintText,
    this.validator,
    this.enabled = true,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
  });

  @override

  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FormField<T>(
      initialValue: initialValue,
      validator: validator,
      autovalidateMode: autovalidateMode,
      builder: (state) {
        final selectedValue = state.value;
        final errorText = state.errorText;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(labelText, style: AppTextStyles.bodyMediumBold()),
            const SizedBox(height: AppSpacing.textFieldLabelSpacing),

            SizedBox(
              height: AppSpacing.textFieldsHeight,
              child: Align(
                alignment: Alignment.centerLeft,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: items.map((item) {
                      final value = item.value;
                      final isSelected =
                          value != null && value == selectedValue;

                      final bgColor = isSelected
                          ? theme.primaryColor
                          : AppColors.inputForeground;

                      final textColor = isSelected
                          ? Colors.white
                          : theme.primaryColor;

                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppDimens.radius),
                          onTap: (!enabled || value == null)
                              ? null
                              : () {
                                  state.didChange(value);
                                  onChanged?.call(value);
                                },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: enabled
                                  ? bgColor
                                  : bgColor.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(AppDimens.radius),
                            ),
                            child: Center(
                              child: DefaultTextStyle(
                                style: AppTextStyles.bodyMedium().copyWith(
                                  color: enabled
                                      ? textColor
                                      : textColor.withValues(alpha: 0.5),
                                ),
                                child: item.child,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),

            if (errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: 5, left: 10),
                child: Text(
                  errorText,
                  style: AppTextStyles.bodyMedium().copyWith(
                    color: AppColors.error,
                    fontSize: 12,
                  ),
                ),
              )
            else
              const SizedBox(height: AppSpacing.xxs),
          ],
        );
      },
    );
  }
}
