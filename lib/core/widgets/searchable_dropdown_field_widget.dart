import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/validators/text_field_validator.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class SearchableDropdownFieldWidget<T> extends FormField<T> {
  final TextFieldValidator? fieldValidator;

  SearchableDropdownFieldWidget({
    super.key,
    super.initialValue,
    String? Function(T?)? validator,
    required List<DropdownMenuEntry<T>> entries,
    TextEditingController? controller,
    this.fieldValidator,
    ValueChanged<T?>? onSelected,
    required String label,
    String? hintText,
    Widget? leadingIcon,
    TextStyle? labelTextStyle,
    Color fillColor = AppColors.inputForeground,
    double spacing = AppSpacing.textFieldLabelSpacing,
    double menuHeight = 250.0,
    bool enabled = true,
  }) : super(
         autovalidateMode: AutovalidateMode.onUserInteraction,
         validator: (value) {
           if (fieldValidator != null) {
             if (value != null) {
               try {
                 final entry = entries.firstWhere((e) => e.value == value);
                 fieldValidator.controller.text = entry.label;
               } catch (_) {
                 fieldValidator.controller.text = value.toString();
               }
             } else {
               fieldValidator.controller.clear();
             }
             fieldValidator.validateField();
             return fieldValidator.isValid ? null : fieldValidator.error;
           }
           return validator?.call(value);
         },
         builder: (FormFieldState<T> state) {
           return LayoutBuilder(
             builder: (context, constraints) {
               final theme = Theme.of(context);
               final l10n = AppLocalizations.of(context)!;

               final dropdownWidth = constraints.biggest.width;
               final effectiveController =
                   fieldValidator?.controller ?? controller;
               if (effectiveController != null && state.value != null) {
                 try {
                   final entry = entries.firstWhere(
                     (e) => e.value == state.value,
                   );
                   if (effectiveController.text != entry.label) {
                     effectiveController.text = entry.label;
                   }
                 } catch (_) {}
               }

               final displayErrorText =
                   fieldValidator?.error ?? state.errorText;

               return Column(
                 mainAxisSize: MainAxisSize.min,
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Text(
                     label,
                     style: labelTextStyle ?? AppTextStyles.bodyMediumBold(),
                   ),
                   SizedBox(height: spacing),

                   DropdownMenu<T>(
                     width: dropdownWidth,
                     controller: effectiveController,
                     enabled: enabled,
                     initialSelection: state.value,
                     enableFilter: true,
                     requestFocusOnTap: true,
                     menuHeight: menuHeight,
                     textStyle: AppTextStyles.bodyMedium(color: enabled ? AppColors.text : AppColors.gray),
                     trailingIcon: Icon(
                       Icons.keyboard_arrow_down,
                       color: theme.primaryColor.withValues(alpha: 0.5),
                     ),
                     selectedTrailingIcon: Icon(
                       Icons.keyboard_arrow_up,
                       color: theme.primaryColor.withValues(alpha: 0.5),
                     ),
                     hintText: hintText ?? l10n.selectAnOption,
                     inputDecorationTheme: InputDecorationTheme(
                       hintStyle: AppTextStyles.bodyMedium(),
                       filled: true,
                       fillColor: enabled ? fillColor : AppColors.cardColor,
                       constraints: BoxConstraints.tightFor(
                         height: AppSpacing.textFieldsHeight,
                       ),
                       contentPadding: const EdgeInsets.symmetric(
                         horizontal: 12,
                         vertical: 0,
                       ),
                       enabledBorder: OutlineInputBorder(
                         borderRadius: BorderRadius.circular(AppDimens.radius),
                         borderSide: BorderSide(
                           color: theme.primaryColor.withValues(alpha: 0.5),
                           width: 1,
                         ),
                       ),
                       disabledBorder: OutlineInputBorder(
                         borderRadius: BorderRadius.circular(AppDimens.radius),
                         borderSide: BorderSide(
                           color: theme.primaryColor.withValues(alpha: 0.2),
                           width: 1,
                         ),
                       ),
                       focusedBorder: OutlineInputBorder(
                         borderRadius: BorderRadius.circular(AppDimens.radius),
                         borderSide: BorderSide(
                           color: theme.primaryColor,
                           width: 2,
                         ),
                       ),
                       errorBorder: OutlineInputBorder(
                         borderRadius: BorderRadius.circular(AppDimens.radius),
                         borderSide: const BorderSide(
                           color: AppColors.error,
                           width: 1,
                         ),
                       ),
                       focusedErrorBorder: OutlineInputBorder(
                         borderRadius: BorderRadius.circular(AppDimens.radius),
                         borderSide: const BorderSide(
                           color: AppColors.error,
                           width: 2,
                         ),
                       ),
                       errorStyle: const TextStyle(height: 0, fontSize: 0),
                     ),

                     menuStyle: MenuStyle(
                       backgroundColor: const WidgetStatePropertyAll<Color>(
                         Colors.white,
                       ),
                       elevation: const WidgetStatePropertyAll<double>(4),
                       shape: WidgetStatePropertyAll<RoundedRectangleBorder>(
                         RoundedRectangleBorder(
                           borderRadius: BorderRadius.circular(
                             AppDimens.radius,
                           ),
                         ),
                       ),
                     ),
                     dropdownMenuEntries: entries,
                     onSelected: (value) {
                       state.didChange(value);
                       onSelected?.call(value);
                       fieldValidator?.clearIfValid();
                       if (effectiveController != null && value != null) {
                         try {
                           final entry = entries.firstWhere(
                             (e) => e.value == value,
                           );
                           effectiveController.text = entry.label;
                         } catch (_) {}
                       }
                     },
                   ),

                   if (displayErrorText != null)
                     Padding(
                       padding: const EdgeInsets.only(top: 5, left: 10),
                       child: Text(
                         displayErrorText,
                         style: AppTextStyles.bodyMedium().copyWith(
                           color: AppColors.error,
                           fontSize: 12,
                         ),
                       ),
                     ),
                 ],
               );
             },
           );
         },
       );
}
