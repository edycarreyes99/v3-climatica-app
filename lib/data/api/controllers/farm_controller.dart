import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/farm_delete_response.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/farm_highlight_response.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/farm_insert_dto.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/farm_insert_response.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/farm_update_dto.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/farm_update_response.dart';

class FarmController {
  final Dio dio;

  FarmController({required this.dio});

  Future<FarmInsertResponse> insert(FarmInsertDto farm) async {
    try {
      final data = farm.toJson();

      final response = await dio.post(
        '/farm/insert',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      return FarmInsertResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception("Failed to insert farm (HTTP $status): ${error.message}");
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }

  Future<FarmUpdateResponse> update(FarmUpdateDto farm) async {
    try {
      final data = farm.toJson();

      final response = await dio.put(
        '/farm/update',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      return FarmUpdateResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception("Failed to insert farm (HTTP $status): ${error.message}");
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }

  Future<FarmDeleteResponse> delete(int farmId) async {
    try {
      final response = await dio.delete(
        '/farm/delete/$farmId',
        options: Options(headers: {'Accept': 'application/json'}),
      );

      return FarmDeleteResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception("Failed to insert farm (HTTP $status): ${error.message}");
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }

  Future<FarmHighlightResponse> highlightFarm() async {
    try {
      final response = await dio.get(
        '/farm/highlightFarm',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      return FarmHighlightResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception("Failed to insert farm (HTTP $status): ${error.message}");
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }
}
