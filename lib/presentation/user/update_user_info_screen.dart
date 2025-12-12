import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:v3_climatica_app/core/enums/gender_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/searchable_dropdown_widget.dart';
import 'package:v3_climatica_app/core/widgets/text_field_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/custom_bar_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/presentation/user/update_user_info_provider.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class ManageUserInfoScreen extends StatefulWidget {
  const ManageUserInfoScreen({super.key});

  @override
  State<ManageUserInfoScreen> createState() => _ManageUserInfoScreenState();
}

class _ManageUserInfoScreenState extends State<ManageUserInfoScreen> {
  final _updateUserFormKey = GlobalKey<FormState>();
  late final UpdateUserInfoProvider provider;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    provider = locator<UpdateUserInfoProvider>();
    provider.addListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        await provider.loadInitialData(context);
        if (mounted) setState(() {});
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final l10n = AppLocalizations.of(context)!;
      provider.configureValidators(
        requiredFieldMessage: l10n.requiredField,
        invalidEmailMessage: l10n.manageUserInfoInvalidEmail,
        invalidDpiMessage: l10n.manageUserInfoInvalidDpi,
      );
      _initialized = true;
    }
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    provider.profileImage = null;
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;
    final status = provider.status;

    setState(() {});

    switch (status) {
      case UpdateUserInfoState.loading:
        notif.showLoading(message: l10n.manageUserInfoSavingUserInfoText);
        break;

      case UpdateUserInfoState.loaded:
        notif.hideLoading();
        break;

      case UpdateUserInfoState.validateError:
        notif.hideLoading();
        _updateUserFormKey.currentState?.validate();
        break;

      case UpdateUserInfoState.success:
        notif.hideLoading();
        _handleSuccess(
          l10n.manageUserInfoUserInfoSavedTitle,
          l10n.manageUserInfoUserInfoSavedMessage,
        );
        break;

      case UpdateUserInfoState.successOffline:
        notif.hideLoading();
        _handleSuccess(l10n.confirm, l10n.recordSavedSuccessfully);
        break;

      case UpdateUserInfoState.error:
        notif.hideLoading();
        notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
        break;

      default:
        break;
    }
  }

  void _handleSuccess(String title, String message) async {
    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;

    await Future.delayed(const Duration(milliseconds: 100));

    await notif.showConfirmDialog(
      title: title,
      message: message,
      confirmText: l10n.accept,
      showCancelButton: false,
      onConfirm: () {},
    );

    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _attemptSave() async {
    if (_updateUserFormKey.currentState?.validate() ?? false) {
      await provider.updateUser();
    }
  }

  Future<void> _onWillPop() async {
    final leave = await _confirmExit();
    if (leave && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<bool> _confirmExit() async {
    final l10n = AppLocalizations.of(context)!;
    final notif = locator<NotificationService>();
    final result = await notif.showConfirmDialog(
      title: l10n.confirm,
      message: l10n.confirmNavigationMessage,
      cancelText: l10n.btnCancel,
      confirmText: l10n.accept,
    );

    return result == true;
  }

  Future<void> _selectImage(ImageSource source) async {
    final l10n = AppLocalizations.of(context)!;
    final notif = locator<NotificationService>();
    final ImagePicker picker = ImagePicker();

    final XFile? imageFile = await picker.pickImage(
      source: source,
      imageQuality: 85,
    );

    if (imageFile == null) return;

    final file = File(imageFile.path);
    final int fileSize = await file.length();
    const double maxSizeInMB = 2.5;
    final double maxSizeInBytes = maxSizeInMB * 1024 * 1024;

    if (fileSize > maxSizeInBytes) {
      notif.showValidationError(
        title: l10n.manageUserInfoImageTooLargeTitle,
        message: l10n.manageUserInfoImageTooLargeMessage(
          maxSizeInMB.toStringAsFixed(1),
        ),
      );
      return;
    }

    provider.setImage(file);
    setState(() {});
  }

  void _showImageSourceDialog() {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(l10n.manageUserInfoGallery),
              onTap: () {
                _selectImage(ImageSource.gallery);
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: Text(l10n.manageUserInfoCamera),
              onTap: () {
                _selectImage(ImageSource.camera);
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        _onWillPop();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: CustomAppBar(
          title: l10n.manageUserInfoAppBarTitle,
          onBackButtonPressed: _onWillPop,
          iconColor: theme.primaryColor,
          titleColor: theme.primaryColor,
        ),
        body: Column(
          children: [
            Expanded(
              child: Form(
                key: _updateUserFormKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 30, bottom: 8),
                      child: Center(
                        child: GestureDetector(
                          onTap: _showImageSourceDialog,
                          child: SizedBox(
                            width: 100,
                            height: 100,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CircleAvatar(
                                  radius: 50,
                                  backgroundColor: AppColors.cardColor,
                                  backgroundImage: provider.profileImage != null
                                      ? FileImage(provider.profileImage!)
                                      : (provider
                                                        .currentUser
                                                        ?.profileImageUrl !=
                                                    null &&
                                                provider
                                                    .currentUser!
                                                    .profileImageUrl!
                                                    .startsWith('http')
                                            ? CachedNetworkImageProvider(
                                                provider
                                                        .currentUser
                                                        ?.profileImageUrl ??
                                                    '',
                                              )
                                            : null),
                                  child:
                                      provider.profileImage == null &&
                                          provider
                                                  .currentUser
                                                  ?.profileImageUrl ==
                                              null
                                      ? const Icon(
                                          Icons.person,
                                          color: AppColors.gray,
                                          size: 70,
                                        )
                                      : null,
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    height: 32,
                                    width: 32,
                                    decoration: BoxDecoration(
                                      color: AppColors.cardColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: theme.scaffoldBackgroundColor,
                                        width: 2,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.camera_alt_outlined,
                                      color: theme.colorScheme.primary,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    Text(
                      textAlign: TextAlign.center,
                      provider.currentUser?.firstName == '' &&
                              provider.currentUser?.lastName == ''
                          ? l10n.profileUserNameLabelPlaceholder
                          : '${provider.currentUser?.firstName ?? ''} ${provider.currentUser?.lastName ?? ''}',
                      style: textTheme.titleLarge?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),

                    Text(
                      textAlign: TextAlign.center,
                      provider.phoneNumber,
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),

                    const SizedBox(height: AppSpacing.sm),

                    ClimaticaTextFieldWidget(
                      fieldValidator: provider.firstNameValidator,
                      enabled: true,
                      labelText: l10n.manageUserInfoNameLabel,
                      hintText: l10n.manageUserInfoNameHintText,
                      maxLength: 50,
                      showMaxString: false,
                    ),

                    const SizedBox(height: AppSpacing.sm),

                    ClimaticaTextFieldWidget(
                      fieldValidator: provider.lastNameValidator,
                      labelText: l10n.manageUserInfoLastNameLabel,
                      hintText: l10n.manageUserInfoLastNameHintText,
                      maxLength: 50,
                      showMaxString: false,
                    ),

                    const SizedBox(height: AppSpacing.sm),

                    ClimaticaTextFieldWidget(
                      fieldValidator: provider.emailValidator,
                      labelText: l10n.manageUserInfoEmailLabel,
                      hintText: l10n.manageUserInfoEmailHintText,
                      keyboardType: TextInputType.emailAddress,
                      maxLength: 50,
                      showMaxString: false,
                    ),

                    if (!provider.isGlobalUser) ...[
                      const SizedBox(height: AppSpacing.sm),
                      ClimaticaTextFieldWidget(
                        fieldValidator: provider.dpiValidator,
                        labelText: l10n.manageUserInfoDpiLabel,
                        hintText: l10n.manageUserInfoDpiHintText,
                        keyboardType: TextInputType.text,
                        maxLength: 20,
                        showMaxString: false,
                        inputFormatters: [
                          TextInputFormatter.withFunction((oldValue, newValue) {
                            final text = newValue.text;
                            if (text.isEmpty) return newValue;
                            if (RegExp(r'^[a-zA-Z0-9]+$').hasMatch(text)) {
                              return newValue;
                            }
                            return oldValue;
                          }),
                        ],
                      ),
                    ],

                    const SizedBox(height: AppSpacing.sm),

                    SearchableDropdown<GenderEnum>(
                      fieldValidator: provider.genreValidator,
                      initialValue: provider.selectedGender,
                      isSearchable: false,
                      entries: [
                        DropdownMenuEntry<GenderEnum>(
                          value: GenderEnum.male,
                          label: l10n.manageUserInfoMaleGender,
                        ),
                        DropdownMenuEntry<GenderEnum>(
                          value: GenderEnum.female,
                          label: l10n.manageUserInfoFemaleGender,
                        ),
                      ],
                      label: l10n.manageUserInfoGenderLabel,
                      hintText: l10n.manageUserInfoGenderHintText,
                      onSelected: (value) {
                        if (value != null) {
                          provider.setGender(value, context);
                        }
                      },
                    ),

                    const SizedBox(height: AppSpacing.sm),

                    ClimaticaTextFieldWidget(
                      fieldValidator: provider.birthDayValidator,
                      labelText: l10n.manageUserInfoBirthdateLabel,
                      hintText: l10n.manageUserInfoBirthdateHintText,
                      isDatePickerMode: true,
                    ),

                    const SizedBox(height: AppSpacing.sm),

                    SearchableDropdown<int>(
                      fieldValidator: provider.departmentValidator,
                      initialValue: provider.selectedDepartment,
                      label: l10n.manageUserInfoDepartmentLabel,
                      hintText: l10n.manageUserInfoDepartmentHintText,
                      entries: [
                        for (var department in provider.departments) ...{
                          DropdownMenuEntry<int>(
                            value: department.departmentId,
                            label: department.name,
                          ),
                        },
                      ],
                      onSelected: (value) {
                        if (value != null) provider.setDepartment(value);
                      },
                    ),

                    const SizedBox(height: AppSpacing.sm),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                child: ElevatedButton(
                  onPressed: _attemptSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    l10n.manageUserInfoUpdateBtnText,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
