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

  final Map<String, List<LibrarySearchItem>> _sections = {};
  Map<String, List<LibrarySearchItem>> get sections => _sections;

  List<String> _sectionKeys = [];
  List<String> get sectionKeys => _sectionKeys;

  Timer? _debounce;

  String _normalize(String input) {
    var s = input.trim().toLowerCase();

    const map = {
      'á': 'a',
      'à': 'a',
      'ä': 'a',
      'â': 'a',
      'é': 'e',
      'è': 'e',
      'ë': 'e',
      'ê': 'e',
      'í': 'i',
      'ì': 'i',
      'ï': 'i',
      'î': 'i',
      'ó': 'o',
      'ò': 'o',
      'ö': 'o',
      'ô': 'o',
      'ú': 'u',
      'ù': 'u',
      'ü': 'u',
      'û': 'u',
      'ñ': 'n',
    };

    final buf = StringBuffer();
    for (final ch in s.split('')) {
      buf.write(map[ch] ?? ch);
    }
    return buf.toString();
  }

  String _alphaKey(String title) {
    final t = title.trim();
    if (t.isEmpty) return '#';

    final first = _normalize(t).characters.first.toUpperCase();
    return RegExp(r'^[A-Z]$').hasMatch(first) ? first : '#';
  }

  Future<void> load() async {
    _status = LibrarySearchStatus.loading;
    _allItems = [];
    _results = [];
    _sections.clear();
    _sectionKeys = [];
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

  void _applyFilter() {
    if (_status != LibrarySearchStatus.loaded) return;

    final q = _normalize(_query);

    final byCategory = _selectedCategory == LibrarySearchCategory.all
        ? _allItems
        : _allItems.where((i) => i.category == _selectedCategory).toList();

    final filtered = q.isEmpty
        ? byCategory
        : byCategory.where((i) {
            final hay = _normalize('${i.title} ${i.subtitle ?? ''}');
            return hay.contains(q);
          }).toList();

    // ✅ orden A-Z real (ignorando tildes)
    filtered.sort((a, b) => _normalize(a.title).compareTo(_normalize(b.title)));

    _results = filtered;

    // ✅ construir solo secciones existentes
    _sections.clear();
    for (final item in filtered) {
      final k = _alphaKey(item.title);
      (_sections[k] ??= []).add(item);
    }

    // ✅ keys SOLO de secciones con datos (no A-Z fijo)
    _sectionKeys = _sections.keys.where((k) {
      final list = _sections[k];
      return list != null && list.isNotEmpty;
    }).toList();

    // ✅ ordenar y poner # al final
    _sectionKeys.sort((a, b) {
      if (a == '#') return 1;
      if (b == '#') return -1;
      return a.compareTo(b);
    });

    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
