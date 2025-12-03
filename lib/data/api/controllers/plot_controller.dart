import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/plot/insert_plot.dart';
import 'package:v3_climatica_app/data/api/dtos/plot/insert_plot_response.dart';

class PlotController {
  final Dio dio;

  PlotController({required this.dio});

  Future<InsertPlotResponse> insert(InsertPlot plot) async {
    try {
      final data = plot.toJson();

      final response = await dio.post(
        '/plot/insert',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      print('Reponse: ${response.data}');
      return InsertPlotResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception("Failed to insert plot (HTTP $status): ${error.message}");
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }
}
