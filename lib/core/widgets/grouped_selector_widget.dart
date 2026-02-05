import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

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

  /// Image size
  final double itemSize;

  /// Optional separator between groups
  final Widget Function(String letter)? groupSeparator;

  /// Custom group header builder (letter header)
  final Widget Function(String letter)? groupHeaderBuilder;

  /// Color for selected item border
  final Color selectionColor;

  /// Color for checkmark
  final Color checkColor;

  final bool showCheck;

  const GroupedSelectorWidget({
    super.key,
    required this.items,
    required this.getName,
    required this.getId,
    required this.getImage,
    required this.onSelectionChanged,
    required this.emptyMessage,
    this.initialSelected = const [],
    this.searchText = "",
    this.multiSelect = true,
    this.itemSize = 60,
    this.selectionColor = Colors.black,
    this.checkColor = Colors.orange,
    this.showCheck = true,
    this.groupSeparator,
    this.groupHeaderBuilder,
  });

  @override
  State<GroupedSelectorWidget<T>> createState() =>
      _GroupedSelectorWidgetState<T>();
}

class _GroupedSelectorWidgetState<T> extends State<GroupedSelectorWidget<T>> {
  late List<T> _selected;

  /// Used to reproduce TouchableOpacity behavior
  T? _pressedItem;

  @override
  void initState() {
    super.initState();
    _selected = [...widget.initialSelected];
  }

  @override
  void didUpdateWidget(covariant GroupedSelectorWidget<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialSelected != widget.initialSelected) {
      _selected = [...widget.initialSelected];
    }
  }

  bool _isSelected(T item) =>
      _selected.any((e) => widget.getId(e) == widget.getId(item));

  void _toggle(T item) {
    setState(() {
      if (widget.multiSelect) {
        if (_isSelected(item)) {
          _selected.removeWhere((e) => widget.getId(e) == widget.getId(item));
        } else {
          _selected.add(item);
        }
      } else {
        _selected = [item];
      }
    });

    widget.onSelectionChanged(_selected);
  }

  @override
  Widget build(BuildContext context) {
    // filterted items según searchText
    final filtered = widget.items
        .where(
          (e) => widget
              .getName(e)
              .toLowerCase()
              .contains(widget.searchText.toLowerCase()),
        )
        .toList();

    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(widget.emptyMessage, textAlign: TextAlign.center),
        ),
      );
    }

    // Group items by first letter
    final Map<String, List<T>> grouped = {};
    for (final item in filtered) {
      final letter = widget.getName(item)[0].toUpperCase();
      grouped.putIfAbsent(letter, () => []);
      grouped[letter]!.add(item);
    }

    final sortedGroups = grouped.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return ListView.builder(
      padding: const EdgeInsets.only(
        bottom: 20,
      ),
      itemCount: sortedGroups.length,
      itemBuilder: (_, groupIndex) {
        final entry = sortedGroups[groupIndex];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            widget.groupHeaderBuilder != null
                ? widget.groupHeaderBuilder!(entry.key)
                : Padding(
                    padding: const EdgeInsets.only(left: 18, top: 6, bottom: 6),
                    child: Text(
                      entry.key,
                      style: AppTextStyles.bodyMediumBold(),
                    ),
                  ),

            if (widget.groupSeparator != null)
              widget.groupSeparator!(entry.key),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const int columns = 4;
                  const double crossAxisSpacing = 10;
                  const double runSpacing = 14;

                  final double totalSpacing = crossAxisSpacing * (columns - 1);
                  final double itemWidth =
                      (constraints.maxWidth - totalSpacing) / columns;

                  return Wrap(
                    spacing: crossAxisSpacing,
                    runSpacing: runSpacing,
                    children: List.generate(entry.value.length, (itemIndex) {
                      final item = entry.value[itemIndex];

                      final selected = _isSelected(item);
                      final bool isPressed = _pressedItem == item;
                      final double opacity = isPressed ? 0.5 : 1.0;

                      return GestureDetector(
                        onTapDown: (_) {
                          setState(() => _pressedItem = item);
                        },
                        onTapUp: (_) {
                          Future.delayed(const Duration(milliseconds: 250), () {
                            if (mounted && _pressedItem == item) {
                              setState(() => _pressedItem = null);
                            }
                          });
                          _toggle(item);
                        },
                        onTapCancel: () {
                          setState(() => _pressedItem = null);
                        },
                        child: SizedBox(
                          width: itemWidth,
                          child: Column(
                            children: [
                              Stack(
                                alignment: Alignment.center,
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    width: widget.itemSize,
                                    height: widget.itemSize,
                                    decoration: BoxDecoration(
                                      color: AppColors.cardColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: selected
                                            ? widget.selectionColor
                                            : Colors.transparent,
                                        width: 2,
                                      ),
                                    ),
                                    child: ClipOval(
                                      child: AnimatedOpacity(
                                        duration: const Duration(
                                          milliseconds: 120,
                                        ),
                                        opacity: opacity,
                                        child: widget.getImage(item),
                                      ),
                                    ),
                                  ),
                                  if (widget.showCheck && selected)
                                    Positioned(
                                      top: -4,
                                      right: -4,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: widget.checkColor,
                                          shape: BoxShape.circle,
                                        ),
                                        padding: const EdgeInsets.all(4),
                                        child: const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                      ),
                                    ),
                                ],
                              ),

                              const SizedBox(height: 4),

                              AnimatedOpacity(
                                duration: const Duration(milliseconds: 250),
                                opacity: opacity,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: itemWidth,
                                  ),
                                  child: Text(
                                    widget.getName(item),
                                    textAlign: TextAlign.center,
                                    softWrap: true,
                                    style: AppTextStyles.bodyMedium(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),
          ],
        );
      },
    );
  }
}
