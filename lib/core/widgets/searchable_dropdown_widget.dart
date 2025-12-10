import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/validators/text_field_validator.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class SearchableDropdown<T> extends FormField<T> {
  final TextFieldValidator? fieldValidator;

  SearchableDropdown({
    super.key,
    super.initialValue,
    String? Function(T?)? validator,
    required List<DropdownMenuEntry<T>> entries,
    TextEditingController? controller,
    this.fieldValidator,
    ValueChanged<T?>? onSelected,
    String? label,
    String? hintText,
    String? errorText,
    Icon? leadingIcon,
    Color fillColor = Colors.white,
    double borderRadius = AppSpacing.searchableDropdownBorderRadius,
  }) : super(
         autovalidateMode: AutovalidateMode.onUserInteraction,
         validator: (value) {
           if (fieldValidator != null) {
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
                   fieldValidator?.controller ?? controller!;

               final hasExternalError = fieldValidator?.error != null;
               final displayErrorText =
                   fieldValidator?.error ?? errorText ?? state.errorText;

               return Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   DropdownMenu<T>(
                     width: double.infinity,
                     controller: effectiveController,
                     enableFilter: true,
                     requestFocusOnTap: true,
                     leadingIcon: leadingIcon,
                     label: label != null ? Text(label) : null,
                     hintText: hintText ?? l10n.selectAnOption,
                     inputDecorationTheme: InputDecorationTheme(
                       contentPadding: const EdgeInsets.symmetric(
                         horizontal:
                             AppSpacing.searchableDropdownHorizontalPadding,
                         vertical: AppSpacing.searchableDropdownVerticalPadding,
                       ),
                       filled: true,
                       fillColor: fillColor,
                       enabledBorder: OutlineInputBorder(
                         borderRadius: BorderRadius.circular(borderRadius),
                         borderSide: BorderSide(
                           color: hasExternalError || state.hasError
                               ? theme.colorScheme.error
                               : theme.primaryColor,
                           width: 1,
                         ),
                       ),
                       border: OutlineInputBorder(
                         borderRadius: BorderRadius.circular(borderRadius),
                         borderSide: BorderSide(color: theme.primaryColor),
                       ),
                     ),
                     menuStyle: MenuStyle(
                       fixedSize: WidgetStatePropertyAll(
                         Size(dropdownWidth, double.nan),
                       ),
                       backgroundColor: const WidgetStatePropertyAll<Color>(
                         Colors.white,
                       ),
                       elevation: const WidgetStatePropertyAll<double>(4),
                       surfaceTintColor: const WidgetStatePropertyAll<Color>(
                         Colors.white,
                       ),
                       shape: WidgetStatePropertyAll<RoundedRectangleBorder>(
                         RoundedRectangleBorder(
                           borderRadius: BorderRadius.circular(
                             AppSpacing.searchableDropdownBorderRadius,
                           ),
                         ),
                       ),
                     ),
                     dropdownMenuEntries: entries,
                     onSelected: (value) {
                       state.didChange(value);
                       fieldValidator?.clearIfValid();
                       onSelected?.call(value);
                     },
                   ),
                   if (displayErrorText != null)
                     Padding(
                       padding: const EdgeInsets.only(
                         top: AppSpacing.searchableDropdownLabelSpacing,
                         left: AppSpacing.searchableDropdownHorizontalPadding,
                       ),
                       child: Text(
                         displayErrorText,
                         style: TextStyle(
                           color: theme.colorScheme.error,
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
