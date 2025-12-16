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
  final bool required;

  TextFieldValidator({
    this.minLength,
    this.maxLength,
    this.pattern,
    required this.emptyMessage,
    this.shortMessage,
    this.longMessage,
    this.invalidMessage,
    this.required = false,
  });

  @override
  String? validate(String value) {
    if (value.isEmpty) {
      if (required) {
        return emptyMessage;
      }
      return null;
    }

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

  String _formatMessage(String message) {
    return message
        .replaceAll('@MinLength', '${minLength ?? ''}')
        .replaceAll('@MaxLength', '${maxLength ?? ''}');
  }

  void updateRules({int? newMinLength, int? newMaxLength}) {
    minLength = newMinLength ?? minLength;
    maxLength = newMaxLength ?? maxLength;
    notifyListeners();
  }
}
