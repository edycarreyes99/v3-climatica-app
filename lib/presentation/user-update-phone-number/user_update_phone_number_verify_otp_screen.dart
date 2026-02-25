import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/providers/user_provider.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/user-update-phone-number/user_update_phone_number_verify_otp_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class UserUpdatePhoneNumberVerifyOtpScreen extends StatefulWidget {
  final String newPhone;

  const UserUpdatePhoneNumberVerifyOtpScreen({
    super.key,
    required this.newPhone,
  });

  @override
  State<UserUpdatePhoneNumberVerifyOtpScreen> createState() =>
      _UserUpdatePhoneNumberVerifyOtpScreenState();
}

class _UserUpdatePhoneNumberVerifyOtpScreenState
    extends State<UserUpdatePhoneNumberVerifyOtpScreen> {
  late final UserUpdatePhoneNumberVerifyOtpProvider provider;

  @override
  void initState() {
    super.initState();
    provider = locator<UserUpdatePhoneNumberVerifyOtpProvider>();
    provider.setNewPhone(widget.newPhone);
    provider.resetState();
    provider.addListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.startResendCountdown();
    });
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() async {
    if (!mounted) return;
    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;

    switch (provider.status) {
      case UserUpdatePhoneNumberVerifyOtpStatus.success:
        notif.showSuccess(
          title: l10n.profilePhoneUpdateSuccessTitle,
          message: l10n.profilePhoneUpdateSuccessMessage,
          onConfirm: () async {
            Navigator.of(context).popUntil((route) => route.isFirst);
            await locator<UserProvider>().refresh();
            await locator<AppBootstrapper>().refreshMainData();
          },
        );
        break;

      case UserUpdatePhoneNumberVerifyOtpStatus.invalidOtp:
        notif.showValidationError(
          title: l10n.codeVerificationDialogErrorTitle,
          message: l10n.codeVerificationDialogErrorMessage,
        );
        provider.resetStatus();
        break;

      case UserUpdatePhoneNumberVerifyOtpStatus.resendSuccess:
        notif.showSuccess(
          title: l10n.codeVerificationDialogResentTitle,
          message: l10n.codeVerificationDialogResentMessage,
        );
        provider.resetStatus();
        break;

      case UserUpdatePhoneNumberVerifyOtpStatus.resendError:
        notif.showValidationError(
          title: l10n.codeVerificationDialogResentTitle,
          message: l10n.codeVerificationResendError,
        );
        provider.resetStatus();
        break;

      case UserUpdatePhoneNumberVerifyOtpStatus.error:
        notif.showSystemError();
        provider.resetStatus();
        break;

      default:
        break;
    }
  }

  void _onOtpChanged(String value, int index) {
    if (value.isNotEmpty && index < 3) {
      provider.otpFocusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      provider.otpFocusNodes[index - 1].requestFocus();
    }

    if (provider.otpControllers.every((c) => c.text.isNotEmpty)) {
      FocusScope.of(context).unfocus();
      provider.verifyAndUpdate();
    }

    setState(() {}); // To update error states if typing
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: provider,
      builder: (context, _) {
        return AppPageWidget(
          showAppBar: true,
          appBarTitle: l10n.profileVerifyNewPhoneTitle,
          scroll: true,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: AppSpacing.sm),
              SvgPicture.asset(
                AppSvg.updateUserPhoneNumber,
                width: 200,
              ),
              const SizedBox(height: AppSpacing.xl),

              Text(
                l10n.codeVerificationTitle,
                style: AppTextStyles.bodyLargeBold(),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),

              Text(
                l10n.codeVerificationSubtitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium(color: AppColors.muted),
              ),
              const SizedBox(height: AppSpacing.lg),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  4,
                  (index) {
                    final isError =
                        provider.showErrors && provider.otpControllers[index].text.isEmpty;
                    return SizedBox(
                      width: 55,
                      height: 60,
                      child: TextField(
                        controller: provider.otpControllers[index],
                        focusNode: provider.otpFocusNodes[index],
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        maxLength: 1,
                        style: AppTextStyles.displayMedium(),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        ],
                        decoration: InputDecoration(
                          counterText: '',
                          filled: true,
                          fillColor: theme.inputDecorationTheme.fillColor,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color:
                                  isError ? AppColors.error : AppColors.muted.withValues(alpha: 0.3),
                              width: isError ? 2 : 1,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: isError ? AppColors.error : AppColors.primary,
                              width: 2,
                            ),
                          ),
                        ),
                        onChanged: (value) => _onOtpChanged(value, index),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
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
                        Text(l10n.codeVerificationNoCode, style: AppTextStyles.bodyMedium()),
                        GestureDetector(
                          onTap: canResend ? provider.resendOtp : null,
                          child: Text(
                            canResend ? l10n.codeVerificationResend : mmss(secondsLeft),
                            style: AppTextStyles.bodySmallBold().copyWith(
                              color: canResend ? AppColors.primary : AppColors.muted,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              if (provider.showErrors && provider.otpControllers.any((c) => c.text.isEmpty))
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(
                    l10n.codeVerificationErrorEmpty,
                    style: AppTextStyles.bodySmall(color: AppColors.error),
                  ),
                ),

              const SizedBox(height: AppSpacing.xl),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: provider.isLoading ? null : provider.verifyAndUpdate,
                  child: provider.isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(l10n.btnContinue),
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Text(
                  l10n.btnCancel,
                  style: AppTextStyles.bodyMedium(color: AppColors.error),
                ),
              ),

              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        );
      },
    );
  }
}
