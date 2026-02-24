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
import 'package:v3_climatica_app/presentation/update-user-phone-number/update_user_phone_number_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/presentation/update-user-phone-number/update_user_phone_number_verify_otp_screen.dart';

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
        notif.showSuccess(
          title: l10n.notification,
          message: l10n.profilePhoneAlreadyExistsMessage,
        );
        break;

      case UpdateUserPhoneNumberStateEnum.samePhoneError:
        notif.hideLoading();
        notif.showSuccess(
          title: l10n.notification,
          message: l10n.profilePhoneSameAsCurrentMessage,
        );
        break;

      case UpdateUserPhoneNumberStateEnum.noConnectionError:
        notif.hideLoading();
        notif.showSuccess(
          title: l10n.notification,
          message: l10n.profilePhoneUpdateNoInternetMessage,
        );
        break;

      case UpdateUserPhoneNumberStateEnum.otpSent:
        notif.hideLoading();
        notif.showSuccess(
          title: l10n.notification,
          message: l10n.phoneRegistrationOtpSentMessage,
          onConfirm: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => UpdateUserPhoneNumberVerifyOtpScreen(
                  newPhone: provider.newPhoneValidator.controller.text.trim(),
                ),
              ),
            );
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

    return AnimatedBuilder(
      animation: provider,
      builder: (context, _) {
        return AppPageWidget(
          showAppBar: true,
          appBarTitle: l10n.profileUpdatePhoneNumberScreenTitle,
          scroll: true,
          padding: EdgeInsets.zero,
          footerHeight: AppDimens.footerHeight,
          footerPadding: AppDimens.footerPadding,
          footer: _buildFooterButton(provider, l10n),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Form(
              key: provider.formKey,
              child: _buildPhoneInputForm(provider, l10n),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPhoneInputForm(
    UpdateUserPhoneNumberProvider provider,
    AppLocalizations l10n,
  ) {
    if (provider.isLoadingCountry) {
      return const Center(child: CircularProgressIndicator());
    }

    final countryEntries = provider.selectedCountry != null
        ? [
            DropdownMenuEntry<String>(
              value: provider.selectedCountry!.isoAlpha2Code,
              label:
                  '${provider.selectedCountry!.name} (+${provider.selectedCountry!.entryNumber})',
            ),
          ]
        : <DropdownMenuEntry<String>>[];

    final selectedIso = provider.selectedCountry?.isoAlpha2Code;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgPicture.asset(AppSvg.updateUserPhoneNumber, width: 250),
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
              provider.maxDigitsForCountry(provider.selectedCountry),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFooterButton(
    UpdateUserPhoneNumberProvider provider,
    AppLocalizations l10n,
  ) {
    final isLoading = provider.status == UpdateUserPhoneNumberStateEnum.loading;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : () => provider.sendVerificationOtp(),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(l10n.btnContinue),
      ),
    );
  }
}
