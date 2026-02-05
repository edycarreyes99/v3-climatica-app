import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/order_enum.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class OrderingWidget extends StatefulWidget {
  final Function(OrderEnum)? onOrderChange;
  final OrderEnum initialOrder;
  final MainAxisAlignment mainAxisAlignment;

  const OrderingWidget({
    super.key,
    required this.initialOrder,
    this.onOrderChange,
    this.mainAxisAlignment = MainAxisAlignment.end,
  });

  @override
  State<OrderingWidget> createState() => _OrderingWidgetState();
}

class _OrderingWidgetState extends State<OrderingWidget> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(l10n.orderBy, style: AppTextStyles.bodyMedium()),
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
              child: Text('A-Z', style: AppTextStyles.bodyMedium()),
            ),
            PopupMenuItem<OrderEnum>(
              value: OrderEnum.desc,
              child: Text('Z-A', style: AppTextStyles.bodyMedium()),
            ),
          ],
        ),
      ],
    );
  }
}
