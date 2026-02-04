import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/constants/app_flags.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/privacy_policy_text_widget.dart';
import 'package:v3_climatica_app/core/widgets/searchable_dropdown_field_widget.dart';
import 'package:v3_climatica_app/core/widgets/text_field_widget.dart';
import 'package:v3_climatica_app/domain/models/country_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/code_verification/code_verification_screen.dart';
import 'package:v3_climatica_app/presentation/phone_registration/phone_registration_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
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

  final TextEditingController _countryController = TextEditingController();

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
    _countryController.dispose();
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

  CountryModel? _countryByIso(String iso) {
    try {
      return provider.countries.firstWhere((c) => c.isoAlpha2Code == iso);
    } catch (_) {
      return null;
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

    // ✅ usamos ISO como value para que NO falle la selección
    final selectedIso = provider.selectedCountry?.isoAlpha2Code;
    final selectedFlag = selectedIso == null
        ? null
        : AppFlags.getFlag(selectedIso);

    // ✅ Entries con bandera en el menú
    final countryEntries = provider.countries.map((country) {
      final label = '${country.name} (${country.entryNumber})';
      final flagPath = AppFlags.getFlag(country.isoAlpha2Code);

      return DropdownMenuEntry<String>(
        value: country.isoAlpha2Code,
        label: label,
        // ⚠️ si tu Flutter NO tiene labelWidget, borra este bloque y listo (se verá solo texto)
        labelWidget: Row(
          children: [
            if (flagPath != null)
              SvgPicture.asset(flagPath, height: 20, width: 28),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: AppTextStyles.bodyMedium(),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }).toList();

    return AppPageWidget(
      scroll: false,
      showBackButton: false,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: Form(
                      key: provider.formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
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

                          SearchableDropdownFieldWidget<String>(
                            label: l10n.phoneRegistrationCountryLabel,
                            hintText: l10n.phoneRegistrationCountryPlaceholder,
                            controller: _countryController,
                            initialValue: selectedIso,
                            entries: countryEntries,
                            leadingIcon: selectedFlag == null
                                ? null
                                : Padding(
                                    padding: const EdgeInsets.only(
                                      left: 8,
                                      right: 4,
                                    ),
                                    child: SizedBox(
                                      width: 28,
                                      height: 20,
                                      child: Transform.scale(
                                        scale: 0.9, 
                                        child: SvgPicture.asset(
                                          selectedFlag,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ),
                                  ),

                            onSelected: (iso) {
                              if (iso == null) return;
                              final country = _countryByIso(iso);
                              if (country == null) return;
                              provider.changeCountry(country);
                              setState(() {});
                            },

                            validator: (iso) => iso == null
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
