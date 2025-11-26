import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/main_layout_router_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';

class AddPlotScreen extends StatefulWidget {
  final ScrollController scrollController;

  const AddPlotScreen({super.key, required this.scrollController});

  @override
  State<AddPlotScreen> createState() => _AddPlotScreenState();
}

class _AddPlotScreenState extends State<AddPlotScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return ListView(
      controller: widget.scrollController,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 180.0, vertical: 15),
          child: Container(
            height: 5,
            width: 5,
            decoration: BoxDecoration(
              color: Colors.grey,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        Text(
          l10n.choosePlotCorrectPlotQuestionTitle,
          textAlign: TextAlign.center,
          style: textTheme.titleLarge?.copyWith(
            color: theme.primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),

        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(
            l10n.back,
            style: TextStyle(
              color: Colors.orange,
              decoration: TextDecoration.underline,
              decorationColor: Colors.orange,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
