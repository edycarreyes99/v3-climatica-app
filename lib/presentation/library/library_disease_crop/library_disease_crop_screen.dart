import 'package:flutter/material.dart';
import 'package:v3_climatica_app/presentation/main/widgets/app_bar_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';

class LibraryDiseaseCropScreen extends StatefulWidget {
  final int diseaseCropId;

  const LibraryDiseaseCropScreen({super.key, required this.diseaseCropId});

  @override
  State<LibraryDiseaseCropScreen> createState() => _LibraryDiseaseCropScreenState();
}

class _LibraryDiseaseCropScreenState extends State<LibraryDiseaseCropScreen> {
  @override
  Widget build(BuildContext context) {
    return AppPageWidget(
      customAppBar: AppBarWidget(title: 'Disease Crop', showBackButton: true),
      child: SizedBox.shrink(),
    );
  }
}
