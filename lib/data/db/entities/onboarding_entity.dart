import 'package:floor/floor.dart';

/// Represents a country entity stored locally in the database.
/// This entity mirrors the structure received from the backend.
@Entity(tableName: 'Onboarding')
class OnboardingEntity {
  // onboardingId
  @PrimaryKey(autoGenerate: true)
  final int onboardingId;

  /// is Titlte of boarding
  final String title;

  /// descripcion oboarding
  final String description;

  /// is Url Imagen
  final String image;

  OnboardingEntity({
    required this.onboardingId,
    required this.title,
    required this.description,
    required this.image,
  });
}
