import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/data/db/entities/plot_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/plot_repository.dart';

class PlotService extends ChangeNotifier {
  final PlotRepository plotRepository;
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  PlotService({required this.plotRepository});

  Future<bool> insertPlot(PlotEntity plot) async {
    try {
      _isLoading = true;
      notifyListeners();

      return await plotRepository.insert(plot);
    } catch (error) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
