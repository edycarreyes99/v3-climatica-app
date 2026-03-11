import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/submission/submission_insert_dto.dart';
import 'package:v3_climatica_app/data/api/dtos/submission/submission_insert_response.dart';

class SubmissionController {
  final Dio dio;

  SubmissionController({required this.dio});

  Future<SubmissionInsertResponse> insertSubmission(SubmissionInsertDto dto) async {
    try {
      print("Submitting: ${dto.toJson()}");
      final response = await dio.post(
        '/submission/insert',
        data: dto.toJson(),
      );

      return SubmissionInsertResponse.fromJson(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      print("Submission failed (HTTP $status): ${e.message}");
      throw Exception('Submission failed (HTTP $status): ${e.message}');
    } catch (e) {
      print("Submission parsing failed: $e");
      throw Exception('Submission parsing failed: $e');
    }
  }
}
