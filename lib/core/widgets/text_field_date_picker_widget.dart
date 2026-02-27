import 'package:flutter/material.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/core/validators/text_field_validator.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class TextFieldDatePickerWidget extends FormField<String> {
  final String labelText;
  final String? hintText;
  final FocusNode? focusNode;
  final TextStyle? textLabelStyle;
  final double spacing;
  final TextFieldValidator? fieldValidator;
  final TextEditingController? controller;
  final bool enabled;
  final ValueChanged<DateTime>? onDateSelected;
  final AutovalidateMode autovalidateMode;

  TextFieldDatePickerWidget({
    super.key,
    this.controller,
    required this.labelText,
    this.hintText,
    this.focusNode,
    this.textLabelStyle,
    this.spacing = AppSpacing.textFieldLabelSpacing,
    this.fieldValidator,
    this.enabled = true,
    this.onDateSelected,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    ValueChanged<String>? onChanged,
  }) : super(
         validator: (value) {
           if (fieldValidator != null) {
             fieldValidator.validateField();
             return fieldValidator.error;
           }
           return null;
         },
         autovalidateMode: autovalidateMode,
         builder: (FormFieldState<String> state) {
           final effectiveController = fieldValidator?.controller ?? controller;
           return Builder(
             builder: (context) {
               final theme = Theme.of(context);
               Future<void> selectDate(BuildContext context) async {
                 final l10n = AppLocalizations.of(context)!;
                 final DateTime? picked = await showDatePicker(
                   context: context,
                   initialDate: DateTime.now(),
                   firstDate: DateTime(1900),
                   lastDate: DateTime(2101),
                   confirmText: l10n.acceptText,
                   cancelText: l10n.btnCancel,
                 );
                 if (picked != null) {
                   String formattedDate =
                       '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
                   effectiveController?.text = formattedDate;
                   state.didChange(formattedDate);
                   onChanged?.call(formattedDate);
                   onDateSelected?.call(picked);
                   fieldValidator?.clearIfValid();
                 }
               }

               final displayErrorText = fieldValidator?.error ?? state.errorText;
               return Column(
                 mainAxisAlignment: MainAxisAlignment.center,
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Text(labelText, style: textLabelStyle ?? AppTextStyles.bodyMediumBold()),
                   SizedBox(height: spacing),
                   TextField(
                     controller: effectiveController,
                     focusNode: focusNode,
                     readOnly: true,
                     onTap: () => selectDate(context),
                     enabled: enabled,
                     decoration: InputDecoration(
                       fillColor: AppColors.inputForeground,
                       hintStyle: AppTextStyles.bodyMedium(),
                       hintText: hintText,
                       errorText: displayErrorText,
                       contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
                         borderSide: const BorderSide(color: Colors.red, width: 1),
                       ),
                       focusedErrorBorder: OutlineInputBorder(
                         borderRadius: BorderRadius.circular(AppDimens.radius),
                         borderSide: const BorderSide(color: Colors.red, width: 2),
                       ),
                       border: OutlineInputBorder(
                         borderRadius: BorderRadius.circular(15),
                         borderSide: BorderSide(color: theme.primaryColor),
                       ),
                       suffixIcon: Icon(Icons.calendar_today, color: theme.primaryColor),
                       counterText: '',
                     ),
                     onChanged: (value) {
                       state.didChange(value);
                       onChanged?.call(value);
                       fieldValidator?.clearIfValid();
                     },
                   ),
                 ],
               );
             },
           );
         },
       );
}
