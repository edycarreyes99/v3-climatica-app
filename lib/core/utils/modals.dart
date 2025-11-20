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
                  onAccept?.call();
                },
                child: Text(acceptText ?? l10n.close),
              ),
            ]
          : [],
    ),
  );
}

void showLoadingModal({required BuildContext context, String? message}) {
  final l10n = AppLocalizations.of(context)!;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      title: Text(
        message ?? l10n.loadingMessage,
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      ),
      content: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [CircularProgressIndicator(padding: EdgeInsets.all(20))],
      ),
    ),
  );
}

void hideLoadingModal({required BuildContext context}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  if (navigator.canPop()) {
    navigator.pop();
  }
}

void showErrorModal({
  required BuildContext context,
  String? title,
  String? message,
  VoidCallback? onAccept,
  String? acceptText,
}) {
  final l10n = AppLocalizations.of(context)!;
  final theme = Theme.of(context);

  ScaffoldMessenger.of(context).hideCurrentSnackBar();

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        message ?? title ?? l10n.unexpectedErrorOccurredTryAgainLater,
        style: const TextStyle(color: Colors.white),
      ),
      backgroundColor: theme.colorScheme.error,
      action: onAccept != null
          ? SnackBarAction(
              label: acceptText ?? l10n.close,
              textColor: Colors.white,
              onPressed: onAccept,
            )
          : null,
      duration: const Duration(seconds: 4),
    ),
  );
}
