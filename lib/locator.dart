import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/providers/achievement_provider.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/core/providers/user_provider.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/services/tiktok_service.dart';
import 'package:v3_climatica_app/data/api/controllers/achievement_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/country_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/farm_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/favorite_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/forecast_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/market_price_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/meteoblue_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/openweather_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/sowing_calendar_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/submission_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/sync_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/location_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/soil_descriptor_controller.dart';
import 'package:v3_climatica_app/data/db/dao/map_classification_dao.dart';
import 'package:v3_climatica_app/data/api/controllers/risk_score_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/sowing_date_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/user_controller.dart';
import 'package:v3_climatica_app/data/api/dio_client.dart';
import 'package:v3_climatica_app/data/db/app_database.dart';
import 'package:v3_climatica_app/data/db/dao/achievement_dao.dart';
import 'package:v3_climatica_app/data/db/dao/achievement_event_dao.dart';
import 'package:v3_climatica_app/data/db/dao/country_dao.dart';
import 'package:v3_climatica_app/data/api/controllers/auth_controller.dart';
import 'package:v3_climatica_app/data/db/dao/country_service_dao.dart';
import 'package:v3_climatica_app/data/db/dao/location_dao.dart';
import 'package:v3_climatica_app/data/db/dao/crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/crop_disease_crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/crop_file_dao.dart';
import 'package:v3_climatica_app/data/db/dao/crop_practice_dao.dart';
import 'package:v3_climatica_app/data/db/dao/crop_variety_dao.dart';
import 'package:v3_climatica_app/data/db/dao/cultivation_frequency_dao.dart';
import 'package:v3_climatica_app/data/db/dao/department_dao.dart';
import 'package:v3_climatica_app/data/db/dao/disease_crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/disease_crop_file_dao.dart';
import 'package:v3_climatica_app/data/db/dao/disease_livestock_classification_dao.dart';
import 'package:v3_climatica_app/data/db/dao/disease_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/dao/disease_livestock_file_dao.dart';
import 'package:v3_climatica_app/data/db/dao/disease_livestock_prevention_dao.dart';
import 'package:v3_climatica_app/data/db/dao/disease_livestock_symptom_dao.dart';
import 'package:v3_climatica_app/data/db/dao/disease_livestock_transmission_dao.dart';
import 'package:v3_climatica_app/data/db/dao/disease_livestock_treatment_dao.dart';
import 'package:v3_climatica_app/data/db/dao/event_dao.dart';
import 'package:v3_climatica_app/data/db/dao/farm_crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/farm_highlight_dao.dart';
import 'package:v3_climatica_app/data/db/dao/farm_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/dao/farm_pasture_dao.dart';
import 'package:v3_climatica_app/data/db/dao/gender_dao.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_birth_weight_dao.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_characteristic_dao.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_characteristic_type_dao.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_dao.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_file_dao.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_management_dao.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_productivity_dao.dart';
import 'package:v3_climatica_app/data/db/dao/measurement_unit_dao.dart';
import 'package:v3_climatica_app/data/db/dao/onboarding_dao.dart';
import 'package:v3_climatica_app/data/db/dao/management_type_dao.dart';
import 'package:v3_climatica_app/data/db/dao/parasite_file_dao.dart';
import 'package:v3_climatica_app/data/db/dao/parasite_livestock_classification_dao.dart';
import 'package:v3_climatica_app/data/db/dao/parasite_livestock_control_dao.dart';
import 'package:v3_climatica_app/data/db/dao/parasite_livestock_control_type_dao.dart';
import 'package:v3_climatica_app/data/db/dao/parasite_livestock_damage_dao.dart';
import 'package:v3_climatica_app/data/db/dao/parasite_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_classification_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_cycle_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_file_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_manage_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_manage_type_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_nutrition_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_pasture_use_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_use_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pest_crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pest_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pest_file_dao.dart';
import 'package:v3_climatica_app/data/db/dao/purpose_dao.dart';
import 'package:v3_climatica_app/data/db/dao/sowing_calendar_dao.dart';
import 'package:v3_climatica_app/data/db/dao/stage_dao.dart';
import 'package:v3_climatica_app/data/db/dao/technology_level_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_achievement_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_achievement_event_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/farm_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_crop_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_disease_crop_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_disease_livestock_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_livestock_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_parasite_livestock_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_pasture_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_pasture_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_pest_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_type_dao.dart';
import 'package:v3_climatica_app/data/db/repositories/achievement_event_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/achievement_repository.dart';
import 'package:v3_climatica_app/data/db/dao/producer_experience_dao.dart';
import 'package:v3_climatica_app/data/db/dao/seed_category_dao.dart';
import 'package:v3_climatica_app/data/db/dao/irrigation_water_source_dao.dart';
import 'package:v3_climatica_app/data/db/dao/assessment_dao.dart';
import 'package:v3_climatica_app/data/db/dao/question_type_dao.dart';
import 'package:v3_climatica_app/data/db/dao/question_dao.dart';
import 'package:v3_climatica_app/data/db/dao/resilience_level_dao.dart';
import 'package:v3_climatica_app/data/db/dao/submission_dao.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_disease_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_practice_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_variety_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/cultivation_frequency_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/department_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/country_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_crop_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_classification_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_prevention_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_symptom_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_transmission_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_treatment_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/event_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_highlight_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/gender_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_birth_weight_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_characteristic_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_characteristic_type_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_management_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_productivity_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/measurement_unit_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/location_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/map_classification_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/onboarding_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/producer_experience_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/seed_category_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/irrigation_water_source_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/management_type_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_classification_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_control_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_control_type_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_damage_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_classification_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_cycle_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/country_service_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_manage_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_manage_type_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_nutrition_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_pasture_use_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_use_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pest_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pest_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pest_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/purpose_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/stage_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/technology_level_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_achievement_event_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_achievement_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_crop_favorite_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_disease_crop_favorite_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_disease_livestock_favorite_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_livestock_favorite_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_parasite_livestock_favorite_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pasture_favorite_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pest_favorite_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_type_repository.dart';
import 'package:v3_climatica_app/domain/services/achievement_service.dart';
import 'package:v3_climatica_app/data/db/repositories/assessment_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/question_type_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/question_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/resilience_level_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/submission_repository.dart';
import 'package:v3_climatica_app/domain/services/auth_service.dart';
import 'package:v3_climatica_app/domain/services/country_service.dart';
import 'package:v3_climatica_app/domain/services/crop_disease_crop_service.dart';
import 'package:v3_climatica_app/domain/services/crop_file_service.dart';
import 'package:v3_climatica_app/domain/services/crop_practice_service.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/crop_variety_service.dart';
import 'package:v3_climatica_app/domain/services/cultivation_frequency_service.dart';
import 'package:v3_climatica_app/domain/services/department_service.dart';
import 'package:v3_climatica_app/domain/services/disease_crop_file_service.dart';
import 'package:v3_climatica_app/domain/services/disease_crop_service.dart';
import 'package:v3_climatica_app/domain/services/disease_livestock_classification_service.dart';
import 'package:v3_climatica_app/domain/services/disease_livestock_service.dart';
import 'package:v3_climatica_app/domain/services/event_service.dart';
import 'package:v3_climatica_app/domain/services/farm_crop_service.dart';
import 'package:v3_climatica_app/domain/services/farm_highlight_service.dart';
import 'package:v3_climatica_app/domain/services/farm_livestock_health_service.dart';
import 'package:v3_climatica_app/domain/services/farm_livestock_productivity_service.dart';
import 'package:v3_climatica_app/domain/services/farm_livestock_service.dart';
import 'package:v3_climatica_app/domain/services/farm_pasture_performance_service.dart';
import 'package:v3_climatica_app/domain/services/farm_pasture_service.dart';
import 'package:v3_climatica_app/domain/services/favorite_service.dart';
import 'package:v3_climatica_app/domain/services/forecast_service.dart';
import 'package:v3_climatica_app/domain/services/gender_service.dart';
import 'package:v3_climatica_app/domain/services/library_search_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_characteristic_type_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_file_service.dart';
import 'package:v3_climatica_app/domain/services/market_price_service.dart';
import 'package:v3_climatica_app/domain/services/meteoblue_service.dart';
import 'package:v3_climatica_app/domain/services/openweather_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_service.dart';
import 'package:v3_climatica_app/domain/services/measurement_unit_service.dart';
import 'package:v3_climatica_app/domain/services/onboarding_service.dart';
import 'package:v3_climatica_app/domain/services/management_type_service.dart';
import 'package:v3_climatica_app/domain/services/parasite_livestock_classification_service.dart';
import 'package:v3_climatica_app/domain/services/parasite_livestock_control_type_service.dart';
import 'package:v3_climatica_app/domain/services/parasite_livestock_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_classification_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_cycle_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_file_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_manage_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_manage_type_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_nutrition_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_pasture_use_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_use_service.dart';
import 'package:v3_climatica_app/domain/services/farm_service.dart';
import 'package:v3_climatica_app/domain/services/pest_crop_service.dart';
import 'package:v3_climatica_app/domain/services/pest_file_service.dart';
import 'package:v3_climatica_app/domain/services/pest_service.dart';
import 'package:v3_climatica_app/domain/services/purpose_service.dart';
import 'package:v3_climatica_app/domain/services/service_service.dart';
import 'package:v3_climatica_app/domain/services/stage_service.dart';
import 'package:v3_climatica_app/domain/services/sowing_calendar_service.dart';
import 'package:v3_climatica_app/domain/services/risk_score_service.dart';
import 'package:v3_climatica_app/domain/services/sync_service.dart';
import 'package:v3_climatica_app/domain/services/technology_level_service.dart';
import 'package:v3_climatica_app/domain/services/user_achievement_event_service.dart';
import 'package:v3_climatica_app/domain/services/producer_experience_service.dart';
import 'package:v3_climatica_app/domain/services/seed_category_service.dart';
import 'package:v3_climatica_app/domain/services/irrigation_water_source_service.dart';
import 'package:v3_climatica_app/domain/services/user_crop_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_crop_service.dart';
import 'package:v3_climatica_app/domain/services/user_disease_crop_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_disease_livestock_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_livestock_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_livestock_service.dart';
import 'package:v3_climatica_app/domain/services/user_parasite_livestock_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_pasture_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_pasture_service.dart';
import 'package:v3_climatica_app/domain/services/user_pest_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/location_service.dart';
import 'package:v3_climatica_app/domain/services/soil_descriptor_service.dart';
import 'package:v3_climatica_app/domain/services/map_classification_service.dart';
import 'package:v3_climatica_app/domain/services/sowing_date_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/domain/services/user_type_service.dart';
import 'package:v3_climatica_app/domain/services/assessment_service.dart';
import 'package:v3_climatica_app/domain/services/question_type_service.dart';
import 'package:v3_climatica_app/domain/services/question_service.dart';
import 'package:v3_climatica_app/domain/services/resilience_level_service.dart';
import 'package:v3_climatica_app/domain/services/submission_service.dart';
import 'package:v3_climatica_app/core/providers/locale_provider.dart';
import 'package:v3_climatica_app/presentation/choose_user_type/choose_user_type_provider.dart';
import 'package:v3_climatica_app/presentation/code_verification/code_verification_provider.dart';
import 'package:v3_climatica_app/presentation/farm-selector/farm_selector_provider.dart';
import 'package:v3_climatica_app/presentation/farm_form/farm_form_provider.dart';
import 'package:v3_climatica_app/presentation/farm_onboarding/farm_onboarding_provider.dart';
import 'package:v3_climatica_app/presentation/farm_production/farm_production_provider.dart';
import 'package:v3_climatica_app/core/providers/favorite_provider.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock_disease/library_livestock_disease_provider.dart';
import 'package:v3_climatica_app/presentation/library/library_pasture/library_pasture_provider.dart';
import 'package:v3_climatica_app/presentation/library_search/library_search_provider.dart';
import 'package:v3_climatica_app/presentation/map/map_provider.dart';
import 'package:v3_climatica_app/core/providers/location_provider.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/presentation/interest/interest_provider.dart';
import 'package:v3_climatica_app/presentation/library/library_crop/library_crop_provider.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock_parasite/library_livestock_parasite_provider.dart';
import 'package:v3_climatica_app/presentation/library/library_pest/library_pest_provider.dart';
import 'package:v3_climatica_app/presentation/library/library_disease_crop/library_disease_crop_provider.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock/library_livestock_provider.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/main/navigation_provider.dart';
import 'package:v3_climatica_app/presentation/market_price/market_price_provider.dart';
import 'package:v3_climatica_app/presentation/market_price_detail/market_price_detail_provider.dart';
import 'package:v3_climatica_app/presentation/meteoblue/meteoblue_provider.dart';
import 'package:v3_climatica_app/presentation/onboarding/onboarding_provider.dart';
import 'package:v3_climatica_app/presentation/phone_registration/phone_registration_provider.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/screens/achievement_event_provider.dart';
import 'package:v3_climatica_app/presentation/profile/profile_provider.dart';
import 'package:v3_climatica_app/presentation/user-update-phone-number/user_update_phone_number_provider.dart';
import 'package:v3_climatica_app/presentation/user-update-phone-number/user_update_phone_number_verify_otp_provider.dart';
import 'package:v3_climatica_app/presentation/sowing_calendar/sowing_calendar_provider.dart';
import 'package:v3_climatica_app/presentation/sowing_calendar/add_sowing_calendar_provider.dart';
import 'package:v3_climatica_app/presentation/risk_score/risk_score_provider.dart';
import 'package:v3_climatica_app/presentation/risk_score/risk_score_result/risk_score_result_provider.dart';
import 'package:v3_climatica_app/presentation/splash/splash_provider.dart';
import 'package:v3_climatica_app/presentation/start/start_provider.dart';
import 'package:v3_climatica_app/presentation/resilience/resilience_provider.dart';
import 'package:v3_climatica_app/presentation/resilience/assessment/assessment_provider.dart';
import 'package:v3_climatica_app/presentation/forecast/forecast_provider.dart';
import 'package:v3_climatica_app/presentation/sycn/sync_provider.dart';
import 'package:v3_climatica_app/presentation/user/update_user_info_provider.dart';
import 'package:v3_climatica_app/presentation/soil_descriptor/soil_descriptor_provider.dart';
import 'package:v3_climatica_app/presentation/soil_descriptor/soil_detail/soil_detail_provider.dart';
import 'package:v3_climatica_app/presentation/sowing_date/sowing_date_provider.dart';

