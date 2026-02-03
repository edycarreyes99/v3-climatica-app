import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/constants/app_flags.dart';
import 'package:v3_climatica_app/core/widgets/privacy_policy_text_widget.dart';
import 'package:v3_climatica_app/core/widgets/dropdown_field_widget.dart';
import 'package:v3_climatica_app/core/widgets/text_field_widget.dart';
import 'package:v3_climatica_app/domain/models/country_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/code_verification/code_verification_screen.dart';
import 'package:v3_climatica_app/presentation/phone_registration/phone_registration_provider.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class PhoneRegistrationScreen extends StatefulWidget {
  const PhoneRegistrationScreen({super.key});

  @override
  State<PhoneRegistrationScreen> createState() =>
      _PhoneRegistrationScreenState();
}

class _PhoneRegistrationScreenState extends State<PhoneRegistrationScreen> {
  late PhoneRegistrationProvider provider;
  bool _initialized = false;
  final notif = locator<NotificationService>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final l10n = AppLocalizations.of(context)!;
      provider = locator<PhoneRegistrationProvider>()
        ..configureMessages(
          phoneEmptyMessage: l10n.phoneRegistrationPhoneErrorEmpty,
          phoneMinLengthMessage: l10n.phoneRegistrationPhoneErrorMinLength,
          phoneMaxLengthMessage: l10n.phoneRegistrationPhoneErrorMaxLength,
          phoneInvalidMessage: l10n.phoneRegistrationPhoneErrorInvalid,
        )
        ..loadInitialData();

      provider.addListener(_providerListener);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;

    switch (provider.status) {
      case PhoneRegistrationStatus.success:
        provider.reset();
        notif.showSuccess(
          title: l10n.phoneRegistrationOtpSentTitle,
          message: l10n.phoneRegistrationOtpSentMessage,
          onConfirm: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CodeVerificationScreen(
                  entryNumber: provider.selectedCountry?.entryNumber ?? 0,
                  phone: provider.phoneValidator.controller.text,
                ),
              ),
            );
          },
        );
        break;
      case PhoneRegistrationStatus.errorRequest:
        provider.reset();
        notif.showValidationError(
          title: l10n.phoneRegistrationPhoneErrorVerificationTitle,
          message: l10n.phoneRegistrationPhoneErrorVerification,
        );
        break;
      case PhoneRegistrationStatus.errorUnexpected:
        provider.reset();
        notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: provider,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (provider.status == PhoneRegistrationStatus.loadingCountry &&
        provider.countries.isEmpty) {
      return const AppPageWidget(
        scroll: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return AppPageWidget(
      scroll: false, // IMPORTANTE: desactiva el scroll del wrapper
      showBackButton: false,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              // Si quieres que al abrir teclado no “reviente”, esto ayuda:
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Form(
                    key: provider.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Spacer(),
                        Column(
                          children: [
                            SvgPicture.asset(
                              AppSvg.bannerApp,
                              width: MediaQuery.of(context).size.width * 0.6,
                            ),
                            SvgPicture.asset(
                              AppSvg.phoneRegistration,
                              height: 100,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              l10n.phoneRegistrationTitle,
                              style: AppTextStyles.bodyMedium(),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.sm),

                            DropdownFieldWidget<CountryModel>(
                              labelText: l10n.phoneRegistrationCountryLabel,
                              hintText:
                                  l10n.phoneRegistrationCountryPlaceholder,
                              value: provider.selectedCountry,
                              items: provider.countries.map((country) {
                                final flagPath = AppFlags.getFlag(
                                  country.isoAlpha2Code,
                                );
                                return DropdownMenuItem(
                                  value: country,
                                  child: Row(
                                    children: [
                                      if (flagPath != null)
                                        SvgPicture.asset(
                                          flagPath,
                                          height: 20,
                                          width: 28,
                                        ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${country.name} (${country.entryNumber})',
                                        style: AppTextStyles.bodyMedium(),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) =>
                                  provider.changeCountry(value),
                              validator: (value) => value == null
                                  ? l10n.phoneRegistrationCountryErrorEmpty
                                  : null,
                            ),

                            const SizedBox(height: AppSpacing.sm),

                            TextFieldWidget(
                              labelText: l10n.phoneRegistrationPhoneLabel,
                              hintText: l10n.phoneRegistrationPhonePlaceholder,
                              fieldValidator: provider.phoneValidator,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(
                                  provider.maxDigitsForCountry(
                                    provider.selectedCountry,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: AppSpacing.sm),

                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: provider.isLoading
                                    ? null
                                    : () => provider.submit(),
                                child: provider.isLoading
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
                            ),

                            const SizedBox(height: AppSpacing.sm),
                            const PrivacyPolicyWidget(),
                          ],
                        ),

                        const Spacer(), 
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
