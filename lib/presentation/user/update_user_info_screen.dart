import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:v3_climatica_app/core/enums/gender_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/searchable_dropdown_widget.dart';
import 'package:v3_climatica_app/core/widgets/text_field_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/custom_bar_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/presentation/user/update_user_info_screen_provider.dart';

class ManageUserInfoScreen extends StatefulWidget {
  const ManageUserInfoScreen({super.key});

  @override
  State<ManageUserInfoScreen> createState() => _ManageUserInfoScreenState();
}

class _ManageUserInfoScreenState extends State<ManageUserInfoScreen> {
  final _updateUserFormKey = GlobalKey<FormState>();
  late final UpdateUserInfoScreenProvider provider;

  final TextEditingController _genderTextController = TextEditingController();

  @override
  void initState() {
    super.initState();
    provider = locator<UpdateUserInfoScreenProvider>();
    provider.addListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        await provider.loadInitialData();
        _updateGenderController();
        if (mounted) setState(() {});
      }
    });
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    _genderTextController.dispose();
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    if (_genderTextController.text.isEmpty && provider.selectedGender != null) {
      _updateGenderController();
    }

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;
    final status = provider.status;

    switch (status) {
      case UpdateUserInfoState.loading:
        notif.showLoading(message: l10n.manageUserInfoSavingUserInfoText);
        break;

      case UpdateUserInfoState.loaded:
        notif.hideLoading();
        _updateGenderController();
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

  void _updateGenderController() {
    final l10n = AppLocalizations.of(context)!;
    if (provider.selectedGender == GenderEnum.male) {
      _genderTextController.text = l10n.manageUserInfoMaleGender;
    } else if (provider.selectedGender == GenderEnum.female) {
      _genderTextController.text = l10n.manageUserInfoFemaleGender;
    } else {
      _genderTextController.text = '';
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
    final isFormValid = _updateUserFormKey.currentState?.validate() ?? false;
    if (!isFormValid) {
      return;
    }
    await provider.saveUser();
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
                                            ? NetworkImage(
                                                    provider
                                                        .currentUser!
                                                        .profileImageUrl!,
                                                  )
                                                  as ImageProvider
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
                      l10n.profileUserNameLabelPlaceholder,
                      style: textTheme.titleLarge?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      textAlign: TextAlign.center,
                      l10n.profileUserPhoneLabelPlaceholder,
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ClimaticaTextFieldWidget(
                      controller: provider.firstNameController,
                      enabled: true,
                      labelText: l10n.manageUserInfoNameLabel,
                      hintText: l10n.manageUserInfoNameHintText,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? l10n.requiredField
                          : null,
                    ),
                    const SizedBox(height: 20),
                    ClimaticaTextFieldWidget(
                      controller: provider.lastNameController,
                      labelText: l10n.manageUserInfoLastNameLabel,
                      hintText: l10n.manageUserInfoLastNameHintText,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? l10n.requiredField
                          : null,
                    ),
                    const SizedBox(height: 20),
                    SearchableDropdown(
                      validator: (value) => null,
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
                      controller: _genderTextController,
                      label: l10n.manageUserInfoGenderLabel,
                      hintText: l10n.manageUserInfoGenderHintText,
                      isSearchable: false,
                      onSelected: (value) {
                        if (value != null)
                          provider.setGender(value as GenderEnum);
                      },
                    ),
                    const SizedBox(height: 20),
                    ClimaticaTextFieldWidget(
                      validator: (value) => null,
                      controller: provider.birthDayController,
                      labelText: l10n.manageUserInfoBirthdateLabel,
                      hintText: l10n.manageUserInfoBirthdateHintText,
                      isDatePickerMode: true,
                    ),
                    const SizedBox(height: 20),
                    SearchableDropdown(
                      validator: (value) => null,
                      controller: provider.departmentController,
                      label: l10n.manageUserInfoDepartmentLabel,
                      hintText: l10n.manageUserInfoDepartmentHintText,
                      isSearchable: true,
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
                    const SizedBox(height: 20),
                    ClimaticaTextFieldWidget(
                      controller: provider.emailController,
                      labelText: l10n.manageUserInfoEmailLabel,
                      hintText: l10n.manageUserInfoEmailHintText,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          final emailRegex = RegExp(
                            r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                          );
                          if (!emailRegex.hasMatch(value)) {
                            return l10n.manageUserInfoInvalidEmail;
                          }
                        }
                        return null;
                      },
                    ),
                    if (!provider.isGlobalUser) ...[
                      const SizedBox(height: 20),
                      ClimaticaTextFieldWidget(
                        controller: provider.dpiController,
                        labelText: l10n.manageUserInfoDpiLabel,
                        hintText: l10n.manageUserInfoDpiHintText,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                              return l10n.manageUserInfoInvalidDpi;
                            }
                          }
                          return null;
                        },
                      ),
                    ],
                    const SizedBox(height: 20),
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
