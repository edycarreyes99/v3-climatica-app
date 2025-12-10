import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:v3_climatica_app/domain/validators/text_field_validator.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class ClimaticaTextFieldWidget extends StatelessWidget {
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

  const ClimaticaTextFieldWidget({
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
    this.showCharCounter = false
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveController = fieldValidator?.controller ?? controller;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(labelText, style: textLabelStyle ?? theme.textTheme.titleMedium),
        SizedBox(height: spacing),
        TextField(
          controller: effectiveController,
          focusNode: focusNode,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          obscureText: obscureText,
          onEditingComplete: onEditingComplete,
          onSubmitted: onSubmitted,
          maxLength: maxLength,
          maxLines: maxLines,
          minLines: minLines,
          readOnly: readOnly,
          inputFormatters: inputFormatters,
          onTap: onTap,
          enabled: enabled,
          decoration: InputDecoration(
            hintText: hintText,
            errorText: fieldValidator?.error,
            suffixIcon:
                effectiveController != null &&
                    effectiveController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: Colors.grey),
                    onPressed: () {
                      effectiveController.clear();
                      fieldValidator?.clearIfValid();
                    },
                  )
                : null,
            counterText: showCharCounter ? null : '',
          ),
          onChanged: (value) {
            fieldValidator?.clearIfValid();
          },
        ),
      ],
    );
  }
}
