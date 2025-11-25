import 'package:flutter/material.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';

class NotificationService {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  BuildContext get _context => navigatorKey.currentContext!;
  AppLocalizations get l10n => AppLocalizations.of(_context)!;

  bool _loadingVisible = false;

  ThemeData get _theme => Theme.of(_context);
  ColorScheme get _colors => _theme.colorScheme;
  TextTheme get _text => _theme.textTheme;

  void showSystemError([String? message]) {
    showSnackbar(
      message ?? l10n.unexpectedErrorOccurredTryAgainLater,
      color: _colors.error,
    );
  }

  void showSnackbar(String message, {Color? color}) {
    ScaffoldMessenger.of(_context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: _text.bodyMedium?.copyWith(color: Colors.white),
        ),
        backgroundColor: color ?? _colors.primary,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> showValidationError({
    required String title,
    required String message,
    String? button,
    VoidCallback? onConfirm,
  }) async {
    await showDialog(
      context: _context,
      barrierDismissible: true,
      builder: (_) => AlertDialog(
        backgroundColor: _colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          title,
          style: _text.titleLarge?.copyWith(color: _colors.onSurface),
        ),
        content: Text(
          message,
          style: _text.bodyMedium?.copyWith(color: _colors.onSurface),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(_context);
              onConfirm?.call();
            },
            child: Text(
              button ?? l10n.accept,
              style: _text.titleMedium?.copyWith(
                color: _colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SUCCESS → MODAL
  // ============================================================
  Future<void> showSuccess({
    required String title,
    required String message,
    VoidCallback? onConfirm,
    bool dismissible = true,
  }) async {
    await showDialog(
      context: _context,
      barrierDismissible: dismissible,
      builder: (_) => AlertDialog(
        backgroundColor: _colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          title,
          style: _text.titleLarge?.copyWith(color: _colors.onSurface),
        ),
        content: Text(
          message,
          style: _text.bodyMedium?.copyWith(color: _colors.onSurface),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(_context);
              onConfirm?.call();
            },
            child: Text(
              l10n.accept,
              style: _text.titleMedium?.copyWith(
                color: _colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> showLoading({String? message}) async {
    if (_loadingVisible) return;
    _loadingVisible = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: _context,
        barrierDismissible: false,
        barrierColor: Colors.black45,
        builder: (_) => PopScope(
          canPop: false,
          child: Dialog(
            backgroundColor: _colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: _colors.primary),
                  const SizedBox(width: 20),
                  Flexible(
                    child: Text(
                      message ?? l10n.loadingMessage,
                      style: _text.bodyLarge?.copyWith(
                        color: _colors.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Future<void> hideLoading() async {
    if (!_loadingVisible) return;
    _loadingVisible = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(_context, rootNavigator: true).pop();
    });
  }

  Future<bool?> showConfirmDialog({
    required String title,
    required String message,
    String? confirmText,
    String? cancelText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) async {
    return showDialog<bool>(
      context: _context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: _colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          title,
          style: _text.titleLarge?.copyWith(color: _colors.onSurface),
        ),
        content: Text(
          message,
          style: _text.bodyMedium?.copyWith(color: _colors.onSurface),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(_context, false);
              onCancel?.call();
            },
            child: Text(
              cancelText ?? l10n.btnCancel,
              style: TextStyle(color: _colors.primary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _colors.primary,
              foregroundColor: _colors.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              Navigator.pop(_context, true);
              onConfirm?.call();
            },
            child: Text(confirmText ?? l10n.accept),
          ),
        ],
      ),
    );
  }
}
