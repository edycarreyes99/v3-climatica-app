import 'package:flutter/material.dart';

void showSnackBar({
  required BuildContext context,
  required String message,
  bool isErrorSnackBar = false,
  Color snackBarColor = Colors.black45,
  bool showActionLabel = false,
  String? actionLabel,
  VoidCallback? onActionPressed,
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isErrorSnackBar ? Colors.red : snackBarColor,
      action: showActionLabel
          ? SnackBarAction(
              label: actionLabel ?? "",
              onPressed: onActionPressed ?? () {},
            )
          : null,
    ),
  );
}
