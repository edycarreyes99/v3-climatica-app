import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/insert_farm.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/insert_farm_response.dart';

class FarmController {
  final Dio dio;

  FarmController({required this.dio});

  Future<InsertFarmResponse> insert(InsertFarm farm) async {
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
      print('Reponse: ${response.data}');
      return InsertFarmResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception("Failed to insert farm (HTTP $status): ${error.message}");
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }
}
