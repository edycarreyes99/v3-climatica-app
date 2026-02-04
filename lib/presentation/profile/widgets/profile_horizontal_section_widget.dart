import 'package:flutter/material.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/list_horizontal_widget.dart';
class ProfileHorizontalSection extends StatelessWidget {
  final List<ItemHorizontalModel> items;
  final void Function(ItemHorizontalModel) onTap;

  // Ajustes visuales para que se vea “moderno”
  final double itemSize;
  final double padding;

  const ProfileHorizontalSection({
    super.key,
    required this.items,
    required this.onTap,
    this.itemSize = 72,
    this.padding = 16,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox(height: 12);
    }

    return ListHorizontalWidget(
      items: items,
      itemSize: itemSize,
      padding: padding,
      onTap: onTap,
    );
  }
}
