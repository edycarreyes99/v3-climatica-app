import 'dart:async';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/library_search_models.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/domain/services/library_search_service.dart';

enum LibrarySearchStatus { idle, loading, loaded, error }

class LibrarySearchProvider extends ChangeNotifier {
  final LibrarySearchService _service = locator<LibrarySearchService>();

  LibrarySearchStatus _status = LibrarySearchStatus.idle;
  LibrarySearchStatus get status => _status;

  LibrarySearchCategory _selectedCategory = LibrarySearchCategory.all;
  LibrarySearchCategory get selectedCategory => _selectedCategory;

  String _query = '';
  String get query => _query;

  List<LibrarySearchItem> _allItems = [];
  List<LibrarySearchItem> _results = [];
  List<LibrarySearchItem> get results => _results;

  Timer? _debounce;

  Future<void> load() async {
    _status = LibrarySearchStatus.loading;
    _allItems = [];
    _results = [];
    notifyListeners();

    try {
      _allItems = await _service.loadAll();
      _status = LibrarySearchStatus.loaded;
      _applyFilter();
    } catch (_) {
      _status = LibrarySearchStatus.error;
      notifyListeners();
    }
  }

  void setCategory(LibrarySearchCategory category) {
    _selectedCategory = category;
    _applyFilter();
  }

  void setQuery(String q) {
    _query = q;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), _applyFilter);
  }

  void clearQuery() {
    _query = '';
    _applyFilter();
  }

  int _typeOrder(LibraryItemType t) {
    switch (t) {
      case LibraryItemType.crop:
        return 0;
      case LibraryItemType.pest:
        return 1;
      case LibraryItemType.diseaseCrop:
        return 2;

      case LibraryItemType.livestock:
        return 3;
      case LibraryItemType.parasite:
        return 4;
      case LibraryItemType.diseaseLivestock:
        return 5;

      case LibraryItemType.pasture:
        return 6;
    }
  }

  void _applyFilter() {
    if (_status != LibrarySearchStatus.loaded) return;

    final q = _query.trim().toLowerCase();

    // 1) Filtrar por chip (categoría)
    final byCategory = _selectedCategory == LibrarySearchCategory.all
        ? _allItems
        : _allItems.where((i) => i.category == _selectedCategory).toList();

    // 2) Filtrar por texto
    final filtered = q.isEmpty
        ? byCategory
        : byCategory.where((i) {
            final hay = '${i.title} ${i.subtitle ?? ''}'.toLowerCase();
            return hay.contains(q);
          }).toList();

    // 3) Orden: por grupo (crops -> pest -> diseasecrops -> livestock -> parasite -> diseaselivestock -> pasture)
    filtered.sort((a, b) {
      final ao = _typeOrder(a.type);
      final bo = _typeOrder(b.type);
      if (ao != bo) return ao.compareTo(bo);
      return a.title.compareTo(b.title); // alfabético dentro del grupo
    });

    _results = filtered;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
