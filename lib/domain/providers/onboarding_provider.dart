import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/db/repositories/onboarding_repository.dart';
import 'package:v3_climatica_app/domain/models/onboarding_model.dart';

class OnboardingProvider extends ChangeNotifier {
  final OnboardingRepository repository;

  OnboardingProvider({required this.repository});

  List<OnboardingModel> _onboardingList = [];
  List<OnboardingModel> get onboardingList => _onboardingList;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> syncOnboarding() async {
    _isLoading = true;
    notifyListeners();

    try {
      await repository.syncOnboarding();

      final entities = await repository.getAll();
      _onboardingList = entities
          .map(
            (e) => OnboardingModel(
              title: e.title,
              description: e.description,
              image: e.image,
            ),
          )
          .toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadOnboarding() async {
    _isLoading = true;
    notifyListeners();

    try {
      final entities = await repository.getAll();
      _onboardingList = entities
          .map(
            (e) => OnboardingModel(
              title: e.title,
              description: e.description,
              image: e.image,
            ),
          )
          .toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _onboardingList = [];
    notifyListeners();
  }
}
