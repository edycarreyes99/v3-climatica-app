import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/sowing_calendar/sowing_calendar_insert_dto.dart';
import 'package:v3_climatica_app/data/api/dtos/sowing_calendar/sowing_calendar_insert_response.dart';

class SowingCalendarController {
  final Dio dio;

  SowingCalendarController({required this.dio});

  Future<SowingCalendarInsertResponse> insert(
      SowingCalendarInsertDto sowingCalendar) async {
    try {
      final data = sowingCalendar.toJson();

      final response = await dio.post(
        '/sowingCalendar/insert',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      return SowingCalendarInsertResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      print("error: $error");
      throw Exception(
          "Failed to insert sowing calendar (HTTP $status): ${error.message}");
    } catch (error) {
      print("error: $error");
      throw Exception("Parsing failed: $error");
    }
  }
}
