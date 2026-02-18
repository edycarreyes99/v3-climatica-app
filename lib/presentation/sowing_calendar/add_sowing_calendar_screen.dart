import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/crop_age_enum.dart';
import 'package:v3_climatica_app/core/enums/cultivation_frecuency_enum.dart';
import 'package:v3_climatica_app/core/widgets/dropdown_field_widget.dart';
import 'package:v3_climatica_app/core/widgets/text_field_date_picker_widget.dart';
import 'package:v3_climatica_app/core/validators/text_field_validator.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/list_horizontal_widget.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/sowing_calendar/sowing_calendar_provider.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class AddSowingCalendarScreen extends StatefulWidget {
  const AddSowingCalendarScreen({super.key});

  @override
  State<AddSowingCalendarScreen> createState() => _AddSowingCalendarScreenState();
}

class _AddSowingCalendarScreenState extends State<AddSowingCalendarScreen> {
  final _sowingCalendarProvider = locator<SowingCalendarProvider>();
  final _libraryProvider = locator<LibraryProvider>();
  final _mainProvider = locator<MainProvider>();

  late TextFieldValidator _dateValidator;

  int? _selectedFarmId;
  int? _selectedCropId;
  DateTime? _selectedDate;
  CropAgeEnum? _selectedAge = CropAgeEnum.oneMonth;

  @override
  void initState() {
    super.initState();
    _dateValidator = TextFieldValidator(emptyMessage: '');
    _selectedFarmId = _mainProvider.selectedFarm?.farmId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sowingCalendarProvider.fetchInitialData();
    });
  }

  @override
  void dispose() {
    _dateValidator.dispose();
    super.dispose();
  }

  bool get _isValid {
    if (_selectedFarmId == null || _selectedCropId == null) return false;

    final selectedCrop = _libraryProvider.plantedCrops.firstWhere(
      (c) => c.cropId == _selectedCropId,
    );

    if (selectedCrop.cultivationFrequencyId == CultivationFrequencyEnum.seasonal.value) {
      return _selectedDate != null;
    } else {
      return _selectedAge != null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: Listenable.merge([
        _sowingCalendarProvider,
        _libraryProvider,
        _mainProvider,
      ]),
      builder: (context, _) {
        if (_sowingCalendarProvider.status == SowingCalendarStateEnum.loadingInitialData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final farms = _mainProvider.farms;
        final plantedCrops = _libraryProvider.plantedCrops;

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownFieldWidget<int>(
                labelText: l10n.sowingCalendarChooseFarmLabel,
                initialValue: _selectedFarmId,
                items: farms.map((f) {
                  return DropdownMenuItem(value: f.farmId, child: Text(f.name));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedFarmId = value;
                  });
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.sowingCalendarSelectCropLabel, style: AppTextStyles.bodyMediumBold()),
              const SizedBox(height: AppSpacing.sm),
              ListHorizontalWidget(
                padding: 0,
                items: cropItems,
                selectedId: _selectedCropId,
                selectedColor: theme.primaryColor,
                onTap: (item) {
                  setState(() {
                    if(item.id != _selectedCropId) {
                      _selectedCropId = item.id;
                      _selectedDate = null;
                      _selectedAge = null;
                    }
                  });
                },
              ),
              if (selectedCrop != null) ...[
                const SizedBox(height: AppSpacing.sm),
                if (selectedCrop.cultivationFrequencyId == CultivationFrequencyEnum.seasonal.value)
                  TextFieldDatePickerWidget(
                    fieldValidator: _dateValidator,
                    labelText: l10n.sowingCalendarPlanificationLabel,
                    hintText: l10n.sowingCalendarPlanningHintText,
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
                    items: CropAgeEnum.values.map((age) {
                      final label = _getAgeLabel(age, l10n);
                      return DropdownMenuItem(value: age, child: Text(label));
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedAge = value;
                      });
                    },
                  ),
              ],
              const SizedBox(height: AppSpacing.xxl),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isValid ? () => _save(context) : null,
                  child: Text(l10n.save),
                ),
              ),
            ],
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
    // TODO: Implement actual save logic in provider/service
    Navigator.of(context).pop(true);
  }
}
