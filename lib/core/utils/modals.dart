import 'package:flutter/material.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';

void showAlertModal({
  required BuildContext context,
  required String title,
  required String message,
  bool showActionsButtons = true,
  bool barrierDismissible = true,
  VoidCallback? onAccept,
  VoidCallback? onCancel,
  String? acceptText,
  String? cancelText,
  Color? acceptButtonColor,
  Color? cancelButtonColor,
}) {
  final l10n = AppLocalizations.of(context)!;
  final theme = Theme.of(context);

  showDialog(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (_) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: showActionsButtons
          ? [
              if (cancelText != null)
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: cancelButtonColor ?? Colors.red,
                  ),
                  child: Text(cancelText),
                  onPressed: () {
                    Navigator.pop(context);
                    onCancel?.call;
                  },
                ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: acceptButtonColor ?? theme.primaryColor,
                ),
                onPressed: () {
                  Navigator.pop(context);
                  onAccept?.call;
                },
                child: Text(acceptText ?? l10n.close),
              ),
            ]
          : [],
    ),
  );
}
