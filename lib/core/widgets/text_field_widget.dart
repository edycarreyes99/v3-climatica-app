import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:v3_climatica_app/core/validators/text_field_validator.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class ClimaticaTextFieldWidget extends FormField<String> {
  final String labelText;
  final String? hintText;
  final FocusNode? focusNode;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onSubmitted;
  final int? maxLength;
  final int maxLines;
  final int? minLines;
  final bool readOnly;
  final VoidCallback? onTap;
  final TextStyle? textLabelStyle;
  final double spacing;
  final List<TextInputFormatter>? inputFormatters;
  final bool showMaxString;
  final TextFieldValidator? fieldValidator;
  final TextEditingController? controller;
  final bool enabled;
  final bool showCharCounter;
  final bool isDatePickerMode;
  final ValueChanged<DateTime>? onDateSelected;

  ClimaticaTextFieldWidget({
    super.key,
    this.controller,
    required this.labelText,
    this.hintText,
    this.focusNode,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onEditingComplete,
    this.onSubmitted,
    this.maxLength,
    this.maxLines = 1,
    this.minLines,
    this.readOnly = false,
    this.onTap,
    this.textLabelStyle,
    this.spacing = AppSpacing.textFieldLabelSpacing,
    this.inputFormatters,
    this.showMaxString = true,
    this.fieldValidator,
    this.enabled = true,
    this.showCharCounter = false,
    this.isDatePickerMode = false,
    this.onDateSelected,
    ValueChanged<String>? onChanged,
  }) : super(
    autovalidateMode: AutovalidateMode.onUserInteraction,
    builder: (FormFieldState<String> state) {
      final effectiveController =
          fieldValidator?.controller ?? controller;

      return Builder(
        builder: (context) {
          final theme = Theme.of(context);

          Future<void> selectDate(BuildContext context) async {
            final DateTime? picked = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: DateTime(2101),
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

          final displayErrorText =
              fieldValidator?.error ?? state.errorText;

          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                labelText,
                style: textLabelStyle ??
                    theme.textTheme.titleMedium?.copyWith(
                      color: theme.primaryColor,
                    ),
              ),
              SizedBox(height: spacing),
              TextField(
                controller: effectiveController,
                focusNode: focusNode,
                keyboardType: isDatePickerMode ? null : keyboardType,
                textInputAction: textInputAction,
                obscureText: obscureText,
                onEditingComplete: onEditingComplete,
                onSubmitted: onSubmitted,
                maxLength: maxLength,
                maxLines: maxLines,
                minLines: minLines,
                readOnly: isDatePickerMode || readOnly,
                inputFormatters: inputFormatters,
                onTap:
                isDatePickerMode ? () => selectDate(context) : onTap,
                enabled: enabled,
                decoration: InputDecoration(
                  hintText: hintText,
                  errorText: displayErrorText,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(
                      color: theme.primaryColor,
                      width: 1,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: theme.primaryColor),
                  ),
                  suffixIcon: isDatePickerMode
                      ? Icon(
                    Icons.calendar_today,
                    color: theme.primaryColor,
                  )
                      : (effectiveController != null &&
                      effectiveController.text.isNotEmpty
                      ? IconButton(
                    icon: const Icon(
                      Icons.clear,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      effectiveController.clear();
                      state.didChange('');
                      onChanged?.call('');
                      fieldValidator?.clearIfValid();
                    },
                  )
                      : null),
                  counterText: showCharCounter ? null : '',
                ),
                onChanged: (value) {
                  state.didChange(value);
                  onChanged?.call(value);
                  fieldValidator?.clearIfValid();
                },
              ),
              if (maxLength != null && showMaxString && !showCharCounter)
                Padding(
                  padding: const EdgeInsets.only(left: 15, top: 5),
                  child: Text(
                    'Max: $maxLength',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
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