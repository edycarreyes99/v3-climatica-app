import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/constants/app_flags.dart';
import 'package:v3_climatica_app/core/widgets/privacy_policy_text_widget.dart';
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
    final l10n = AppLocalizations.of(context)!;

    switch (provider.status) {
      case PhoneRegistrationStatus.success:
        provider.reset();
        notif.showSuccess(
          title: l10n.phoneRegistrationOtpSentTitle,
          message: l10n.phoneRegistrationOtpSentMessage,
          onConfirm: () {
            Navigator.push(
              notif.navigatorKey.currentContext!,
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
      builder: (_, __) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (provider.status == PhoneRegistrationStatus.loadingCountry &&
        provider.countries.isEmpty) {
      return const AppPageWidget(
        scroll: false,
        child: CircularProgressIndicator(),
      );
    }

    return AppPageWidget(
      scroll: true,
      showBackButton: false,
      child: Form(
        key: provider.formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: AppSpacing.sm),
            SvgPicture.asset(
              AppSvg.bannerApp,
              width: MediaQuery.of(context).size.width * 0.6,
            ),
            const SizedBox(height: AppSpacing.lg),

            SvgPicture.asset(AppSvg.phoneRegistration, height: 100),
            const SizedBox(height: AppSpacing.sm),

            Builder(
              builder: (context) {
                return Text(
                  l10n.phoneRegistrationTitle,
                  style: AppTextStyles.displayMedium(),
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.phoneRegistrationCountryLabel,
                style: AppTextStyles.bodyMediumBold(),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),

            DropdownButtonFormField<CountryModel>(
              decoration: InputDecoration(
                hintText: l10n.phoneRegistrationCountryPlaceholder,
                hintStyle: AppTextStyles.bodyLarge()
              ),
              items: provider.countries.map((country) {
                final flagPath = AppFlags.getFlag(country.isoAlpha2Code);
                return DropdownMenuItem(
                  value: country,
                  child: Row(
                    children: [
                      if (flagPath != null)
                        SvgPicture.asset(flagPath, height: 20, width: 28),
                      const SizedBox(width: 8),
                      Text('${country.name} (${country.entryNumber})' , style: AppTextStyles.bodyMediumBold(),),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                provider.changeCountry(value);
                provider.formKey.currentState?.validate();
              },
              validator: (value) => value == null
                  ? l10n.phoneRegistrationCountryErrorEmpty
                  : null,
            ),

            const SizedBox(height: AppSpacing.xs),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.phoneRegistrationPhoneLabel,
                style: AppTextStyles.bodyMediumBold(),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),

            TextFormField(
              controller: provider.phoneValidator.controller,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(
                  provider.maxDigitsForCountry(provider.selectedCountry),
                ),
              ],
              decoration: InputDecoration(
                hintText: l10n.phoneRegistrationPhonePlaceholder,
                hintStyle: AppTextStyles.bodyMedium()
              ),
              validator: (_) => provider.phoneValidator.error,
              onChanged: (_) {
                provider.phoneValidator.clearIfValid();
                provider.formKey.currentState?.validate();
              },
            ),

            const SizedBox(height: AppSpacing.lg),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: provider.isLoading
                    ? null
                    : () async => await provider.submit(),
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

            const SizedBox(height: AppSpacing.xxl),
            const PrivacyPolicyWidget(),
          ],
        ),
      ),
    );
  }
}
