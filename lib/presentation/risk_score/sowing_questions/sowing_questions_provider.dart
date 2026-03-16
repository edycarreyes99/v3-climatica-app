import 'package:flutter/foundation.dart';

class SowingQuestionsProvider extends ChangeNotifier {
  int? _selectedYears;
  int? get selectedYears => _selectedYears;

  int? _selectedMonths;
  int? get selectedMonths => _selectedMonths;

  bool? _cultivatedBefore;
  bool? get cultivatedBefore => _cultivatedBefore;

  int? _previousExperience;
  int? get previousExperience => _previousExperience;

  int? _seedOrigin;
  int? get seedOrigin => _seedOrigin;

  bool? _hasIrrigationSystem;
  bool? get hasIrrigationSystem => _hasIrrigationSystem;

  int? _irrigationSource;
  int? get irrigationSource => _irrigationSource;

  bool? _appliesPestControl;
  bool? get appliesPestControl => _appliesPestControl;

  void selectYears(int? years) {
    _selectedYears = years;
    notifyListeners();
  }

  void selectMonths(int? months) {
    _selectedMonths = months;
    notifyListeners();
  }

  void selectCultivatedBefore(bool? val) {
    _cultivatedBefore = val;
    notifyListeners();
  }

  void selectPreviousExperience(int? val) {
    _previousExperience = val;
    notifyListeners();
  }

  void selectSeedOrigin(int? val) {
    _seedOrigin = val;
    notifyListeners();
  }

  void selectHasIrrigationSystem(bool? val) {
    _hasIrrigationSystem = val;
    if (val != true) {
      _irrigationSource = null;
    }
    notifyListeners();
  }

  void selectIrrigationSource(int? val) {
    _irrigationSource = val;
    notifyListeners();
  }

  void selectAppliesPestControl(bool? val) {
    _appliesPestControl = val;
    notifyListeners();
  }

  bool isValid(bool isPerennial) {
    bool hasValidIrrigation = false;
    if (_hasIrrigationSystem == true) {
      hasValidIrrigation = _irrigationSource != null;
    } else if (_hasIrrigationSystem == false) {
      hasValidIrrigation = true;
    }

    bool baseValid =
        _cultivatedBefore != null &&
        _previousExperience != null &&
        _seedOrigin != null &&
        hasValidIrrigation &&
        _appliesPestControl != null;

    if (!isPerennial) return baseValid;
    return baseValid && _selectedYears != null && _selectedMonths != null;
  }
}
