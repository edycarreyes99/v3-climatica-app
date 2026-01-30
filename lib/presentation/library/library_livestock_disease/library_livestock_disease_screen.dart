import 'package:flutter/material.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';

class LibraryLivestockDiseaseScreen extends StatefulWidget {
  final int diseaseLivestockId;

  const LibraryLivestockDiseaseScreen({super.key, required this.diseaseLivestockId});

  @override
  State<LibraryLivestockDiseaseScreen> createState() => _LibraryLivestockDiseaseScreenState();
}

class _LibraryLivestockDiseaseScreenState extends State<LibraryLivestockDiseaseScreen> {
  @override
  Widget build(BuildContext context) {
    return AppPageWidget(appBarTitle: "Disease", child: Text(''),);
  }
}
