import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/crop_age_enum.dart';
import 'package:v3_climatica_app/core/enums/cultivation_frecuency_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/dropdown_field_widget.dart';
import 'package:v3_climatica_app/core/widgets/text_field_date_picker_widget.dart';
import 'package:v3_climatica_app/core/validators/text_field_validator.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/list_horizontal_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/selected_farm_info_widget.dart';
import 'package:v3_climatica_app/presentation/sowing_calendar/add_sowing_calendar_provider.dart';
import 'package:v3_climatica_app/presentation/farm-selector/farm_selector_screen.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class AddSowingCalendarScreen extends StatefulWidget {
  final int? farmId;

  const AddSowingCalendarScreen({
    super.key,
    this.farmId,
  });

  @override
  State<AddSowingCalendarScreen> createState() =>
      _AddSowingCalendarScreenState();
}

class _AddSowingCalendarScreenState extends State<AddSowingCalendarScreen> {
  final _addSowingCalendarProvider = locator<AddSowingCalendarProvider>();

  final _formKey = GlobalKey<FormState>();
  late TextFieldValidator _dateValidator;

  int? _selectedCropId;
  DateTime? _selectedDate;
  CropAgeEnum? _selectedAge = CropAgeEnum.oneMonth;
  bool _showCropError = false;

