import 'package:dio/dio.dart';

class MeteoblueController {
  final Dio dio;

  MeteoblueController({required this.dio});

  Future<String> getSecureMapHTML({
    required double lat,
    required double lng,
  }) async {
    try {
      final response = await dio.get(
        "/meteoblue/map",
        queryParameters: {"lat": lat.toString(), "lng": lng.toString()},
        options: Options(
          responseType: ResponseType.plain, // <— IMPORTANTE
        ),
      );
      return response.data as String;
    } catch (e) {
      rethrow;
    }
  }
}
