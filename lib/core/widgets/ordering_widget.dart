import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/order_enum.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';

class OrderingWidget extends StatefulWidget {
  final Function(OrderEnum)? onOrderChange;
  final OrderEnum initialOrder;

  const OrderingWidget({super.key, required this.initialOrder, this.onOrderChange});

  @override
  State<OrderingWidget> createState() => _OrderingWidgetState();
}

class _OrderingWidgetState extends State<OrderingWidget> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(l10n.orderBy, style: textTheme.titleSmall),
        PopupMenuButton<OrderEnum>(
          color: Colors.white,
          icon: Icon(Icons.tune_rounded, color: theme.colorScheme.primary),
          initialValue: widget.initialOrder,
          onSelected: (OrderEnum order) {
            setState(() {
              widget.onOrderChange?.call(order);
            });
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<OrderEnum>>[
            PopupMenuItem<OrderEnum>(
              value: OrderEnum.asc,
              child: Text('A-Z', style: textTheme.titleMedium),
            ),
            PopupMenuItem<OrderEnum>(
              value: OrderEnum.desc,
              child: Text('Z-A', style: textTheme.titleMedium),
            ),
          ],
        ),
      ],
    );
  }
}
