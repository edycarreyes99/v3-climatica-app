import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class LibraryGridViewWidget extends StatelessWidget {
  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final int crossAxisCount;
  final double mainAxisSpacing;
  final double crossAxisSpacing;

  const LibraryGridViewWidget({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.crossAxisCount = 2,
    this.mainAxisSpacing = AppSpacing.xxs,
    this.crossAxisSpacing = AppSpacing.xxs,
  });

  @override
  Widget build(BuildContext context) {
    final int rowCount = (itemCount / crossAxisCount).ceil();

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, rowIndex) {
        final int firstIndex = rowIndex * crossAxisCount;

        final List<Widget> rowChildren = [];

        for (int i = 0; i < crossAxisCount; i++) {
          final int itemIndex = firstIndex + i;

          if (itemIndex < itemCount) {
            rowChildren.add(Expanded(child: itemBuilder(context, itemIndex)));
          } else {
            rowChildren.add(const Spacer());
          }

          if (i < crossAxisCount - 1) {
            rowChildren.add(SizedBox(width: crossAxisSpacing));
          }
        }

        return Padding(
          padding: EdgeInsets.only(bottom: mainAxisSpacing),
          child: IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: rowChildren),
          ),
        );
      }, childCount: rowCount),
    );
  }
}
