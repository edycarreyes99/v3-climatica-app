import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/searchable_dropdown_widget.dart';
import 'package:v3_climatica_app/core/widgets/text_field_widget.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/custom_bar_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';

class ManageUserInfoScreen extends StatefulWidget {
  const ManageUserInfoScreen({super.key});

  @override
  State<ManageUserInfoScreen> createState() => _ManageUserInfoScreenState();
}

class _ManageUserInfoScreenState extends State<ManageUserInfoScreen> {
  final _updateUserFormKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _genderController = TextEditingController();
  final _birthDayController = TextEditingController();
  final _departmentController = TextEditingController();

  final _mainProvider = locator<MainProvider>();
  List<DepartmentModel> _departments = [];
  File? _profileImage;

  @override
  void initState() {
    super.initState();
    _departments = _mainProvider.departments;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _genderController.dispose();
    _birthDayController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  Future<void> _attemptSave(
    String savingText,
    String savedTitle,
    String savedMessage,
  ) async {
    final isFormValid = _updateUserFormKey.currentState?.validate() ?? false;
    if (!isFormValid) {
      return;
    }

    final notif = locator<NotificationService>();

    notif.showLoading(message: savingText);
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    await notif.showSuccess(
      title: savedTitle,
      message: savedMessage,
      dismissible: false,
      onConfirm: () {
        if (mounted) {
          Navigator.of(context).pop(true);
          Navigator.of(context).pop(true);
        }
      },
    );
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

    setState(() {
      _profileImage = file;
    });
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
        ),
        body: Form(
          key: _updateUserFormKey,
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
                            backgroundImage: _profileImage != null
                                ? FileImage(_profileImage!)
                                : null,
                            child: _profileImage == null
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
                style: textTheme.titleLarge?.copyWith(color: AppColors.primary),
              ),
              Text(
                textAlign: TextAlign.center,
                l10n.profileUserPhoneLabelPlaceholder,
                style: textTheme.titleMedium?.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 20),
              ClimaticaTextFieldWidget(
                controller: _firstNameController,
                enabled: true,
                labelText: l10n.manageUserInfoNameLabel,
                hintText: l10n.manageUserInfoNameHintText,
                validator: (value) =>
                    value == null || value.isEmpty ? l10n.requiredField : null,
              ),
              const SizedBox(height: 20),
              ClimaticaTextFieldWidget(
                controller: _lastNameController,
                labelText: l10n.manageUserInfoLastNameLabel,
                hintText: l10n.manageUserInfoLastNameHintText,
                validator: (value) =>
                    value == null || value.isEmpty ? l10n.requiredField : null,
              ),
              const SizedBox(height: 20),
              SearchableDropdown(
                validator: (value) => value == null ? l10n.requiredField : null,
                entries: [
                  DropdownMenuEntry<String>(
                    value: 'M',
                    label: l10n.manageUserInfoMaleGender,
                  ),
                  DropdownMenuEntry<String>(
                    value: 'F',
                    label: l10n.manageUserInfoFemaleGender,
                  ),
                ],
                controller: _genderController,
                label: l10n.manageUserInfoGenderLabel,
                hintText: l10n.manageUserInfoGenderHintText,
                isSearchable: false,
              ),
              const SizedBox(height: 20),
              ClimaticaTextFieldWidget(
                validator: (value) =>
                    value == null || value.isEmpty ? l10n.requiredField : null,
                controller: _birthDayController,
                labelText: l10n.manageUserInfoBirthdateLabel,
                hintText: l10n.manageUserInfoBirthdateHintText,
                isDatePickerMode: true,
              ),
              const SizedBox(height: 20),
              SearchableDropdown(
                validator: (value) => value == null ? l10n.requiredField : null,
                controller: _departmentController,
                label: l10n.manageUserInfoDepartmentLabel,
                hintText: l10n.manageUserInfoDepartmentHintText,
                isSearchable: true,
                entries: [
                  for (var department in _departments) ...{
                    DropdownMenuEntry<int>(
                      value: department.departmentId,
                      label: department.name,
                    ),
                  },
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => _attemptSave(
                  l10n.manageUserInfoSavingUserInfoText,
                  l10n.manageUserInfoUserInfoSavedTitle,
                  l10n.manageUserInfoUserInfoSavedMessage,
                ),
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
              const SizedBox(height: 20), // Extra space at the bottom
            ],
          ),
        ),
      ),
    );
  }
}
