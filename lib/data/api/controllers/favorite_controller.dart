import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/user_crop_favorite/user_crop_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_crop_favorite/user_crop_favorite_upsert_response.dart';
import 'package:v3_climatica_app/data/api/dtos/user_disease_crop_favorite/user_disease_crop_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_disease_crop_favorite/user_disease_crop_favorite_upsert_response.dart';
import 'package:v3_climatica_app/data/api/dtos/user_disease_livestock_favorite/user_disease_livestock_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_disease_livestock_favorite/user_disease_livestock_favorite_upsert_response.dart';
import 'package:v3_climatica_app/data/api/dtos/user_livestock_favorite/user_livestock_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_livestock_favorite/user_livestock_favorite_upsert_response.dart';
import 'package:v3_climatica_app/data/api/dtos/user_parasite_livestock_favorite/user_parasite_livestock_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_parasite_livestock_favorite/user_parasite_livestock_favorite_upsert_response.dart';
import 'package:v3_climatica_app/data/api/dtos/user_pasture_favorite/user_pasture_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_pasture_favorite/user_pasture_favorite_upsert_response.dart';
import 'package:v3_climatica_app/data/api/dtos/user_pest_favorite/user_pest_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_pest_favorite/user_pest_favorite_upsert_response.dart';

class FavoriteController {
  final Dio dio;

  FavoriteController({required this.dio});

  Future<UserLivestockFavoriteUpsertResponse> upsertUserLivestockFavorite(
    UserLivestockFavoriteUpsert userLivestockInsert,
  ) async {
    try {
      final data = userLivestockInsert.toJson();

      final response = await dio.put(
        '/favorite/upsertUserLivestockFavorite',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      return UserLivestockFavoriteUpsertResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception(
        "Failed to insert User Livestock Favorite (HTTP $status): ${error.message}",
      );
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }

  Future<UserPestFavoriteUpsertResponse> upsertUserPestFavorite(
    UserPestFavoriteUpsert userPestInsert,
  ) async {
    try {
      final data = userPestInsert.toJson();

      final response = await dio.put(
        '/favorite/upsertUserPestFavorite',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      return UserPestFavoriteUpsertResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception(
        "Failed to insert User Pest Favorite (HTTP $status): ${error.message}",
      );
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }

  Future<UserDiseaseCropFavoriteUpsertResponse> upsertUserDiseaseCropFavorite(
    UserDiseaseCropFavoriteUpsert userDiseaseInsert,
  ) async {
    try {
      final data = userDiseaseInsert.toJson();

      final response = await dio.put(
        '/favorite/upsertUserDiseaseCropFavorite',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      return UserDiseaseCropFavoriteUpsertResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception(
        "Failed to insert User Disease Favorite (HTTP $status): ${error.message}",
      );
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }

  Future<UserParasiteLivestockFavoriteUpsertResponse>
  upsertUserParasiteLivestockFavorite(
    UserParasiteLivestockFavoriteUpsert userParasiteInsert,
  ) async {
    try {
      final data = userParasiteInsert.toJson();

      final response = await dio.put(
        '/favorite/upsertUserParasiteLivestockFavorite',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      return UserParasiteLivestockFavoriteUpsertResponse.fromJson(
        response.data,
      );
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception(
        "Failed to insert User Parasite Favorite (HTTP $status): ${error.message}",
      );
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }

  Future<UserDiseaseLivestockFavoriteUpsertResponse>
  upsertUserDiseaseLivestockFavorite(
    UserDiseaseLivestockFavoriteUpsert userDiseaseInsert,
  ) async {
    try {
      final data = userDiseaseInsert.toJson();

      final response = await dio.put(
        '/favorite/upsertUserDiseaseLivestockFavorite',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      return UserDiseaseLivestockFavoriteUpsertResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception(
        "Failed to insert User Disease Livestock Favorite (HTTP $status): ${error.message}",
      );
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }

  Future<UserPastureFavoriteUpsertResponse> upsertUserPastureFavorite(
    UserPastureFavoriteUpsert userPastureInsert,
  ) async {
    try {
      final data = userPastureInsert.toJson();

      final response = await dio.put(
        '/favorite/upsertUserPastureFavorite',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      return UserPastureFavoriteUpsertResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception(
        "Failed to insert User Pasture Favorite (HTTP $status): ${error.message}",
      );
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }

  Future<UserCropFavoriteUpsertResponse> upsertUserCropFavorite(
    UserCropFavoriteUpsert userCropInsert,
  ) async {
    try {
      final data = userCropInsert.toJson();

      final response = await dio.put(
        '/favorite/upsertUserCropFavorite',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      return UserCropFavoriteUpsertResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception(
        "Failed to insert User Crop Favorite (HTTP $status): ${error.message}",
      );
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }
}
