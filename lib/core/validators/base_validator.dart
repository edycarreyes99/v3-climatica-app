import 'package:flutter/material.dart';

abstract class BaseValidator<T> extends ChangeNotifier {
  final TextEditingController controller = TextEditingController();
  String? error;
  bool get isValid => error == null;

  /// validate the value and return an error message if invalid, otherwise null
  String? validate(T value);

  /// validate the current field value
  void validateField() {
    error = validate(controller.text as T);
    notifyListeners();
  }

  /// clear error if the current field value is valid
  void clearIfValid() {
    final result = validate(controller.text as T);
    if (result == null) {
      error = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
