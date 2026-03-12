import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/catalog_sync_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_information_sync_response.dart';

class SyncController {
  final Dio dio;

  SyncController({required this.dio});

  Future<CatalogSyncResponse> syncCatalogs() async {
    try {
      final response = await dio.get(
        '/sync/syncCatalogs',
        options: Options(headers: {'Accept': 'application/json'}),
      );

      return CatalogSyncResponse.fromJson(response.data);

    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('Catalog sync failed (HTTP $status): ${e.message}');
    } catch (e) {
      print(e); 
      throw Exception('Catalog parsing failed: $e');
    }
  }


  Future<UserInformationSyncResponse> syncUserInformation() async {
    try {
      final response = await dio.get(
        '/sync/syncUserInformation',
        options: Options(headers: {'Accept': 'application/json'}),
      );

      return UserInformationSyncResponse.fromJson(response.data);

    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('User sync failed (HTTP $status): ${e.message}');
    } catch (e) {
      throw Exception('User sync parsing failed: $e');
    }
  }
}
