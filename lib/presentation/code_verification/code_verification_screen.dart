import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/domain/providers/sync_provider.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/choose_user_type/choose_user_type_screen.dart';
import 'package:v3_climatica_app/presentation/code_verification/code_verification_provider.dart';
import 'package:v3_climatica_app/presentation/sync_screen.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class CodeVerificationScreen extends StatefulWidget {
  final String countryCode;
  final String phone;

  const CodeVerificationScreen({
    super.key,
    required this.countryCode,
    required this.phone,
  });

  @override
  State<CodeVerificationScreen> createState() => _CodeVerificationScreenState();
}

class _CodeVerificationScreenState extends State<CodeVerificationScreen> {
  final List<TextEditingController> _controllers = List.generate(
    4,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());
  String? _errorText; // Only for UI-level validation (not from provider)

  @override
  void initState() {
    super.initState();

    final provider = locator<CodeVerificationProvider>();
    // wait context is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      locator<CodeVerificationProvider>().startResendCountdown();
    });
    // Listen for changes in state automatically
    provider.addListener(() async {
      if (!mounted) return;
      await _handleAuthStatus(context, provider);
    });
  }

  Future<void> _handleAuthStatus(
    BuildContext context,
    CodeVerificationProvider provider,
  ) async {
    final l10n = AppLocalizations.of(context)!;

    switch (provider.status) {
      case CodeVerificationStatus.verifysuccess:
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            title: Text(l10n.codeVerificationDialogSuccessTitle),
            content: Text(l10n.codeVerificationDialogSuccessMessage),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          SyncScreen(forceSync: true),
                    ),
                    (route) => false,
                  );
                },
                child: Text(l10n.btnContinue),
              ),
            ],
          ),
        );
        break;

      case CodeVerificationStatus.verifyerror:
        await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(l10n.codeVerificationDialogErrorTitle),
            content: Text(l10n.codeVerificationDialogErrorMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.accept),
              ),
            ],
          ),
        );
        break;

      case CodeVerificationStatus.resendSuccess:
        await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(l10n.codeVerificationDialogResentTitle),
            content: Text(l10n.codeVerificationDialogResentMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.accept),
              ),
            ],
          ),
        );
        break;
      case CodeVerificationStatus.resendError:
        await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(l10n.codeVerificationDialogResentTitle),
            content: Text(l10n.codeVerificationResendError),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.accept),
              ),
            ],
          ),
        );
        break;
      case CodeVerificationStatus.error:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.unexpectedErrorOccurredTryAgainLater),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );

        break;

      default:
        break;
    }
  }

  void _onChanged(
    String value,
    int index,
    CodeVerificationProvider provider,
  ) async {
    // Clear inline error when typing again
    if (_errorText != null) {
      setState(() => _errorText = null);
    }

    // If user starts again from first box, clear all next boxes
    if (index == 0 && value.isNotEmpty) {
      for (int i = 1; i < _controllers.length; i++) {
        _controllers[i].clear();
      }
    }

    // Auto move focus
    if (value.isNotEmpty && index < 3) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    // Auto-submit when all fields are filled
    final code = _controllers.map((c) => c.text).join();
    if (code.length == 4) {
      FocusScope.of(context).unfocus();
      await _submitCode(provider);
    }
  }

  Future<void> _submitCode(CodeVerificationProvider provider) async {
    final l10n = AppLocalizations.of(context)!;

    final code = _controllers.map((c) => c.text).join().trim();

    //  UI validation for incomplete code
    if (code.length < 4) {
      setState(() => _errorText = l10n.codeVerificationErrorEmpty);
      return;
    }

    await provider.verifyCode(widget.countryCode, widget.phone, code);
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final provider = locator<CodeVerificationProvider>();
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(AppSvg.bannerApp, width: 240),
              const SizedBox(height: 40),

              SvgPicture.asset(AppSvg.smsCodeVerification, width: 80),
              const SizedBox(height: 24),

              Text(
                l10n.codeVerificationTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),

              Text(
                l10n.codeVerificationSubtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 32),

              // OTP boxes
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  4,
                  (index) => SizedBox(
                    width: 55,
                    height: 60,
                    child: TextField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      enableInteractiveSelection: true,
                      style: AppTextStyles.displayMedium(AppColors.text),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                      ],
                      decoration: InputDecoration(
                        counterText: '',
                        filled: true,
                        fillColor: theme.inputDecorationTheme.fillColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: AppColors.muted.withValues(alpha: 0.3),
                          ),
                        ),
                      ),
                      onChanged: (value) => _onChanged(value, index, provider),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: ValueListenableBuilder<int>(
                  valueListenable: provider.resendCountdown,
                  builder: (_, secondsLeft, __) {
                    final canResend = secondsLeft == 0;

                    String mmss(int t) {
                      final m = (t ~/ 60).toString().padLeft(2, '0');
                      final s = (t % 60).toString().padLeft(2, '0');
                      return '$m:$s';
                    }

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.codeVerificationNoCode,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                        //timer "MM:SS"
                        GestureDetector(
                          onTap: canResend
                              ? () async {
                                  await provider.resendCode(
                                    widget.countryCode,
                                    widget.phone,
                                  );
                                }
                              : null,
                          child: Text(
                            canResend
                                ? l10n.codeVerificationResend
                                : mmss(secondsLeft), // "05:00", "04:59", ...
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: canResend
                                  ? AppColors.primary
                                  : AppColors.muted.withValues(alpha: 0.6),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              //  Inline error only for validation
              if (_errorText != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _errorText!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

              const SizedBox(height: 40),

              // Continue button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: provider.isLoading
                      ? null
                      : () async => await _submitCode(provider),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: provider.isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          l10n.btnContinue,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 20),

              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Text(
                  l10n.btnCancel,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                l10n.codeVerificationTerms,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
