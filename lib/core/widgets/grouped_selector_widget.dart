import 'package:flutter/material.dart';

class GroupedSelectorWidget<T> extends StatefulWidget {
  /// Full list of items
  final List<T> items;

  /// Preselected items
  final List<T> initialSelected;

  /// Search text for filtering (controlled externally)
  final String searchText;

  /// Multi or single select mode
  final bool multiSelect;

  /// Extract name from item (used for display & grouping)
  final String Function(T item) getName;

  /// Unique ID extractor to compare selections
  final String Function(T item) getId;

  /// Image widget builder (can be SVG/PNG/custom widget)
  final Widget Function(T item) getImage;

  /// Callback triggered on selection change
  final Function(List<T>) onSelectionChanged;

  final String emptyMessage;

  /// Show search bar placeholder inside widget (optional)
  final bool showSearchBar;

  /// Whether search bar placeholder appears on top or bottom
  final bool searchBarOnTop;

  /// Alignment for items inside the wrap
  final WrapAlignment itemsAlignment;

  /// Image size
  final double itemSize;

  /// Padding between items
  final EdgeInsets itemPadding;

  /// Optional separator between groups
  final Widget Function(String letter)? groupSeparator;

  /// Custom group header builder (letter header)
  final Widget Function(String letter)? groupHeaderBuilder;

  /// Color for selection check mark
  final Color selectionColor;

  const GroupedSelectorWidget({
    super.key,
    required this.items,
    required this.getName,
    required this.getId,
    required this.getImage,
    required this.onSelectionChanged,
    required this.emptyMessage, 
    this.searchText = "",
    this.multiSelect = true,
    this.initialSelected = const [],

    /// Extra customization
    this.showSearchBar = false,
    this.searchBarOnTop = true,
    this.itemsAlignment = WrapAlignment.center,
    this.itemSize = 60,
    this.itemPadding = const EdgeInsets.all(8),
    this.groupSeparator,
    this.groupHeaderBuilder,
    this.selectionColor = Colors.green,
  });

  @override
  State<GroupedSelectorWidget<T>> createState() => _GroupedSelectorState<T>();
}

class _GroupedSelectorState<T> extends State<GroupedSelectorWidget<T>> {
  late List<T> _selected;

  @override
  void initState() {
    super.initState();
    _selected = [...widget.initialSelected];
  }

  /// Check if item is selected based on ID
  bool _isSelected(T item) =>
      _selected.any((e) => widget.getId(e) == widget.getId(item));

  /// Toggle selection for multi/single select modes
  void _toggle(T item) {
    setState(() {
      if (widget.multiSelect) {
        _isSelected(item)
            ? _selected.removeWhere(
                (e) => widget.getId(e) == widget.getId(item),
              )
            : _selected.add(item);
      } else {
        _selected = [item];
      }
    });

    widget.onSelectionChanged(_selected);
  }

  @override
  Widget build(BuildContext context) {
    /// Filter items by search text
    final filtered = widget.items.where((e) {
      return widget
          .getName(e)
          .toLowerCase()
          .contains(widget.searchText.toLowerCase());
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            widget.emptyMessage,
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.6),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    /// Group items alphabetically by first letter
    final grouped = <String, List<T>>{};
    for (final item in filtered) {
      final letter = widget.getName(item)[0].toUpperCase();
      grouped.putIfAbsent(letter, () => []);
      grouped[letter]!.add(item);
    }

    // Sort items inside each group
    for (final letter in grouped.keys) {
      grouped[letter]!.sort(
        (a, b) => widget.getName(a).compareTo(widget.getName(b)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Optional search bar placeholder (display only)
        if (widget.showSearchBar && widget.searchBarOnTop)
          _searchBarPlaceholder(),

        /// Render groups A–Z
        ...(grouped.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))
            .map((entry) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Group Header (custom or default)
                  widget.groupHeaderBuilder != null
                      ? widget.groupHeaderBuilder!(entry.key)
                      : Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 0,
                          ),
                          child: Text(
                            entry.key,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),

                  /// Custom separator between groups (optional)
                  if (widget.groupSeparator != null)
                    widget.groupSeparator!(entry.key),

                  /// Items inside each group
                  Wrap(
                    alignment: widget.itemsAlignment,
                    children: entry.value.map((item) {
                      final selected = _isSelected(item);

                      return GestureDetector(
                        onTap: () => _toggle(item),
                        child: Container(
                          width: widget.itemSize + 40,
                          padding: widget.itemPadding,
                          child: Column(
                            children: [
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(80),
                                    child: SizedBox(
                                      width: widget.itemSize,
                                      height: widget.itemSize,
                                      child: widget.getImage(item),
                                    ),
                                  ),

                                  /// Checkmark overlay
                                  if (selected)
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: widget.selectionColor,
                                        ),
                                        padding: const EdgeInsets.all(2),
                                        child: const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                ],
                              ),

                              const SizedBox(height: 6),

                              /// Item text
                              Text(
                                widget.getName(item),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              );
            })
            .toList(),

        /// Search bar placeholder at the bottom
        if (widget.showSearchBar && !widget.searchBarOnTop)
          _searchBarPlaceholder(),
      ],
    );
  }

  /// Placeholder used only to indicate where search bar would be placed.
  Widget _searchBarPlaceholder() {
    return Container(
      height: 45,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.centerLeft,
      child: const Text("", style: TextStyle(fontSize: 14, color: Colors.grey)),
    );
  }
}
