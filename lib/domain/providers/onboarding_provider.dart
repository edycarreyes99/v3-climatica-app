import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/api/controllers/onboarding_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/onboarding/onboarding_response.dart';
import 'package:v3_climatica_app/data/db/entities/onboarding_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/onboarding_repository.dart';
import 'package:v3_climatica_app/domain/models/onboarding_model.dart';

class OnboardingProvider extends ChangeNotifier {
  final OnboardingRepository repository;
  final OnboardingController controller;

  OnboardingProvider({required this.repository, required this.controller});

  List<OnboardingModel> _onboardingList = [];
  List<OnboardingModel> get onboardingList => _onboardingList;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Sync oboarding from API to local database
  Future<void> syncOnboarding() async {
    _isLoading = true;
    notifyListeners();

    try {
      final OnboardingResponse response = await controller.syncOnboarding();

      if (response.data == null || response.data!.isEmpty) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      final List<OnboardingEntity> entities = response.data!.map((dto) {
        return OnboardingEntity(
          title: dto.title,
          description: dto.description,
          image: dto.image,
        );
      }).toList();

      await repository.syncOnboarding(entities);

      _onboardingList = entities
          .map(
            (e) => OnboardingModel(
              title: e.title,
              description: e.description,
              image: e.image,
            ),
          )
          .toList();
    } catch (e) {
      rethrow;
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
