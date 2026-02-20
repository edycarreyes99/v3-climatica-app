import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:v3_climatica_app/core/validators/text_field_validator.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class TextFieldWidget extends FormField<String> {
  final String labelText;
  final String? hintText;
  final FocusNode? focusNode;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int? maxLength;
  final int maxLines;
  final List<TextInputFormatter>? inputFormatters;
  final TextFieldValidator? fieldValidator;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final bool enabled;

  TextFieldWidget({
    super.key,
    required this.labelText,
    this.hintText,
    this.focusNode,
    this.obscureText = false,
    this.keyboardType,
    this.maxLength,
    this.maxLines = 1,
    this.inputFormatters,
    this.fieldValidator,
    this.onChanged,
    this.validator,
    this.enabled = true,
  }) : super(
         initialValue: fieldValidator?.controller.text ?? '',
         validator: (value) {
           if (fieldValidator != null) {
             fieldValidator.validateField();
             if (!fieldValidator.isValid) return fieldValidator.error;
           }
           return validator?.call(value);
         },
         autovalidateMode: AutovalidateMode.onUserInteraction,
         builder: (FormFieldState<String> state) {
           final controller = fieldValidator?.controller;

           return Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               Text(labelText, style: AppTextStyles.bodyMediumBold()),
               const SizedBox(height: AppSpacing.textFieldLabelSpacing),
               TextField(
                 controller: controller,
                 focusNode: focusNode,
                 keyboardType: keyboardType,
                 obscureText: obscureText,
                 maxLength: maxLength,
                 maxLines: maxLines,
                 inputFormatters: inputFormatters,
                 enabled: enabled,
                  style: AppTextStyles.bodyMedium(color: enabled ? AppColors.text : AppColors.gray),
                  decoration: InputDecoration(
                    hintStyle: AppTextStyles.bodyMedium(),
                    hintText: hintText,
                    errorText: state.errorText,
                    counterText: '',
                    filled: true,
                    fillColor: enabled ? Colors.white : AppColors.cardColor,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDimens.radius),
                      borderSide: BorderSide(
                        color: AppColors.primary.withValues(alpha: 0.5),
                        width: 1,
                      ),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDimens.radius),
                      borderSide: BorderSide(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDimens.radius),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 2,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDimens.radius),
                      borderSide: const BorderSide(color: AppColors.error, width: 1),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDimens.radius),
                      borderSide: const BorderSide(color: AppColors.error, width: 2),
                    ),
                  ),
                 onChanged: (value) {
                   state.didChange(value);
                   onChanged?.call(value);
                   fieldValidator?.clearIfValid();
                 },
               ),
               if (state.hasError) const SizedBox(height: AppSpacing.xxs),
             ],
           );
         },
       );
}
