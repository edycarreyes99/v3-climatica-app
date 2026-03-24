import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/providers/achievement_provider.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/privacy_policy_text_widget.dart';
import 'package:v3_climatica_app/domain/enum/event_enum.dart';
import 'package:v3_climatica_app/domain/helpers/notificacion_permission_helper.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/core/providers/locale_provider.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/code_verification/code_verification_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/climatica_header_widget.dart';
import 'package:v3_climatica_app/presentation/sycn/sync_screen.dart';
import 'package:v3_climatica_app/presentation/verified_thank/verified_thank_screen.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';

class CodeVerificationScreen extends StatefulWidget {
  final int entryNumber;
  final String phone;

  const CodeVerificationScreen({
    super.key,
    required this.entryNumber,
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
  String? _errorText;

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
      await _handleAuthStatus(provider);
    });
  }

  Future<void> _handleAuthStatus(CodeVerificationProvider provider) async {
    final notif = locator<NotificationService>();
    final achievementProvider = locator<AchievementProvider>();
    final l10n = notif.l10n;

    switch (provider.status) {
      case CodeVerificationStatus.verifysuccess:
        provider.reset();
        locator<LocaleProvider>().setLocale(provider.codeUserLanguage);

        final granted = await NotificationPermissionHelper.requestPermission();
        if (granted) {
          achievementProvider.registerEvent(EventEnum.enableNotification);
        }

        Navigator.pushAndRemoveUntil(
          notif.navigatorKey.currentContext!,
          MaterialPageRoute(
            builder: (_) => VerifiedThankScreen(
              title: l10n.verifiedWelcomeClimatica,
              onDone: () {
                Navigator.pushAndRemoveUntil(
                  notif.navigatorKey.currentContext!,
                  MaterialPageRoute(
                    builder: (_) => SyncScreen(forceSync: true),
                  ),
                  (_) => false,
                );
              },
            ),
          ),
          (_) => false,
        );
        break;

      case CodeVerificationStatus.verifyerror:
        await notif.showValidationError(
          title: l10n.codeVerificationDialogErrorTitle,
          message: l10n.codeVerificationDialogErrorMessage,
        );
        break;

      case CodeVerificationStatus.resendSuccess:
        await notif.showSuccess(
          title: l10n.codeVerificationDialogResentTitle,
          message: l10n.codeVerificationDialogResentMessage,
        );
        break;

      case CodeVerificationStatus.resendError:
        await notif.showValidationError(
          title: l10n.codeVerificationDialogResentTitle,
          message: l10n.codeVerificationResendError,
        );
        break;

      case CodeVerificationStatus.error:
        notif.showSystemError();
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

    await provider.verifyCode(widget.entryNumber, widget.phone, code);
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

    return AppPageWidget(
      scroll: false,
      showAppBar: false,
      showBackButton: false,
      padding: EdgeInsets.zero,
      systemUiOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light, // iOS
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
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            AppSvg.smsCodeVerification,
                            width: 80,
                          ),
                          const SizedBox(height: AppSpacing.md),

                          Text(
                            l10n.codeVerificationTitle,
                            style: AppTextStyles.bodyLargeBold(),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.sm),

                          Text(
                            l10n.codeVerificationSubtitle,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMedium(
                              color: AppColors.muted,
                            ),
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
                                  controller: _controllers[index],
                                  focusNode: _focusNodes[index],
                                  textAlign: TextAlign.center,
                                  keyboardType: TextInputType.number,
                                  maxLength: 1,
                                  autofillHints: const [
                                    AutofillHints.oneTimeCode,
                                  ],
                                  enableInteractiveSelection: true,
                                  style: AppTextStyles.displayMedium(),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'[0-9]'),
                                    ),
                                  ],
                                  decoration: InputDecoration(
                                    counterText: '',
                                    filled: true,
                                    fillColor:
                                        theme.inputDecorationTheme.fillColor,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: AppColors.muted.withValues(
                                          alpha: 0.3,
                                        ),
                                      ),
                                    ),
                                  ),
                                  onChanged: (value) =>
                                      _onChanged(value, index, provider),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: AppSpacing.sm),

                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xxs,
                            ),
                            child: ValueListenableBuilder<int>(
                              valueListenable: provider.resendCountdown,
                              builder: (_, secondsLeft, __) {
                                final canResend = secondsLeft == 0;

                                String mmss(int t) {
                                  final m = (t ~/ 60).toString().padLeft(
                                    2,
                                    '0',
                                  );
                                  final s = (t % 60).toString().padLeft(2, '0');
                                  return '$m:$s';
                                }

                                return Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      l10n.codeVerificationNoCode,
                                      style: AppTextStyles.bodyMedium(),
                                    ),
                                    GestureDetector(
                                      onTap: canResend
                                          ? () async {
                                              await provider.resendCode(
                                                widget.entryNumber,
                                                widget.phone,
                                              );
                                            }
                                          : null,
                                      child: Text(
                                        canResend
                                            ? l10n.codeVerificationResend
                                            : mmss(secondsLeft),
                                        style: AppTextStyles.bodySmallBold()
                                            .copyWith(
                                              color: canResend
                                                  ? AppColors.primary
                                                  : AppColors.muted,
                                            ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),

                          if (_errorText != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.xxs,
                              ),
                              child: Text(
                                _errorText!,
                                style: AppTextStyles.bodySmall(),
                              ),
                            ),

                          const SizedBox(height: AppSpacing.xl),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: provider.isLoading
                                  ? null
                                  : () async => await _submitCode(provider),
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
                              style: AppTextStyles.bodyMedium(
                                color: AppColors.error,
                              ),
                            ),
                          ),

                          const SizedBox(height: AppSpacing.xxl),
                          const PrivacyPolicyWidget(),
                        ],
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