  @override
  void initState() {
    super.initState();
    _dateValidator = TextFieldValidator(emptyMessage: '', required: true);
    _addSowingCalendarProvider.addListener(_providerListener);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      _dateValidator.emptyMessage = l10n.requiredField;
      _addSowingCalendarProvider.fetchInitialData(
        initialFarmId: widget.farmId,
      );
    });
  }

  @override
  void dispose() {
    _addSowingCalendarProvider.removeListener(_providerListener);
    _dateValidator.dispose();
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();

    switch (_addSowingCalendarProvider.status) {
      case AddSowingCalendarStateEnum.loading:
        notif.showLoading();
        break;

      case AddSowingCalendarStateEnum.success:
        notif.hideLoading();
        Navigator.of(context).pop(true);
        break;

      case AddSowingCalendarStateEnum.error:
        notif.hideLoading();
        break;

      default:
        break;
    }
  }

  Future<void> _openFarmSelector() async {
    final selectedId = await Navigator.of(
      context,
    ).push<int>(MaterialPageRoute(builder: (_) => const FarmSelectorScreen()));

    if (selectedId != null) {
      _addSowingCalendarProvider.selectedFarmId = selectedId;
      _resetFormFields();
    }
  }

  void _resetFormFields() {
    setState(() {
      _selectedCropId = null;
      _selectedDate = null;
      _selectedAge = null;
      _showCropError = false;
      _dateValidator.controller.clear();
      _dateValidator.error = null;
      _formKey.currentState?.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: _addSowingCalendarProvider,
      builder: (context, _) {
        if (_addSowingCalendarProvider.status ==
            AddSowingCalendarStateEnum.loadingInitialData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final plantedCrops = _addSowingCalendarProvider.plantedCrops;

        final cropItems = plantedCrops.map((pc) {
          return ItemHorizontalModel(
            name: pc.name,
            imageUrl: pc.iconUrl,
            id: pc.cropId,
            typeId: pc.cultivationFrequencyId,
          );
        }).toList();

        final selectedCrop = _selectedCropId != null
            ? plantedCrops.firstWhere((c) => c.cropId == _selectedCropId)
            : null;

        return AppPageWidget(
          showAppBar: true,
          appBarTitle: l10n.sowingCalendarAddScreenTitle,
          appBarActions: [
            IconButton(
              icon: const Icon(Icons.place_outlined),
              onPressed: _openFarmSelector,
            ),
          ],
          footerHeight: AppDimens.footerHeight,
          footerPadding: AppDimens.footerPadding,
          footer: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _save(context),
              child: Text(l10n.save),
            ),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectedFarmInfoWidget(
                  farmName: _addSowingCalendarProvider.selectedFarm?.name ?? '',
                  farmLocation:
                      _addSowingCalendarProvider.departmentModel?.name ?? '',
                  showDate: false,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.sowingCalendarSelectCropLabel,
                  style: AppTextStyles.bodyMediumBold(),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (cropItems.isEmpty)
                  Text(
                    l10n.itemsNotFound,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium(),
                  )
                else
                  ListHorizontalWidget(
                    padding: 0,
                    items: cropItems,
                    selectedId: _selectedCropId,
                    selectedColor: theme.primaryColor,
                    onTap: (item) {
                      setState(() {
                        if (item.id != _selectedCropId) {
                          final crops = _addSowingCalendarProvider.plantedCrops;
                          final previousCrop = crops.where((c) => c.cropId == _selectedCropId).firstOrNull;
                          final newCrop = crops.firstWhere((c) => c.cropId == item.id);

                          if (previousCrop?.cultivationFrequencyId !=
                              newCrop.cultivationFrequencyId) {
                            _selectedDate = null;
                            _selectedAge = null;
                            _dateValidator.controller.clear();
                            _dateValidator.error = null;
                          }

                          _selectedCropId = item.id;
                          _showCropError = false;
                        }
                      });
                    },
                  ),
                if (_showCropError)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      l10n.requiredField,
                      style: AppTextStyles.bodySmall(color: AppColors.error),
                    ),
                  ),
                if (selectedCrop != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  if (selectedCrop.cultivationFrequencyId ==
                      CultivationFrequencyEnum.seasonal.value)
                    TextFieldDatePickerWidget(
                      fieldValidator: _dateValidator,
                      labelText: l10n.sowingCalendarPlanificationLabel,
                      hintText: l10n.sowingCalendarPlanningHintText,
                      autovalidateMode: AutovalidateMode.disabled,
                      onDateSelected: (date) {
                        setState(() {
                          _selectedDate = date;
                        });
                      },
                    )
                  else
                    DropdownFieldWidget<CropAgeEnum>(
                      labelText: l10n.sowingCalendarSelectCropAgeLabel,
                      hintText: l10n.sowingCalendarCropAgeHintText,
                      initialValue: _selectedAge,
                      autovalidateMode: AutovalidateMode.disabled,
                      items: CropAgeEnum.values.map((age) {
                        final label = _getAgeLabel(age, l10n);
                        return DropdownMenuItem(value: age, child: Text(label));
                      }).toList(),
                      validator: (value) =>
                          value == null ? l10n.requiredField : null,
                      onChanged: (value) {
                        setState(() {
                          _selectedAge = value;
                        });
                      },
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  String _getAgeLabel(CropAgeEnum age, AppLocalizations l10n) {
    switch (age) {
      case CropAgeEnum.oneMonth:
        return l10n.sowingCalendarAgeOneMonth;
      case CropAgeEnum.sixMonths:
        return l10n.sowingCalendarAgeSixMonths;
      case CropAgeEnum.oneYear:
        return l10n.sowingCalendarAgeOneYear;
      case CropAgeEnum.twoYears:
        return l10n.sowingCalendarAgeTwoYears;
      case CropAgeEnum.threeYears:
        return l10n.sowingCalendarAgeThreeYears;
      case CropAgeEnum.fourYears:
        return l10n.sowingCalendarAgeFourYears;
    }
  }

  Future<void> _save(BuildContext context) async {
    _showCropError = _selectedCropId == null;

    final plantedCrops = _addSowingCalendarProvider.plantedCrops;

    final isDateValid =
        _selectedCropId != null &&
            plantedCrops
                    .firstWhere((c) => c.cropId == _selectedCropId)
                    .cultivationFrequencyId ==
                CultivationFrequencyEnum.seasonal.value
        ? _selectedDate != null
        : true;

    if (!isDateValid) {
      _dateValidator.error = AppLocalizations.of(context)!.requiredField;
    }

    final isFormValid = _formKey.currentState?.validate() ?? false;

    setState(() {});

    if (!isFormValid || _showCropError || !isDateValid) return;

    final selectedCrop = plantedCrops.firstWhere(
      (c) => c.cropId == _selectedCropId,
    );

    int? cropAge;
    if (selectedCrop.cultivationFrequencyId ==
        CultivationFrequencyEnum.perennial.value) {
      cropAge = _selectedAge?.value;
    }

    DateTime? finalDate = _selectedDate;

    if (selectedCrop.cultivationFrequencyId ==
        CultivationFrequencyEnum.perennial.value) {
      if (_selectedAge != null) {
        final now = DateTime.now();
        finalDate = DateTime(
          now.year,
          now.month + _selectedAge!.value,
          now.day,
        );
      }
    }

    await _addSowingCalendarProvider.saveSowingCalendar(
      farmId: _addSowingCalendarProvider.selectedFarmId!,
      cropId: _selectedCropId!,
      date: finalDate,
      cropAge: cropAge,
    );
  }
}
