import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/constants/app_flags.dart';
import 'package:v3_climatica_app/domain/models/country_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/main_screen.dart';
import 'package:v3_climatica_app/presentation/phone_registration/phone_registration_provider.dart';

class PhoneRegistrationScreen extends StatelessWidget {
  const PhoneRegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ChangeNotifierProvider(
      create: (_) => PhoneRegistrationProvider(
        phoneEmptyMessage: l10n.phoneRegistrationPhoneErrorEmpty,
        phoneShortMessage: l10n.phoneRegistrationPhoneErrorMinLength,
        phoneInvalidMessage: l10n.phoneRegistrationPhoneErrorInvalid,
      ),
      builder: (context, _) {
        final provider = context.watch<PhoneRegistrationProvider>();

        // Navigate to MainScreen on success
        if (provider.status == PhoneRegistrationStatus.success) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => MainScreen()),
              (_) => false,
            );
          });
        }

        return Scaffold(
          backgroundColor: Colors.white,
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
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                            color: Colors.teal.shade900,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 24),

                    // Country (Select)
                    DropdownButtonFormField<CountryModel>(
                      value: provider.selectedCountry,
                      decoration: InputDecoration(
                        labelText: l10n.phoneRegistrationCountryLabel,
                        hintText: l10n.phoneRegistrationCountryPlaceholder,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        errorText: provider.countryError,
                      ),
                      items: provider.countries.map((country) {
                        final flagPath =
                            AppFlags.getFlag(country.isoAlpha2Code);
                        return DropdownMenuItem<CountryModel>(
                          value: country,
                          child: Row(
                            children: [
                              if (flagPath != null)
                                SvgPicture.asset(flagPath,
                                    height: 20, width: 28),
                              const SizedBox(width: 8),
                              Text('${country.name} (${country.phoneCode})'),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: provider.changeCountry,
                    ),
                    const SizedBox(height: 16),

                    // Phone
                    TextFormField(
                      controller: provider.phoneValidator.controller,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: l10n.phoneRegistrationPhoneLabel,
                        hintText: l10n.phoneRegistrationPhonePlaceholder,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        errorText: provider.phoneValidator.error,
                      ),
                      onChanged: (_) => provider.phoneValidator.clearIfValid(),
                    ),
                    const SizedBox(height: 8),

                    // Error de request (si hay)
                    if (provider.requestError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          provider.requestError!,
                          style: const TextStyle(color: Colors.red, fontSize: 13),
                        ),
                      ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: provider.isLoading
                            ? null
                            : () async => await provider.submit(
                                countryErrorMessage:
                                    l10n.phoneRegistrationCountryErrorEmpty),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal.shade700,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: provider.isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : Text(l10n.phoneRegistrationContinue),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
