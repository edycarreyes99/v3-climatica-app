import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/validators/text_field_validator.dart';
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
    TextStyle? labelTextStyle,
    Color fillColor = Colors.white,
    double borderRadius = AppSpacing.searchableDropdownBorderRadius,
    double spacing = AppSpacing.searchableDropdownLabelSpacing,
    bool isSearchable = true,
    double menuHeight = 200.0,
  }) : super(
    autovalidateMode: AutovalidateMode.onUserInteraction,
    validator: (value) {
      if (fieldValidator != null) {
        if (value != null) {
          try {
            final entry = entries.firstWhere((e) => e.value == value);
            fieldValidator.controller.text = entry.label;
          } catch (e) {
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

          final hasExternalError = fieldValidator?.error != null;
          final displayErrorText =
              fieldValidator?.error ?? errorText ?? state.errorText;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (label != null && label.isNotEmpty) ...[
                Text(
                  label,
                  style: labelTextStyle ??
                      theme.textTheme.titleMedium?.copyWith(
                        color: theme.primaryColor,
                      ),
                ),
                SizedBox(height: spacing),
              ],
              DropdownMenu<T>(
                width: dropdownWidth,
                controller: effectiveController,
                enableFilter: isSearchable,
                requestFocusOnTap: isSearchable,
                menuHeight: menuHeight,
                leadingIcon: leadingIcon,
                hintText: hintText ?? l10n.selectAnOption,
                inputDecorationTheme: InputDecorationTheme(
                  filled: true,
                  fillColor: fillColor,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.textFieldVerticalPadding,
                    horizontal: AppSpacing.textFieldHorizontalPadding,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(borderRadius),
                    borderSide: BorderSide(
                      color: hasExternalError || state.hasError
                          ? theme.colorScheme.error
                          : theme.primaryColor,
                      width: 1,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(borderRadius),
                    borderSide: BorderSide(
                      color: Colors.red[900]!,
                      width: 1,
                    ),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(borderRadius),
                    borderSide: BorderSide(
                      color: Colors.red[900]!,
                      width: 1.5,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(borderRadius),
                    borderSide: BorderSide(color: theme.primaryColor),
                  ),
                ),
                menuStyle: MenuStyle(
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
                      fontSize: 12.5,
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