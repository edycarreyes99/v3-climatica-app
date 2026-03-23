import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/achievement/register_event_response.dart';
class AchievementController {
  final Dio dio;

  AchievementController({required this.dio});

  Future<RegisterEventResponse> registerEvent(
    int event,
  ) async {
    try {

      final response = await dio.post(
        '/achievement/registerEvent/$event',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      return RegisterEventResponse.fromJson(response.data); 
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception(
        "Failed to register event (HTTP $status): ${error.message}",
      );
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }

}
