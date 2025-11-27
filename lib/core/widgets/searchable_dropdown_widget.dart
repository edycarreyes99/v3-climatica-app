import 'package:flutter/material.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';

class SearchableDropdown<T> extends FormField<T> {
  SearchableDropdown({
    super.key,
    super.initialValue,
    super.validator,
    required List<DropdownMenuEntry<T>> entries,
    required TextEditingController controller,
    ValueChanged<T?>? onSelected,
    String? label,
    String? hintText,
    String? errorText,
    Icon? leadingIcon,
    Color fillColor = Colors.white,
    double borderRadius = 15.0,
  }) : super(
         autovalidateMode: AutovalidateMode.onUserInteraction,
         builder: (FormFieldState<T> state) {
           return LayoutBuilder(
             builder: (context, constraints) {
               final theme = Theme.of(context);
               final l10n = AppLocalizations.of(context)!;
               final dropdownWidth = constraints.biggest.width;

               return Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   DropdownMenu<T>(
                     width: double.infinity,
                     controller: controller,
                     enableFilter: true,
                     requestFocusOnTap: true,
                     leadingIcon: leadingIcon,
                     label: label != null ? Text(label) : null,
                     hintText: hintText ?? l10n.selectAnOption,
                     inputDecorationTheme: InputDecorationTheme(
                       contentPadding: const EdgeInsets.symmetric(
                         horizontal: 12,
                         vertical: 12,
                       ),
                       filled: true,
                       fillColor: fillColor,
                       enabledBorder: OutlineInputBorder(
                         borderRadius: BorderRadius.circular(borderRadius),
                         borderSide: BorderSide(
                           color: theme.primaryColor,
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
                           borderRadius: BorderRadius.circular(20),
                         ),
                       ),
                     ),
                     dropdownMenuEntries: entries,
                     onSelected: (value) {
                       state.didChange(value);
                       onSelected?.call(value);
                     },
                   ),
                   if (state.hasError)
                     Padding(
                       padding: const EdgeInsets.only(top: 6, left: 12),
                       child: Text(
                         errorText ?? state.errorText!,
                         style: const TextStyle(color: Colors.red),
                       ),
                     ),
                 ],
               );
             },
           );
         },
       );
}
