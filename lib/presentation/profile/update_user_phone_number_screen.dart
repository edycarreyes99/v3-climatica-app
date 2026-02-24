import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/providers/user_provider.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/searchable_dropdown_field_widget.dart';
import 'package:v3_climatica_app/core/widgets/text_field_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/profile/update_user_phone_number_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class UpdateUserPhoneNumberScreen extends StatefulWidget {
  const UpdateUserPhoneNumberScreen({super.key});

  @override
  State<UpdateUserPhoneNumberScreen> createState() =>
      _UpdateUserPhoneNumberScreenState();
}

class _UpdateUserPhoneNumberScreenState
    extends State<UpdateUserPhoneNumberScreen> {
  late final UpdateUserPhoneNumberProvider provider;
  bool _initialized = false;

  final FocusNode _newPhoneFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    provider = locator<UpdateUserPhoneNumberProvider>();
    provider.resetState();
    provider.addListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await provider.init();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final l10n = AppLocalizations.of(context)!;
      provider.configureValidators(
        requiredMessage: l10n.phoneRegistrationPhoneErrorEmpty,
        minLengthMessage: l10n.phoneRegistrationPhoneErrorMinLength,
        maxLengthMessage: l10n.phoneRegistrationPhoneErrorMaxLength,
        invalidMessage: l10n.phoneRegistrationPhoneErrorInvalid,
      );
      _initialized = true;
    }
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    _newPhoneFocusNode.dispose();
    super.dispose();
  }

  void _providerListener() async {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;

    switch (provider.status) {
      case UpdateUserPhoneNumberStateEnum.success:
        notif.hideLoading();
        notif.showSuccess(
          title: l10n.profilePhoneUpdateSuccessTitle,
          message: l10n.profilePhoneUpdateSuccessMessage,
          onConfirm: () async {
            Navigator.of(context).pop();
            await locator<UserProvider>().refresh();
            await locator<AppBootstrapper>().refreshMainData();
          },
        );
        break;

      case UpdateUserPhoneNumberStateEnum.alreadyExistsError:
        notif.hideLoading();
        notif.showValidationError(
          title: l10n.confirm,
          message: l10n.profilePhoneAlreadyExistsMessage,
        );
        break;

      case UpdateUserPhoneNumberStateEnum.invalidOtp:
        notif.hideLoading();
        notif.showValidationError(
          title: l10n.codeVerificationDialogErrorTitle,
          message: l10n.codeVerificationDialogErrorMessage,
        );
        break;

      case UpdateUserPhoneNumberStateEnum.resendSuccess:
        notif.showSuccess(
          title: l10n.codeVerificationDialogSuccessTitle,
          message: l10n.codeVerificationDialogSuccessTitle,
        );
        break;

      case UpdateUserPhoneNumberStateEnum.resendError:
        notif.showSystemError();
        break;

      case UpdateUserPhoneNumberStateEnum.samePhoneError:
        notif.showValidationError(
          title: l10n.notification,
          message: l10n.profilePhoneSameAsCurrentMessage,
        );
        break;

      case UpdateUserPhoneNumberStateEnum.otpSent:
        notif.showSuccess(
          title: l10n.phoneRegistrationOtpSentTitle,
          message: l10n.phoneRegistrationOtpSentMessage,
          onConfirm: () {
            provider.switchToOtpFlow();
          },
        );
        break;

      case UpdateUserPhoneNumberStateEnum.error:
        notif.showSystemError();
        break;

      case UpdateUserPhoneNumberStateEnum.validateError:
        if (provider.newPhoneValidator.error != null) {
          _newPhoneFocusNode.requestFocus();
        }
        break;

      default:
        break;
    }

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isOtpFlow =
        provider.flowState == UpdateUserPhoneNumberFlowEnum.otp;

    return AnimatedBuilder(
      animation: provider,
      builder: (context, _) {
        return AppPageWidget(
          showAppBar: true,
          appBarTitle: l10n.profileUpdatePhoneNumberScreenTitle,
          scroll: true,
          padding: EdgeInsets.zero,
          footerHeight: isOtpFlow ? 0 : AppDimens.footerHeight,
          footerPadding: isOtpFlow ? EdgeInsets.zero : AppDimens.footerPadding,
          footer: isOtpFlow ? null : _buildFooterButton(provider, l10n),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Form(
              key: provider.formKey,
              child: Column(
                children: [
                  if (provider.flowState == UpdateUserPhoneNumberFlowEnum.input)
                    _buildPhoneInputForm(provider, l10n)
                  else
                    _buildOtpVerificationForm(provider, l10n),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPhoneInputForm(
      UpdateUserPhoneNumberProvider provider, AppLocalizations l10n) {
    if (provider.isLoadingCountry) {
      return const Center(child: CircularProgressIndicator());
    }

    final countryEntries = provider.countries.map((c) {
      return DropdownMenuEntry<String>(
        value: c.isoAlpha2Code,
        label: '${c.name} (+${c.entryNumber})',
      );
    }).toList();

    final selectedIso = provider.selectedCountry?.isoAlpha2Code;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgPicture.asset(
          AppSvg.updateUserPhoneNumber,
          width: 250,
        ),
        const SizedBox(height: AppSpacing.xxl),
        SearchableDropdownFieldWidget<String>(
          label: l10n.phoneRegistrationCountryLabel,
          hintText: l10n.phoneRegistrationCountryPlaceholder,
          initialValue: selectedIso,
          entries: countryEntries,
          enabled: false,
          onSelected: (_) {},
        ),
        const SizedBox(height: AppSpacing.sm),
        TextFieldWidget(
          labelText: l10n.phoneRegistrationPhoneLabel,
          fieldValidator: provider.currentPhoneValidator,
          enabled: false,
        ),
        const SizedBox(height: AppSpacing.sm),
        const Divider(),
        const SizedBox(height: AppSpacing.sm),
        TextFieldWidget(
          labelText: l10n.profileNewPhoneLabel,
          hintText: l10n.profileNewPhoneHintText,
          fieldValidator: provider.newPhoneValidator,
          focusNode: _newPhoneFocusNode,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(
                provider.maxDigitsForCountry(provider.selectedCountry)),
          ],
        ),
      ],
    );
  }

  Widget _buildOtpVerificationForm(
      UpdateUserPhoneNumberProvider provider, AppLocalizations l10n) {
    final theme = Theme.of(context);

    return Column(
      children: [
        SvgPicture.asset(AppSvg.smsCodeVerification, width: 80),
        const SizedBox(height: AppSpacing.sm),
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
            (index) => SizedBox(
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
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: AppColors.muted.withValues(alpha: 0.3),
                    ),
                  ),
                ),
                onChanged: (value) {
                  if (value.isNotEmpty && index < 3) {
                    provider.otpFocusNodes[index + 1].requestFocus();
                  } else if (value.isEmpty && index > 0) {
                    provider.otpFocusNodes[index - 1].requestFocus();
                  }
                  if (provider.otpControllers.every((c) => c.text.isNotEmpty)) {
                    provider.executePhoneUpdate();
                  }
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
          child: ValueListenableBuilder<int>(
            valueListenable: provider.resendCountdown,
            builder: (_, secondsLeft, __) {
              final canResend = secondsLeft == 0;
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.codeVerificationNoCode,
                    style: AppTextStyles.bodyMedium(),
                  ),
                  GestureDetector(
                    onTap: canResend ? () => provider.resendOtp() : null,
                    child: Text(
                      canResend
                          ? l10n.codeVerificationResend
                          : _formatTime(secondsLeft),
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
        const SizedBox(height: AppSpacing.xl),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: provider.status == UpdateUserPhoneNumberStateEnum.loading
                ? null
                : () => provider.executePhoneUpdate(),
            child: provider.status == UpdateUserPhoneNumberStateEnum.loading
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
          onTap: () => provider.revertToInput(),
          child: Text(
            l10n.btnCancel,
            style: AppTextStyles.bodyMedium(color: AppColors.error),
          ),
        ),
      ],
    );
  }

  String _formatTime(int t) {
    final m = (t ~/ 60).toString().padLeft(2, '0');
    final s = (t % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Widget _buildFooterButton(
      UpdateUserPhoneNumberProvider provider, AppLocalizations l10n) {
    final isLoading = provider.status == UpdateUserPhoneNumberStateEnum.loading;
    final isInputState =
        provider.flowState == UpdateUserPhoneNumberFlowEnum.input;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading
            ? null
            : () => isInputState
                ? provider.sendVerificationOtp()
                : provider.executePhoneUpdate(),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : Text(isInputState ? l10n.btnContinue : l10n.save),
      ),
    );
  }
}

