import 'package:flutter/services.dart';

class DecimalTextInputFormatter extends TextInputFormatter {
  final int decimalRange;
  final int? maxIntegerDigits;
  final double? maxValue;

  DecimalTextInputFormatter({
    required this.decimalRange,
    this.maxIntegerDigits,
    this.maxValue,
  }) : assert(decimalRange >= 0);

  final _validChars = RegExp(r'^[0-9.]+$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text;

    // Allow empty
    if (text.isEmpty) return newValue;

    // Don't allow characters other than digits and dot
    if (!_validChars.hasMatch(text)) return oldValue;

    // Only one dot allowed
    if ('.'.allMatches(text).length > 1) return oldValue;

    // If starts with '.', convert to '0.'
    if (text == '.') {
      text = '0.';
    }

    // Split integer and decimal parts
    final parts = text.split('.');
    final integerPart = parts[0];
    final decimalPart = parts.length > 1 ? parts[1] : '';

    // Limit integer digits if requested
    if (maxIntegerDigits != null && integerPart.length > maxIntegerDigits!) {
      return oldValue;
    }

    // Limit decimal digits
    if (decimalPart.length > decimalRange) return oldValue;

    // Limit max value if requested
    if (maxValue != null) {
      final parsed = double.tryParse(text);
      if (parsed != null && parsed > maxValue!) return oldValue;
    }

    // Keep cursor position sensible
    final selectionIndex =
        text.length - (newValue.text.length - newValue.selection.end);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: selectionIndex.clamp(0, text.length),
      ),
    );
  }
}
