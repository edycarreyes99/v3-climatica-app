import 'package:flutter/material.dart';

class LibraryCardModel {
  final int id;
  final String title;
  final String description;
  final String imageUrl;
  final bool isFavorite;
  final ValueChanged<int> upsertFavorite;
  final String? footer;

  LibraryCardModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.isFavorite,
    required this.upsertFavorite,
    this.footer
  });
}
