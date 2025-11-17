import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/constants/app_flags.dart';
import 'package:v3_climatica_app/core/widgets/privacy_policy_text_widget.dart';
import 'package:v3_climatica_app/domain/models/country_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/code_verification/code_verification_screen.dart';
import 'package:v3_climatica_app/presentation/phone_registration/phone_registration_provider.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class PhoneRegistrationScreen extends StatelessWidget {
  const PhoneRegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return ChangeNotifierProvider(
      create: (_) => PhoneRegistrationProvider(
        phoneEmptyMessage: l10n.phoneRegistrationPhoneErrorEmpty,
        phoneMinLengthMessage: l10n.phoneRegistrationPhoneErrorMinLength,
        phoneMaxLengthMessage: l10n.phoneRegistrationPhoneErrorMaxLength,
        phoneInvalidMessage: l10n.phoneRegistrationPhoneErrorInvalid,
      ),
      builder: (context, _) {
        final provider = context.watch<PhoneRegistrationProvider>();

        // Handle status changes
        WidgetsBinding.instance.addPostFrameCallback((_) {
          switch (provider.status) {
            case PhoneRegistrationStatus.success:
              _showSuccessDialog(context, l10n);
              break;

            case PhoneRegistrationStatus.errorRequest:
              _showSnackBar(
                context,
                l10n.phoneRegistrationPhoneErrorVerification,
              );
              break;

            case PhoneRegistrationStatus.errorUnexpected:
              _showSnackBar(context, l10n.unexpectedErrorOccurredTryAgainLater);
              break;

            default:
              break;
          }
        });

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: provider.formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(AppSvg.bannerApp, width: 240),
                    const SizedBox(height: 32),

                    SvgPicture.asset(AppSvg.phoneRegistration, height: 100),
                    const SizedBox(height: 16),

                    Text(
                      l10n.phoneRegistrationTitle,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    DropdownButtonFormField<CountryModel>(
                      decoration: InputDecoration(
                        labelText: l10n.phoneRegistrationCountryLabel,
                        hintText: l10n.phoneRegistrationCountryPlaceholder,
                      ),
                      items: provider.countries.map((country) {
                        final flagPath = AppFlags.getFlag(
                          country.isoAlpha2Code,
                        );
                        return DropdownMenuItem<CountryModel>(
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
                              Text('${country.name} (${country.phoneCode})'),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: provider.changeCountry,
                      validator: (value) {
                        if (value == null) {
                          return l10n.phoneRegistrationCountryErrorEmpty;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: provider.phoneValidator.controller,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: l10n.phoneRegistrationPhoneLabel,
                        hintText: l10n.phoneRegistrationPhonePlaceholder,
                        errorText: provider.phoneValidator.error,
                      ),
                      onChanged: (_) => provider.phoneValidator.clearIfValid(),
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: provider.isLoading
                            ? null
                            : () async => await provider.submit(),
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
                    const SizedBox(height: AppSpacing.xxl),
                    PrivacyPolicyWidget(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message),backgroundColor: Theme.of(context).colorScheme.error ));
  }

  void _showSuccessDialog(BuildContext context, AppLocalizations l10n) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Text(
                l10n.phoneRegistrationOtpSentTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.phoneRegistrationOtpSentMessage,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);

                  final provider = context.read<PhoneRegistrationProvider>();
                  
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CodeVerificationScreen(
                        countryCode: provider.selectedCountry?.phoneCode ?? '',
                        phone: provider.phoneValidator.controller.text,
                      ),
                    ),
                  );

                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  minimumSize: const Size(double.infinity, 45),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(l10n.accept),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