import 'data/db/repositories/sowing_calendar_repository.dart';

// Service Locator
final GetIt locator = GetIt.instance;

Future<void> setupLocator() async {
  await dotenv.load(fileName: ".env");
  final baseUrl = dotenv.env['BASE_URL'] ?? 'http://localhost:3000';

  // database instance async
  final database = await $FloorAppDatabase
      .databaseBuilder('app_database.db')
      .build();

  locator.registerSingletonAsync<AuthPreferences>(() async {
    return await AuthPreferences.getInstance();
  });

  // wait until AuthPreferences is ready
  await locator.isReady<AuthPreferences>();
  final authPrefs = locator<AuthPreferences>();

  //Provider language
  locator.registerLazySingleton<LocaleProvider>(() => LocaleProvider());

  // ==============================
  // DIO CLIENT CONFIGURATION
  // ==============================
  final dioClient = DioClient(authPrefs, baseUrl);
  locator.registerLazySingleton<Dio>(() => dioClient.dio);

  locator.registerLazySingleton<NotificationService>(
    () => NotificationService(),
  );

  // ******************************************************************
  // ***************************** DAO ********************************
  // ******************************************************************
  locator.registerLazySingleton<CountryDao>(() => database.countryDao);
  locator.registerLazySingleton<OnboardingDao>(() => database.onboardingDao);
  locator.registerLazySingleton<UserTypeDao>(() => database.userTypeDao);
  locator.registerLazySingleton<ProducerExperienceDao>(
    () => database.producerExperienceDao,
  );
  locator.registerLazySingleton<SeedCategoryDao>(() => database.seedCategoryDao);
  locator.registerLazySingleton<IrrigationWaterSourceDao>(
    () => database.irrigationWaterSourceDao,
  );
  locator.registerLazySingleton<UserDao>(() => database.userDao);
  locator.registerLazySingleton<CropDao>(() => database.cropDao);
  locator.registerLazySingleton<LivestockDao>(() => database.livestockDao);
  locator.registerLazySingleton<PastureDao>(() => database.pastureDao);
  locator.registerLazySingleton<PastureClassificationDao>(
    () => database.pastureClassificationDao,
  );
  locator.registerLazySingleton<PastureCycleDao>(
    () => database.pastureCycleDao,
  );
  locator.registerLazySingleton<PastureFileDao>(() => database.pastureFileDao);
  locator.registerLazySingleton<PastureManageDao>(
    () => database.pastureManageDao,
  );
  locator.registerLazySingleton<PastureManageTypeDao>(
    () => database.pastureManageTypeDao,
  );
  locator.registerLazySingleton<PastureNutritionDao>(
    () => database.pastureNutritionDao,
  );
  locator.registerLazySingleton<PasturePastureUseDao>(
    () => database.pasturePastureUseDao,
  );
  locator.registerLazySingleton<PastureUseDao>(() => database.pastureUseDao);
  locator.registerLazySingleton<UserCropDao>(() => database.userCropDao);
  locator.registerLazySingleton<UserLivestockDao>(
    () => database.userLivestockDao,
  );
  locator.registerLazySingleton<UserPastureDao>(() => database.userPastureDao);
  locator.registerLazySingleton<DepartmentDao>(() => database.departmentDao);
  locator.registerLazySingleton<LocationDao>(() => database.locationDao);
  locator.registerLazySingleton<MapClassificationDao>(() => database.mapClassificationDao);
  locator.registerLazySingleton<FarmDao>(() => database.farmDao);
  locator.registerLazySingleton<CountryServiceDao>(
    () => database.countryServiceDao,
  );
  locator.registerLazySingleton<MeasurementUnitDao>(
    () => database.measurementUnitDao,
  );
  locator.registerLazySingleton<FarmHighlightDao>(
    () => database.farmHighlightDao,
  );
  locator.registerLazySingleton<PurposeDao>(() => database.purposeDao);
  locator.registerLazySingleton<UserLivestockFavoriteDao>(
    () => database.userLivestockFavoriteDao,
  );
  locator.registerLazySingleton<UserCropFavoriteDao>(
    () => database.userCropFavoriteDao,
  );
  locator.registerLazySingleton<FarmCropDao>(() => database.farmCropDao);
  locator.registerLazySingleton<FarmLivestockDao>(
    () => database.farmLivestockDao,
  );
  locator.registerLazySingleton<FarmPastureDao>(() => database.farmPastureDao);
  locator.registerLazySingleton<PestDao>(() => database.pestDao);
  locator.registerLazySingleton<PestCropDao>(() => database.pestCropDao);
  locator.registerLazySingleton<DiseaseCropDao>(() => database.diseaseCropDao);
  locator.registerLazySingleton<CropDiseaseCropDao>(
    () => database.cropDiseaseCropDao,
  );
  locator.registerLazySingleton<UserPestFavoriteDao>(
    () => database.userPestFavoriteDao,
  );
  locator.registerLazySingleton<UserPastureFavoriteDao>(
    () => database.userPastureFavoriteDao,
  );
  locator.registerLazySingleton<UserDiseaseCropFavoriteDao>(
    () => database.userDiseaseCropFavoriteDao,
  );
  locator.registerLazySingleton<PestFileDao>(() => database.pestFileDao);
  locator.registerLazySingleton<DiseaseCropFileDao>(
    () => database.diseaseCropFileDao,
  );
  locator.registerLazySingleton<GenderDao>(() => database.genderDao);
  locator.registerLazySingleton<LivestockBirthWeightDao>(
    () => database.livestockBirthWeightDao,
  );
  locator.registerLazySingleton<LivestockCharacteristicDao>(
    () => database.livestockCharacteristicDao,
  );
  locator.registerLazySingleton<LivestockCharacteristicTypeDao>(
    () => database.livestockCharacteristicTypeDao,
  );
  locator.registerLazySingleton<LivestockManagementDao>(
    () => database.livestockManagementDao,
  );
  locator.registerLazySingleton<LivestockProductivityDao>(
    () => database.livestockProductivityDao,
  );
  locator.registerLazySingleton<ManagementTypeDao>(
    () => database.managementTypeDao,
  );
  locator.registerLazySingleton<TechnologyLevelDao>(
    () => database.technologyLevelDao,
  );
  locator.registerLazySingleton<LivestockFileDao>(
    () => database.livestockFileDao,
  );
  locator.registerLazySingleton<ParasiteFileDao>(
    () => database.parasiteFileDao,
  );
  locator.registerLazySingleton<ParasiteLivestockDao>(
    () => database.parasiteLivestockDao,
  );
  locator.registerLazySingleton<ParasiteLivestockClassificationDao>(
    () => database.parasiteLivestockClassificationDao,
  );
  locator.registerLazySingleton<ParasiteLivestockControlDao>(
    () => database.parasiteLivestockControlDao,
  );
  locator.registerLazySingleton<ParasiteLivestockControlTypeDao>(
    () => database.parasiteLivestockControlTypeDao,
  );
  locator.registerLazySingleton<ParasiteLivestockDamageDao>(
    () => database.parasiteLivestockDamageDao,
  );
  locator.registerLazySingleton<DiseaseLivestockDao>(
    () => database.diseaseLivestockDao,
  );
  locator.registerLazySingleton<DiseaseLivestockClassificationDao>(
    () => database.diseaseLivestockClassificationDao,
  );
  locator.registerLazySingleton<DiseaseLivestockFileDao>(
    () => database.diseaseLivestockFileDao,
  );
  locator.registerLazySingleton<DiseaseLivestockPreventionDao>(
    () => database.diseaseLivestockPreventionDao,
  );
  locator.registerLazySingleton<DiseaseLivestockSymptomDao>(
    () => database.diseaseLivestockSymptomDao,
  );
  locator.registerLazySingleton<DiseaseLivestockTransmissionDao>(
    () => database.diseaseLivestockTransmissionDao,
  );
  locator.registerLazySingleton<DiseaseLivestockTreatmentDao>(
    () => database.diseaseLivestockTreatmentDao,
  );
  locator.registerLazySingleton<UserParasiteLivestockFavoriteDao>(
    () => database.userParasiteLivestockFavoriteDao,
  );
  locator.registerLazySingleton<UserDiseaseLivestockFavoriteDao>(
    () => database.userDiseaseLivestockFavoriteDao,
  );
  locator.registerLazySingleton<CropFileDao>(() => database.cropFileDao);
  locator.registerLazySingleton<CropPracticeDao>(
    () => database.cropPracticeDao,
  );
  locator.registerLazySingleton<CropVarietyDao>(() => database.cropVarietyDao);
  locator.registerLazySingleton<StageDao>(() => database.stageDao);
  locator.registerLazySingleton<AssessmentDao>(() => database.assessmentDao);
  locator.registerLazySingleton<QuestionTypeDao>(() => database.questionTypeDao);
  locator.registerLazySingleton<QuestionDao>(() => database.questionDao);
  locator.registerLazySingleton<ResilienceLevelDao>(() => database.resilienceLevelDao);
  locator.registerLazySingleton<SubmissionDao>(() => database.submissionDao);

  locator.registerLazySingleton<SowingCalendarDao>(
    () => database.sowingCalendarDao,
  );

  locator.registerLazySingleton<CultivationFrequencyDao>(
    () => database.cultivationFrequencyDao,
  );
  locator.registerLazySingleton<AchievementDao>(() => database.achievementDao);
  locator.registerLazySingleton<UserAchievementDao>(
    () => database.userAchievementDao,
  );
  locator.registerLazySingleton<EventDao>(() => database.eventDao);
  locator.registerLazySingleton<AchievementEventDao>(
    () => database.achievementEventDao,
  );
  locator.registerLazySingleton<UserAchievementEventDao>(
    () => database.userAchievementEventDao,
  );

  // ******************************************************************
  // ************************** REPOSITORY ****************************
  // ******************************************************************
  locator.registerLazySingleton(() => CountryRepository(locator()));
  locator.registerLazySingleton(() => OnboardingRepository(locator()));
  locator.registerLazySingleton(
    () => UserRepository(locator(), locator(), locator(), locator()),
  );
  locator.registerLazySingleton(() => UserTypeRepository(locator()));
  locator.registerLazySingleton(() => CropRepository(locator()));
  locator.registerLazySingleton(() => PastureRepository(locator()));
  locator.registerLazySingleton(
    () => PastureClassificationRepository(locator()),
  );
  locator.registerLazySingleton(() => PastureCycleRepository(locator()));
  locator.registerLazySingleton(() => PastureFileRepository(locator()));
  locator.registerLazySingleton(() => PastureManageRepository(locator()));
  locator.registerLazySingleton(() => PastureManageTypeRepository(locator()));
  locator.registerLazySingleton(() => PastureNutritionRepository(locator()));
  locator.registerLazySingleton(() => PasturePastureUseRepository(locator()));
  locator.registerLazySingleton(() => PastureUseRepository(locator()));
  locator.registerLazySingleton(() => LivestockRepository(locator()));
  locator.registerLazySingleton(() => UserCropRepository(locator()));
  locator.registerLazySingleton(() => UserLivestockRepository(locator()));
  locator.registerLazySingleton(() => UserPastureRepository(locator()));
  locator.registerLazySingleton(() => CountryServiceRepository(locator()));
  locator.registerLazySingleton(() => DepartmentRepository(locator()));
  locator.registerLazySingleton(() => LocationRepository(locator()));
  locator.registerLazySingleton(() => MapClassificationRepository(locator()));
  locator.registerLazySingleton(() => FarmRepository(locator()));
  locator.registerLazySingleton(() => MeasurementUnitRepository(locator()));
  locator.registerLazySingleton(() => FarmHighlightRepository(locator()));
  locator.registerLazySingleton(() => PurposeRepository(locator()));
  locator.registerLazySingleton(
    () => UserLivestockFavoriteRepository(locator()),
  );
  locator.registerLazySingleton(() => FarmCropRepository(locator()));
  locator.registerLazySingleton(() => FarmLivestockRepository(locator()));
  locator.registerLazySingleton(() => FarmPastureRepository(locator()));
  locator.registerLazySingleton(() => PestRepository(locator()));
  locator.registerLazySingleton(() => PestCropRepository(locator()));
  locator.registerLazySingleton(() => DiseaseCropRepository(locator()));
  locator.registerLazySingleton(() => CropDiseaseCropRepository(locator()));
  locator.registerLazySingleton(() => UserPestFavoriteRepository(locator()));
  locator.registerLazySingleton(
    () => UserDiseaseCropFavoriteRepository(locator()),
  );
  locator.registerLazySingleton(() => UserPastureFavoriteRepository(locator()));
  locator.registerLazySingleton(() => UserCropFavoriteRepository(locator()));
  locator.registerLazySingleton(() => PestFileRepository(locator()));
  locator.registerLazySingleton(() => DiseaseCropFileRepository(locator()));
  locator.registerLazySingleton(() => GenderRepository(locator()));
  locator.registerLazySingleton(
    () => LivestockBirthWeightRepository(locator()),
  );
  locator.registerLazySingleton(
    () => LivestockCharacteristicRepository(locator()),
  );
  locator.registerLazySingleton(
    () => LivestockCharacteristicTypeRepository(locator()),
  );
  locator.registerLazySingleton(() => LivestockManagementRepository(locator()));
  locator.registerLazySingleton(
    () => LivestockProductivityRepository(locator()),
  );
  locator.registerLazySingleton(() => ManagementTypeRepository(locator()));
  locator.registerLazySingleton(() => TechnologyLevelRepository(locator()));
  locator.registerLazySingleton(() => LivestockFileRepository(locator()));
  locator.registerLazySingleton(() => ParasiteFileRepository(locator()));
  locator.registerLazySingleton(() => ParasiteLivestockRepository(locator()));
  locator.registerLazySingleton(
    () => ParasiteLivestockClassificationRepository(locator()),
  );
  locator.registerLazySingleton(
    () => ParasiteLivestockControlRepository(locator()),
  );
  locator.registerLazySingleton(
    () => ParasiteLivestockControlTypeRepository(locator()),
  );
  locator.registerLazySingleton(
    () => ParasiteLivestockDamageRepository(locator()),
  );
  locator.registerLazySingleton(() => DiseaseLivestockRepository(locator()));
  locator.registerLazySingleton(
    () => DiseaseLivestockClassificationRepository(locator()),
  );
  locator.registerLazySingleton(
    () => DiseaseLivestockFileRepository(locator()),
  );
  locator.registerLazySingleton(
    () => DiseaseLivestockPreventionRepository(locator()),
  );
  locator.registerLazySingleton(
    () => DiseaseLivestockSymptomRepository(locator()),
  );
  locator.registerLazySingleton(
    () => DiseaseLivestockTransmissionRepository(locator()),
  );
  locator.registerLazySingleton(
    () => DiseaseLivestockTreatmentRepository(locator()),
  );
  locator.registerLazySingleton(
    () => UserParasiteLivestockFavoriteRepository(locator()),
  );
  locator.registerLazySingleton(
    () => UserDiseaseLivestockFavoriteRepository(locator()),
  );
  locator.registerLazySingleton(() => CropFileRepository(locator()));
  locator.registerLazySingleton(() => CropPracticeRepository(locator()));
  locator.registerLazySingleton(() => CropVarietyRepository(locator()));
  locator.registerLazySingleton(() => StageRepository(locator()));
  locator.registerLazySingleton(() => AssessmentRepository(locator()));
  locator.registerLazySingleton(() => QuestionTypeRepository(locator()));
  locator.registerLazySingleton(() => QuestionRepository(locator()));
  locator.registerLazySingleton(() => ResilienceLevelRepository(locator()));
  locator.registerLazySingleton(() => SubmissionRepository(locator()));

  locator.registerLazySingleton(() => SowingCalendarRepository(locator()));
  locator.registerLazySingleton(
    () => CultivationFrequencyRepository(locator()),
  );
  locator.registerLazySingleton(() => AchievementRepository(locator()));
  locator.registerLazySingleton(() => UserAchievementRepository(locator()));
  locator.registerLazySingleton(() => EventRepository(locator()));
  locator.registerLazySingleton(() => AchievementEventRepository(locator()));
  locator.registerLazySingleton(
    () => UserAchievementEventRepository(locator()),
  );
  locator.registerLazySingleton(() => ProducerExperienceRepository(locator()));
  locator.registerLazySingleton(() => SeedCategoryRepository(locator()));
  locator.registerLazySingleton(() => IrrigationWaterSourceRepository(locator()));

  // ******************************************************************
  // ************************* CONTROLLERS ****************************
  // ******************************************************************
  locator.registerLazySingleton(() => CountryController(dio: locator()));
  locator.registerLazySingleton(() => UserController(dio: locator()));
  locator.registerLazySingleton(() => SyncController(dio: locator()));
  locator.registerLazySingleton(() => AuthController(dio: locator()));
  locator.registerLazySingleton(() => LocationController(dio: locator()));
  locator.registerLazySingleton(() => SoilDescriptorController(dio: locator()));
  locator.registerLazySingleton(() => FarmController(dio: locator()));
  locator.registerLazySingleton(() => FavoriteController(dio: locator()));
  locator.registerLazySingleton(() => OpenWeatherController(dio: locator()));
  locator.registerLazySingleton(() => MeteoblueController(dio: locator()));
  locator.registerLazySingleton(() => MarketPriceController(dio: locator()));
  locator.registerLazySingleton(() => ForecastController(dio: locator()));
  locator.registerLazySingleton(() => SowingCalendarController(dio: locator()));
  locator.registerLazySingleton(() => AchievementController(dio: locator()));
  locator.registerLazySingleton(() => RiskScoreController(authPreferences: locator()));
  locator.registerLazySingleton(() => SowingDateController(dio: locator()));
  locator.registerLazySingleton(() => SubmissionController(dio: locator()));

  // ******************************************************************
  // *************************** SERVICE ******************************
  // ******************************************************************
  locator.registerLazySingleton(
    () => SyncService(
      syncController: locator(),
      countryController: locator(),
      countryRepository: locator(),
      cropRepository: locator(),
      livestockRepository: locator(),
      pastureRepository: locator(),
      pastureClassificationRepository: locator(),
      pastureCycleRepository: locator(),
      pastureFileRepository: locator(),
      pastureManageRepository: locator(),
      pastureManageTypeRepository: locator(),
      pastureNutritionRepository: locator(),
      pasturePastureUseRepository: locator(),
      pastureUseRepository: locator(),
      onboardingRepository: locator(),
      userTypeRepository: locator(),
      producerExperienceRepository: locator(),
      seedCategoryRepository: locator(),
      irrigationWaterSourceRepository: locator(),
      userCropRepository: locator(),
      userLivestockRepository: locator(),
      userPastureRepository: locator(),
      departmentRepository: locator(),
      farmRepository: locator(),
      locationRepository: locator(),
      measurementUnitRepository: locator(),
      purposeRepository: locator(),
      userLivestockFavoriteRepository: locator(),
      farmCropRepository: locator(),
      farmLivestockRepository: locator(),
      farmPastureRepository: locator(),
      pestRepository: locator(),
      pestCropRepository: locator(),
      diseaseCropRepository: locator(),
      cropDiseaseCropRepository: locator(),
      userPestFavoriteRepository: locator(),
      userDiseaseCropFavoriteRepository: locator(),
      pestFileRepository: locator(),
      diseaseCropFileRepository: locator(),
      genderRepository: locator(),
      livestockBirthWeightRepository: locator(),
      livestockCharacteristicRepository: locator(),
      livestockCharacteristicTypeRepository: locator(),
      livestockManagementRepository: locator(),
      livestockProductivityRepository: locator(),
      managementTypeRepository: locator(),
      technologyLevelRepository: locator(),
      livestockFileRepository: locator(),
      parasiteFileRepository: locator(),
      parasiteLivestockRepository: locator(),
      parasiteLivestockClassificationRepository: locator(),
      parasiteLivestockControlRepository: locator(),
      parasiteLivestockControlTypeRepository: locator(),
      parasiteLivestockDamageRepository: locator(),
      diseaseLivestockRepository: locator(),
      diseaseLivestockClassificationRepository: locator(),
      diseaseLivestockFileRepository: locator(),
      diseaseLivestockPreventionRepository: locator(),
      diseaseLivestockSymptomRepository: locator(),
      diseaseLivestockTransmissionRepository: locator(),
      diseaseLivestockTreatmentRepository: locator(),
      userParasiteLivestockFavoriteRepository: locator(),
      userDiseaseLivestockFavoriteRepository: locator(),
      stageRepository: locator(),
      cropFileRepository: locator(),
      cropPracticeRepository: locator(),
      cropVarietyRepository: locator(),
      userPastureFavoriteRepository: locator(),
      userCropFavoriteRepository: locator(),
      sowingCalendarRepository: locator(),
      cultivationFrequencyRepository: locator(),
      achievementRepository: locator(),
      userAchievementRepository: locator(),
      eventRepository: locator(),
      achievementEventRepository: locator(),
      userAchievementEventRepository: locator(),
      assessmentRepository: locator(),
      questionTypeRepository: locator(),
      questionRepository: locator(),
      resilienceLevelRepository: locator(),
      submissionRepository: locator(),
      mapClassificationRepository: locator(),
    ),
  );
  locator.registerLazySingleton(
    () => CountryService(
      countryController: locator(),
      countryRepository: locator(),
    ),
  );
  locator.registerLazySingleton(
    () => AuthService(
      controller: locator(),
      userRepository: locator(),
      countryServiceRepository: locator(),
    ),
  );
  locator.registerLazySingleton(
    () => RiskScoreService(riskScoreController: locator()),
  );
  locator.registerLazySingleton(
    () => LocationService(locator()),
  );
  locator.registerLazySingleton(() => MapClassificationService(locator()));
  locator.registerLazySingleton(() => SoilDescriptorService(locator()));
  locator.registerLazySingleton(() => SowingDateService(locator()));

  locator.registerLazySingleton(
    () => OnboardingService(onboardingRepository: locator()),
  );
  locator.registerLazySingleton(() => UserTypeService(repository: locator()));
  locator.registerLazySingleton(
    () => UserService(
      userRepository: locator(),
      userController: locator(),
      userCropRepository: locator(),
      userLivestockRepository: locator(),
      userPastureRepository: locator(),
      authPreferences: authPrefs,
      eventRepository: locator(),
    ),
  );
  locator.registerLazySingleton(
    () => CropService(
      cropRepository: locator(),
      farmCropRepository: locator(),
      cropFileRepository: locator(),
      cropPracticeRepository: locator(),
      cropVarietyRepository: locator(),
      authPreferences: locator(),
    ),
  );
  locator.registerLazySingleton(
    () => LivestockService(
      livestockRepository: locator(),
      livestockBirthWeightRepository: locator(),
      livestockCharacteristicRepository: locator(),
      livestockCharacteristicTypeRepository: locator(),
      livestockFileRepository: locator(),
      livestockManagementRepository: locator(),
      livestockProductivityRepository: locator(),
    ),
  );
  locator.registerLazySingleton(
    () => PastureService(
      pastureRepository: locator(),
      pastureClassificationRepository: locator(),
      pastureCycleRepository: locator(),
      pastureFileRepository: locator(),
      pastureManageRepository: locator(),
      pastureManageTypeRepository: locator(),
      pastureNutritionRepository: locator(),
      pastureUseRepository: locator(),
    ),
  );
  locator.registerLazySingleton(
    () => PastureClassificationService(
      pastureClassificationRepository: locator(),
    ),
  );
  locator.registerLazySingleton(
    () => PastureCycleService(repository: locator()),
  );
  locator.registerLazySingleton(
    () => PastureFileService(repository: locator()),
  );
  locator.registerLazySingleton(
    () => PastureManageService(repository: locator()),
  );
  locator.registerLazySingleton(
    () => PastureManageTypeService(repository: locator()),
  );
  locator.registerLazySingleton(
    () => PastureNutritionService(repository: locator()),
  );
  locator.registerLazySingleton(
    () => PasturePastureUseService(repository: locator()),
  );
  locator.registerLazySingleton(() => PastureUseService(repository: locator()));

  locator.registerLazySingleton(
    () => UserCropService(
      userCropRepository: locator(),
      authPreferences: authPrefs,
    ),
  );
  locator.registerLazySingleton(
    () => UserLivestockService(
      userLivestockRepository: locator(),
      authPreferences: authPrefs,
    ),
  );
  locator.registerLazySingleton(
    () => UserPastureService(repository: locator(), authPreferences: authPrefs),
  );
  locator.registerLazySingleton(
    () => FarmService(
      farmRepository: locator(),
      authPreferences: locator(),
      farmController: locator(),
      eventRepository: locator(),
    ),
  );
  locator.registerLazySingleton(() => DepartmentService(repository: locator()));

  locator.registerLazySingleton(
    () => CountryServiceService(countryServiceRepository: locator()),
  );
  locator.registerLazySingleton<MeasurementUnitService>(
    () => MeasurementUnitService(measurementUnitRepository: locator()),
  );
  locator.registerLazySingleton<FarmHighlightService>(
    () => FarmHighlightService(
      farmHighlightRepository: locator(),
      farmController: locator(),
    ),
  );

  locator.registerLazySingleton(
    () => PurposeService(purposeRepository: locator()),
  );

  locator.registerFactory<SoilDescriptorProvider>(() => SoilDescriptorProvider());

  locator.registerLazySingleton(() => RiskScoreProvider());

  locator.registerFactory<RiskScoreResultProvider>(
    () => RiskScoreResultProvider(),
  );

  locator.registerLazySingleton(
    () => UserLivestockFavoriteService(
      userLivestockFavoriteRepository: locator(),
      authPreferences: locator(),
      favoriteController: locator(),
    ),
  );
  locator.registerLazySingleton(
    () => UserParasiteLivestockFavoriteService(
      userParasiteLivestockFavoriteRepository: locator(),
      authPreferences: locator(),
      favoriteController: locator(),
    ),
  );
  locator.registerLazySingleton(
    () => UserDiseaseLivestockFavoriteService(
      userDiseaseLivestockFavoriteRepository: locator(),
      authPreferences: locator(),
      favoriteController: locator(),
    ),
  );

  locator.registerLazySingleton(
    () => UserPastureFavoriteService(
      userPastureFavoriteRepository: locator(),
      authPreferences: locator(),
      favoriteController: locator(),
    ),
  );
  locator.registerLazySingleton(
    () => UserCropFavoriteService(
      userCropFavoriteRepository: locator(),
      authPreferences: locator(),
      favoriteController: locator(),
    ),
  );

  locator.registerLazySingleton(
    () => FavoriteService(
      userLivestockFavoriteService: locator(),
      userPestFavoriteService: locator(),
      userDiseaseCropFavoriteService: locator(),
      userParasiteLivestockFavoriteService: locator(),
      userDiseaseLivestockFavoriteService: locator(),
      userPastureFavoriteService: locator(),
      userCropFavoriteService: locator(),
    ),
  );
  locator.registerLazySingleton(
    () => FarmCropService(farmCropRepository: locator()),
  );
  locator.registerLazySingleton(
    () => FarmLivestockService(farmLivestockRepository: locator()),
  );
  locator.registerLazySingleton(
    () => FarmPastureService(farmPastureRepository: locator()),
  );
  locator.registerLazySingleton(
    () => PestService(
      pestRepository: locator(),
      pestFileRepository: locator(),
      pestCropRepository: locator(),
    ),
  );
  locator.registerLazySingleton(
    () => PestCropService(pestCropRepository: locator()),
  );
  locator.registerLazySingleton(
    () => DiseaseCropService(
      diseaseCropRepository: locator(),
      diseaseCropFileRepository: locator(),
      cropDiseaseCropRepository: locator(),
    ),
  );
  locator.registerLazySingleton(
    () => CropDiseaseCropService(cropDiseaseCropRepository: locator()),
  );
  locator.registerLazySingleton(
    () => UserPestFavoriteService(
      userPestFavoriteRepository: locator(),
      authPreferences: locator(),
      favoriteController: locator(),
    ),
  );
  locator.registerLazySingleton(
    () => UserDiseaseCropFavoriteService(
      userDiseaseCropFavoriteRepository: locator(),
      authPreferences: locator(),
      favoriteController: locator(),
    ),
  );
  locator.registerLazySingleton(
    () => PestFileService(pestFileRepository: locator()),
  );
  locator.registerLazySingleton(
    () => DiseaseCropFileService(diseaseCropFileRepository: locator()),
  );
  locator.registerLazySingleton(
    () => LivestockFileService(livestockFileRepository: locator()),
  );

  locator.registerLazySingleton(
    () => SowingCalendarService(repository: locator(), controller: locator()),
  );
  locator.registerLazySingleton(
    () => CultivationFrequencyService(repository: locator()),
  );

  locator.registerLazySingleton<OpenweatherService>(
    () => OpenweatherService(openWeatherController: locator()),
  );

  locator.registerLazySingleton<MeteoblueService>(
    () => MeteoblueService(meteoblueController: locator()),
  );
  locator.registerLazySingleton<ForecastService>(
    () => ForecastService(forecastController: locator()),
  );

  locator.registerLazySingleton<GenderService>(
    () => GenderService(genderRepository: locator()),
  );

  locator.registerLazySingleton<ManagementTypeService>(
    () => ManagementTypeService(managementTypeRepository: locator()),
  );

  locator.registerLazySingleton<TechnologyLevelService>(
    () => TechnologyLevelService(technologyLevelRepository: locator()),
  );
  locator.registerLazySingleton<ProducerExperienceService>(
    () => ProducerExperienceService(repository: locator()),
  );
  locator.registerLazySingleton<SeedCategoryService>(
    () => SeedCategoryService(repository: locator()),
  );
  locator.registerLazySingleton<IrrigationWaterSourceService>(
    () => IrrigationWaterSourceService(repository: locator()),
  );

  locator.registerLazySingleton<ParasiteLivestockService>(
    () => ParasiteLivestockService(
      parasiteFileRepository: locator(),
      parasiteLivestockRepository: locator(),
      parasiteLivestockControlRepository: locator(),
      parasiteLivestockDamageRepository: locator(),
    ),
  );

  locator.registerLazySingleton<DiseaseLivestockService>(
    () => DiseaseLivestockService(
      diseaseLivestockRepository: locator(),
      diseaseLivestockClassificationRepository: locator(),
      diseaseLivestockFileRepository: locator(),
      diseaseLivestockPreventionRepository: locator(),
      diseaseLivestockSymptomRepository: locator(),
      diseaseLivestockTransmissionRepository: locator(),
      diseaseLivestockTreatmentRepository: locator(),
    ),
  );

  locator.registerLazySingleton<LivestockCharacteristicTypeService>(
    () => LivestockCharacteristicTypeService(
      livestockCharacteristicTypeRepository: locator(),
    ),
  );

  locator.registerLazySingleton<MarketPriceService>(
    () => MarketPriceService(marketPriceController: locator()),
  );
  locator.registerLazySingleton<CropFileService>(
    () => CropFileService(repository: locator()),
  );
  locator.registerLazySingleton(
    () => CropPracticeService(repository: locator()),
  );
  locator.registerLazySingleton(
    () => CropVarietyService(repository: locator()),
  );
  locator.registerLazySingleton(() => StageService(repository: locator()));

  locator.registerLazySingleton(
    () => ParasiteLivestockClassificationService(
      parasiteLivestockClassificationRepository: locator(),
    ),
  );
  locator.registerLazySingleton(() => AssessmentService(assessmentRepository: locator()));
  locator.registerLazySingleton(() => QuestionTypeService(questionTypeRepository: locator()));
  locator.registerLazySingleton(() => QuestionService(questionRepository: locator()));
  locator.registerLazySingleton(() => ResilienceLevelService(resilienceLevelRepository: locator()));
  locator.registerLazySingleton(() => SubmissionService(
    submissionRepository: locator(),
    submissionController: locator(),
    userRepository: locator(),
  ));
  locator.registerLazySingleton(
    () => ParasiteLivestockControlTypeService(
      parasiteLivestockControlTypeRepository: locator(),
    ),
  );

  locator.registerLazySingleton(
    () => DiseaseLivestockClassificationService(
      diseaseLivestockClassificationRepository: locator(),
    ),
  );

  locator.registerLazySingleton(
    () => FarmLivestockProductivityService(farmRepository: locator()),
  );

  locator.registerLazySingleton(
    () => FarmPasturePerformanceService(farmRepository: locator()),
  );

  locator.registerLazySingleton(
    () => FarmLivestockHealthService(
      parasiteLivestockRepository: locator(),
      diseaseLivestockRepository: locator(),
    ),
  );

  locator.registerLazySingleton(() => TikTokService());
  locator.registerLazySingleton(
    () => AchievementService(
      achievementRepository: locator(),
      achievementController: locator(),
      authPreferences: locator(),
      eventRepository: locator(),
    ),
  );
  locator.registerLazySingleton(() => EventService(eventRepository: locator()));
  locator.registerLazySingleton(
    () => UserAchievementEventService(
      userAchievementEventRepository: locator(),
      authPreferences: locator(),
    ),
  );

  // ******************************************************************
  // ************************** PROVIDERS *****************************
  // ******************************************************************

  locator.registerLazySingleton<SyncProvider>(() => SyncProvider());
  locator.registerLazySingleton<SplashProvider>(() => SplashProvider());
  locator.registerLazySingleton<PhoneRegistrationProvider>(
    () => PhoneRegistrationProvider(),
  );
  locator.registerLazySingleton<CodeVerificationProvider>(
    () => CodeVerificationProvider(),
  );
  locator.registerLazySingleton<OnboardingProvider>(() => OnboardingProvider());
  locator.registerLazySingleton<ChooseUserTypeProvider>(
    () => ChooseUserTypeProvider(),
  );
  locator.registerLazySingleton<InterestProvider>(() => InterestProvider());
  locator.registerLazySingleton<MainProvider>(() => MainProvider());
  locator.registerLazySingleton<MeteoblueProvider>(() => MeteoblueProvider());
  locator.registerLazySingleton<FarmProvider>(() => FarmProvider());
  locator.registerLazySingleton<AchievementProvider>(
    () => AchievementProvider(),
  );

  locator.registerFactory<MapProvider>(() => MapProvider());
  locator.registerLazySingleton<LocationProvider>(() => LocationProvider());
  locator.registerFactory<FarmFormProvider>(() => FarmFormProvider());
  locator.registerFactory<FarmOnboardingProvider>(
    () => FarmOnboardingProvider(),
  );
  locator.registerFactory<FarmProductionProvider>(
    () => FarmProductionProvider(),
  );

  locator.registerLazySingleton<StartProvider>(() => StartProvider());
  locator.registerLazySingleton<ForecastProvider>(() => ForecastProvider());

  locator.registerFactory<UpdateUserInfoProvider>(
    () => UpdateUserInfoProvider(),
  );

  locator.registerLazySingleton<ProfileProvider>(() => ProfileProvider());

  locator.registerLazySingleton<UserUpdatePhoneNumberProvider>(
    () => UserUpdatePhoneNumberProvider(),
  );
  locator.registerLazySingleton<UserUpdatePhoneNumberVerifyOtpProvider>(
    () => UserUpdatePhoneNumberVerifyOtpProvider(),
  );

  locator.registerLazySingleton<FavoriteProvider>(() => FavoriteProvider());

  locator.registerLazySingleton<LibraryProvider>(() => LibraryProvider());

  locator.registerLazySingleton<LibraryLivestockProvider>(
    () => LibraryLivestockProvider(),
  );
  locator.registerLazySingleton<MarketPriceProvider>(
    () => MarketPriceProvider(),
  );
  locator.registerLazySingleton<MarketPriceDetailProvider>(
    () => MarketPriceDetailProvider(),
  );

  locator.registerLazySingleton<LibraryCropProvider>(
    () => LibraryCropProvider(),
  );

  locator.registerLazySingleton<LibraryDiseaseCropProvider>(
    () => LibraryDiseaseCropProvider(),
  );

  locator.registerLazySingleton<LibraryPestProvider>(
    () => LibraryPestProvider(),
  );

  locator.registerLazySingleton<LibraryLivestockParasiteProvider>(
    () => LibraryLivestockParasiteProvider(),
  );

  locator.registerLazySingleton<LibraryLivestockDiseaseProvider>(
    () => LibraryLivestockDiseaseProvider(),
  );

  locator.registerLazySingleton<NavigationProvider>(() => NavigationProvider());
  locator.registerLazySingleton<UserProvider>(() => UserProvider());

  locator.registerLazySingleton<AppBootstrapper>(
    () => AppBootstrapper(
      userProvider: locator<UserProvider>(),
      mainProvider: locator<MainProvider>(),
      farmProvider: locator<FarmProvider>(),
      locationProvider: locator<LocationProvider>(),
      favoriteProvider: locator<FavoriteProvider>(),
      achievementProvider: locator<AchievementProvider>(),
    ),
  );

  locator.registerLazySingleton<LibraryPastureProvider>(
    () => LibraryPastureProvider(),
  );
  locator.registerLazySingleton<LibrarySearchService>(
    () => LibrarySearchService(
      cropService: locator(),
      pestService: locator(),
      diseaseCropService: locator(),
      livestockService: locator(),
      parasiteLivestockService: locator(),
      diseaseLivestockService: locator(),
      pastureService: locator(),
    ),
  );

  locator.registerFactory(
    () => LibrarySearchProvider(librarySearchService: locator()),
  );

  locator.registerFactory(() => FarmSelectorProvider());

  locator.registerFactory(() => SowingCalendarProvider());
  locator.registerFactory(() => AddSowingCalendarProvider());
  locator.registerFactory(() => SowingDateProvider());
  locator.registerFactory(() => AchievementEventProvider(achievementId: 0));
  locator.registerFactory(() => SoilDetailProvider());

  locator.registerLazySingleton<ResilienceProvider>(
    () => ResilienceProvider(),
  );
  locator.registerLazySingleton<AssessmentProvider>(
    () => AssessmentProvider(),
  );

  // Wait for all async singletons to be ready
  await locator.allReady();
}
