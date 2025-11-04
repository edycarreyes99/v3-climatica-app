import 'base_validator.dart';

/// Validator for text fields with customizable rules.
class TextFieldValidator extends BaseValidator<String> {
  int? minLength;
  int? maxLength;

  final String emptyMessage;
  final String? shortMessage;
  final String? longMessage;
  final String? invalidMessage;
  final RegExp? pattern;

  TextFieldValidator({
    this.minLength,
    this.maxLength,
    this.pattern,
    required this.emptyMessage,
    this.shortMessage,
    this.longMessage,
    this.invalidMessage,
  });

  @override
  String? validate(String value) {
    if (value.isEmpty) return emptyMessage;

    if (minLength != null && value.length < minLength!) {
      return _formatMessage(shortMessage ?? '');
    }

    if (maxLength != null && value.length > maxLength!) {
      return _formatMessage(longMessage ?? '');
    }

    if (pattern != null && !pattern!.hasMatch(value)) {
      return invalidMessage;
    }

    return null;
  }

  /// Replace placeholders in messages with actual values.
  String _formatMessage(String message) {
    return message
        .replaceAll('@MinLength', '${minLength ?? ''}')
        .replaceAll('@MaxLength', '${maxLength ?? ''}');
  }

  /// update validation rules dynamically
  void updateRules({int? newMinLength, int? newMaxLength}) {
    minLength = newMinLength ?? minLength;
    maxLength = newMaxLength ?? maxLength;
    notifyListeners();
  }
}
