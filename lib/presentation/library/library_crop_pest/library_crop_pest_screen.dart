import 'package:flutter/material.dart';
import 'package:v3_climatica_app/presentation/main/widgets/app_bar_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';

class LibraryCropPestScreen extends StatefulWidget {
  final int pestId;
  const LibraryCropPestScreen({super.key, required this.pestId});

  @override
  State<LibraryCropPestScreen> createState() => _LibraryCropPestScreenState();
}

class _LibraryCropPestScreenState extends State<LibraryCropPestScreen> {
  @override
  Widget build(BuildContext context) {
    return AppPageWidget(
      customAppBar: AppBarWidget(title: 'Crop Pest', showBackButton: true),
      child: SizedBox.shrink(),
    );
  }
}
