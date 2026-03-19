import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:permission_handler/permission_handler.dart';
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
import 'package:v3_climatica_app/presentation/shared/widgets/climatica_header_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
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
s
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


      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await _requestRequiredPermissions();
      });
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
        final entry = provider.selectedCountry?.entryNumber ?? 0;
        final phone = provider.phoneValidator.controller.text;
        provider.reset();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                CodeVerificationScreen(entryNumber: entry, phone: phone),
          ),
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

  Future<bool> _requestRequiredPermissions() async {
    final statuses = await [
      Permission.camera,
      Permission.locationWhenInUse,
      Permission.notification,
    ].request();

    final cameraGranted = statuses[Permission.camera]?.isGranted ?? false;
    final locationGranted =
        statuses[Permission.locationWhenInUse]?.isGranted ?? false;
    final notificationGranted =
        statuses[Permission.notification]?.isGranted ?? false;

    final allGranted = cameraGranted && locationGranted && notificationGranted;

    if (!allGranted && mounted) {
      final somePermanentlyDenied =
          (statuses[Permission.camera]?.isPermanentlyDenied ?? false) ||
          (statuses[Permission.locationWhenInUse]?.isPermanentlyDenied ??
              false) ||
          (statuses[Permission.notification]?.isPermanentlyDenied ?? false);

      final l10n = AppLocalizations.of(context)!;

      notif.showValidationError(
        title: l10n.permissionsRequiredTitle,
        message: somePermanentlyDenied
            ? l10n.permissionsPermanentlyDeniedMessage
            : l10n.permissionsRequiredMessage,
      );
      if (somePermanentlyDenied) {
        await openAppSettings();
      }
    }

    return allGranted;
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

    final selectedIso = provider.selectedCountry?.isoAlpha2Code;
    final selectedFlag = selectedIso == null
        ? null
        : AppFlags.getFlag(selectedIso);

    final countryEntries = provider.countries.map((country) {
      final label = '${country.name} (${country.entryNumber})';
      final flagPath = AppFlags.getFlag(country.isoAlpha2Code);

      return DropdownMenuEntry<String>(
        value: country.isoAlpha2Code,
        label: label,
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

    Future<void> showConfirmPhoneModal({
      required BuildContext context,
      required String fullPhoneNumber,
      required VoidCallback onConfirm,
    }) {
      return showDialog(
        context: context,
        barrierDismissible: true,
        builder: (context) {
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: AppDimens.paddingBody,
            ),
            child: Container(
              padding: AppDimens.paddingPage,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppDimens.radius),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    fullPhoneNumber,
                    style: AppTextStyles.displayLargeBold(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.phoneRegistrationPhoneTitleConfirmNumber,
                    style: AppTextStyles.bodyMedium(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: () async {
                      Navigator.pop(context);
                    },
                    child: Text(
                      l10n.btnEdit,
                      style: AppTextStyles.bodyMedium(color: AppColors.orange)
                          .copyWith(
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.orange,
                          ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        onConfirm();
                      },
                      child: Text(l10n.btnContinue),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return AppPageWidget(
      scroll: false,
      showAppBar: false,
      showBackButton: false,
      padding: EdgeInsets.zero,
      systemUiOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const ClimaticaHeaderWidget(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 32, 16, 12),
                      child: Center(
                        child: Form(
                          key: provider.formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SvgPicture.asset(
                                AppSvg.phoneRegistration,
                                height: 100,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                l10n.phoneRegistrationTitle,
                                style: AppTextStyles.titleLargeBold(),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              SearchableDropdownFieldWidget<String>(
                                label: l10n.phoneRegistrationCountryLabel,
                                hintText:
                                    l10n.phoneRegistrationCountryPlaceholder,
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
                                hintText:
                                    l10n.phoneRegistrationPhonePlaceholder,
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
                                      : () {
                                          final isValid =
                                              provider.formKey.currentState
                                                  ?.validate() ??
                                              false;
                                          if (!isValid) return;

                                          final entry =
                                              provider
                                                  .selectedCountry
                                                  ?.entryNumber ??
                                              0;
                                          final phone = provider
                                              .phoneValidator
                                              .controller
                                              .text;
                                          final fullPhone = "+$entry $phone";

                                          showConfirmPhoneModal(
                                            context: context,
                                            fullPhoneNumber: fullPhone,
                                            onConfirm: () async {
                                              provider.submit();
                                            },
                                          );
                                        },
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
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
