import 'dart:async';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/library_search_category_enum.dart';
import 'package:v3_climatica_app/domain/models/library_search_models.dart';
import 'package:v3_climatica_app/domain/services/library_search_service.dart';

enum LibrarySearchStatus { idle, loading, loaded, error }

class LibrarySearchProvider extends ChangeNotifier {
  final LibrarySearchService librarySearchService;

  LibrarySearchProvider({required this.librarySearchService});

  LibrarySearchStatus _status = LibrarySearchStatus.idle;
  LibrarySearchStatus get status => _status;

  LibrarySearchCategoryEnum _selectedCategory = LibrarySearchCategoryEnum.all;
  LibrarySearchCategoryEnum get selectedCategory => _selectedCategory;

  String _query = '';
  String get query => _query;

  // Cache base (sin filtros)
  List<LibrarySearchItem> _allItems = [];

  // Resultados filtrados (lista plana)
  List<LibrarySearchItem> _results = [];
  List<LibrarySearchItem> get results => _results;

  // Secciones por letra
  final Map<String, List<LibrarySearchItem>> _sections = {};
  Map<String, List<LibrarySearchItem>> get sections => _sections;

  // Orden de letras visibles (A..Z + # al final) SOLO si existen en data
  List<String> _sectionKeys = [];
  List<String> get sectionKeys => _sectionKeys;

  Timer? _debounce;

  Future<void> load() async {
    _status = LibrarySearchStatus.loading;
    _allItems = [];
    _results = [];
    _sections.clear();
    _sectionKeys = [];
    notifyListeners();

    try {
      final data = await librarySearchService.loadAll();
      _allItems = data;

      _status = LibrarySearchStatus.loaded;
      _applyFilter();
    } catch (_) {
      _status = LibrarySearchStatus.error;
      notifyListeners();
    }
  }

  void setCategory(LibrarySearchCategoryEnum category) {
    _selectedCategory = category;
    _applyFilter();
  }

  void setQuery(String q) {
    _query = q;

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      _applyFilter();
    });
  }

  void clearQuery() {
    _query = '';
    _applyFilter();
  }

  // -----------------------
  // Helpers: normalize text
  // -----------------------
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

    final b = StringBuffer();
    for (final ch in s.split('')) {
      b.write(map[ch] ?? ch);
    }
    return b.toString();
  }

  String _letterKey(String title) {
    final t = title.trim();
    if (t.isEmpty) return '#';
    final first = _normalize(t).characters.first.toUpperCase();
    return RegExp(r'^[A-Z]$').hasMatch(first) ? first : '#';
  }

  bool _matchesQuery(LibrarySearchItem item, String qNorm) {
    if (qNorm.isEmpty) return true;
    final hay = _normalize('${item.title} ${item.subtitle ?? ''}');
    return hay.contains(qNorm);
  }

  bool _matchesCategory(LibrarySearchItem item) {
    if (_selectedCategory == LibrarySearchCategoryEnum.all) return true;
    return item.category == _selectedCategory;
  }

  // -----------------------
  // Build results + sections
  // -----------------------
  void _applyFilter() {
    if (_status != LibrarySearchStatus.loaded) return;

    final qNorm = _normalize(_query);

    final filtered = _allItems.where((item) {
      return _matchesCategory(item) && _matchesQuery(item, qNorm);
    }).toList();

    // Orden A-Z por title (ignorando tildes)
    filtered.sort((a, b) {
      final aa = _normalize(a.title);
      final bb = _normalize(b.title);
      return aa.compareTo(bb);
    });

    _results = filtered;

    _sections.clear();
    for (final item in _results) {
      final k = _letterKey(item.title);
      _sections.putIfAbsent(k, () => <LibrarySearchItem>[]);
      _sections[k]!.add(item);
    }

    // claves solo de secciones que existan
    final keys = _sections.keys.toList();

    // Orden A..Z y # al final
    keys.sort((a, b) {
      if (a == '#') return 1;
      if (b == '#') return -1;
      return a.compareTo(b);
    });

    _sectionKeys = keys;

    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
