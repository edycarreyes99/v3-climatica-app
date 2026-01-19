
class CategoryChartModel {
  final List<String> categories; // ["4","5","6"...]
  final List<ChartSeriesModel> series;

  CategoryChartModel({required this.categories, required this.series});
}


class ChartSeriesModel {
  final String name;
  final List<num> values;

  ChartSeriesModel({required this.name, required this.values});
}
