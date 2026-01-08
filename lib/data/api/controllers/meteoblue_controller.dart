import 'package:dio/dio.dart';

class MeteoblueController {
  final Dio dio;

  MeteoblueController({required this.dio});

  Future<String> getFarmDailyWidget(int farmId) async {
    try {
      final response = await dio.get<String>(
        '/meteoblue/getFarmDailyWidget/$farmId',
        options: Options(
          responseType: ResponseType.plain,
          headers: {'Accept': 'text/html'},
        ),
      );

      final html = response.data;
      if (html == null || html.isEmpty) {
        throw Exception('Empty HTML response');
      }
      return html;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception(
        "Failed to fetch daily html (HTTP $status): ${error.message}",
      );
    }
  }
}
