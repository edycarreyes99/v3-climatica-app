enum LibrarySearchCategory { all, crops, livestock, pasture }

enum LibraryItemType {
  crop,
  pest,
  diseaseCrop,

  livestock,
  parasite,
  diseaseLivestock,

  pasture,
}

class LibrarySearchItem {
  final int id; 
  final String title;
  final String? subtitle;
  final LibraryItemType type;
  final LibrarySearchCategory category;

  const LibrarySearchItem({
    required this.id,
    required this.title,
    this.subtitle,
    required this.type,
    required this.category,
  });
}
